import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/proof_page.dart';
import '../../shared/proof_view.dart';
import '../../shared/snack.dart';
import 'payment.dart';
import 'payment_repository.dart';

class PaymentDetailPage extends StatefulWidget {
  final ApiClient api;
  final PaymentRepository repo;
  final int paymentId;

  const PaymentDetailPage({
    super.key,
    required this.api,
    required this.repo,
    required this.paymentId,
  });

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  Payment? _payment;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  String get _proofPath => '/api/owner/payments/${widget.paymentId}/proof';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await widget.repo.detail(widget.paymentId);
      if (mounted) setState(() => _payment = p);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve() async {
    final p = _payment!;
    final ok = await confirmDialog(
      context,
      title: 'Terima pembayaran?',
      message:
          'Tagihan ${periodLabel(p.period)} atas nama ${p.tenantName} sebesar ${rupiah(p.amount)} akan ditandai lunas.',
      confirmLabel: 'Terima',
    );
    if (!ok) return;

    setState(() => _busy = true);
    try {
      await widget.repo.approve(p.id);
      if (mounted) {
        showSnack(context, 'Pembayaran diterima, tagihan lunas');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, errorMessage(e));
        _load(); // status mungkin sudah berubah
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason == null) return;

    setState(() => _busy = true);
    try {
      await widget.repo.reject(widget.paymentId, reason);
      if (mounted) {
        showSnack(context, 'Pembayaran ditolak, penyewa bisa upload ulang');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, errorMessage(e));
        _load();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _payment;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pembayaran')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
                  ]),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _row('Penyewa', p!.tenantName),
                    _row('Kamar', p.roomNumber),
                    _row('Periode', periodLabel(p.period)),
                    _row('Nominal', rupiah(p.amount)),
                    _row('Jatuh tempo', dmy(p.dueDate)),
                    _row('Dikirim', Payment.stamp(p.createdAt)),
                    _row('Status', p.statusLabel),
                    if (p.reviewedAt != null) _row('Diproses', Payment.stamp(p.reviewedAt)),
                    if (p.rejectReason != null) _row('Alasan tolak', p.rejectReason!),
                    const SizedBox(height: 16),
                    const Text('Bukti transfer (ketuk untuk perbesar)',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProofPage(api: widget.api, path: _proofPath),
                        ),
                      ),
                      child: Container(
                        height: 360,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ProofView(api: widget.api, path: _proofPath),
                      ),
                    ),
                    if (p.status == 'pending') ...[
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _busy ? null : _approve,
                        icon: const Icon(Icons.check),
                        label: const Text('Terima'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _reject,
                        icon: const Icon(Icons.close, color: Colors.red),
                        label: const Text('Tolak', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ],
                ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _reason = TextEditingController();
  String? _error;

  void _submit() {
    final text = _reason.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Alasan penolakan wajib diisi');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak pembayaran'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Alasan ini akan dilihat penyewa saat upload ulang.'),
          const SizedBox(height: 12),
          TextField(
            controller: _reason,
            autofocus: true,
            maxLength: 255,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Alasan penolakan',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _submit, child: const Text('Tolak')),
      ],
    );
  }
}