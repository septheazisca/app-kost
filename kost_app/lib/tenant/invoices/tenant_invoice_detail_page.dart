import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../shared/invoice.dart';
import '../../shared/invoice_info.dart';
import '../../shared/proof_page.dart';
import '../../shared/snack.dart';
import 'upload_proof_page.dart';

class TenantInvoiceDetailPage extends StatefulWidget {
  final ApiClient api;
  final int invoiceId;
  const TenantInvoiceDetailPage({super.key, required this.api, required this.invoiceId});

  @override
  State<TenantInvoiceDetailPage> createState() => _TenantInvoiceDetailPageState();
}

class _TenantInvoiceDetailPageState extends State<TenantInvoiceDetailPage> {
  Invoice? _invoice;
  Map<String, dynamic>? _bank;
  bool _loading = true;
  String? _error;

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
      final results = await Future.wait([
        widget.api.dio.get('/api/tenant/invoices/${widget.invoiceId}'),
        widget.api.dio.get('/api/tenant/settings/bank'),
      ]);
      if (mounted) {
        setState(() {
          _invoice = Invoice.fromJson(results[0].data['data'] as Map<String, dynamic>);
          _bank = results[1].data['data'] as Map<String, dynamic>;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upload() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UploadProofPage(api: widget.api, invoice: _invoice!),
      ),
    );
    if (sent == true) {
      if (mounted) showSnack(context, 'Bukti transfer terkirim, menunggu verifikasi pemilik');
      _load();
    }
  }

  void _viewProof(PaymentAttempt p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProofPage(api: widget.api, path: '/api/tenant/payments/${p.id}/proof'),
      ),
    );
  }

  Widget _bankCard() {
    final b = _bank!;
    final account = b['bank_account'] as String?;
    if (b['bank_name'] == null || account == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Rekening tujuan belum diatur pemilik kost.'),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Transfer ke', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 4),
            Text(b['bank_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(child: SelectableText(account, style: const TextStyle(fontSize: 20))),
                IconButton(
                  tooltip: 'Salin nomor rekening',
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: account));
                    if (mounted) showSnack(context, 'Nomor rekening disalin');
                  },
                ),
              ],
            ),
            if (b['bank_holder'] != null) Text('a.n. ${b['bank_holder']}'),
          ],
        ),
      ),
    );
  }

  Widget _notice(String text, Color bg) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text),
      );

  @override
  Widget build(BuildContext context) {
    final inv = _invoice;
    final lastRejected = inv != null &&
        inv.status == 'unpaid' &&
        inv.payments.isNotEmpty &&
        inv.payments.first.status == 'rejected';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tagihan')),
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
                    if (lastRejected) ...[
                      _notice(
                        'Pembayaran terakhir ditolak: ${inv.payments.first.rejectReason ?? '-'}. Silakan upload ulang.',
                        Colors.red.shade50,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (inv!.status == 'pending') ...[
                      _notice('Bukti transfer sudah dikirim dan sedang menunggu verifikasi pemilik.',
                          Colors.blue.shade50),
                      const SizedBox(height: 12),
                    ],
                    InvoiceInfo(invoice: inv, onViewProof: _viewProof),
                    if (inv.status == 'unpaid') ...[
                      const SizedBox(height: 16),
                      _bankCard(),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _upload,
                        icon: const Icon(Icons.upload_file),
                        label: Text(lastRejected ? 'Upload ulang bukti' : 'Upload bukti transfer'),
                      ),
                    ],
                  ],
                ),
    );
  }
}