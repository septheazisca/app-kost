import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import 'payment.dart';
import 'payment_detail_page.dart';
import 'payment_repository.dart';

class PaymentPage extends StatefulWidget {
  final ApiClient api;
  const PaymentPage({super.key, required this.api});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late final _repo = PaymentRepository(widget.api);

  String? _status = 'pending'; // null = semua
  List<Payment> _items = [];
  bool _loading = true;
  String? _error;

  static const _filters = {
    'pending': 'Menunggu',
    'approved': 'Diterima',
    'rejected': 'Ditolak',
    null: 'Semua',
  };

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
      final data = await _repo.list(status: _status);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Payment p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentDetailPage(api: widget.api, repo: _repo, paymentId: p.id),
      ),
    );
    _load();
  }

  Color _chipColor(String status) => switch (status) {
        'approved' => Colors.green.shade100,
        'rejected' => Colors.red.shade100,
        _ => Colors.blue.shade100,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Pembayaran')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final e in _filters.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _status == e.key,
                    onSelected: (_) {
                      _status = e.key;
                      _load();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncList<Payment>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: _status == 'pending'
                  ? 'Tidak ada pembayaran yang menunggu verifikasi'
                  : 'Belum ada data',
              itemBuilder: (ctx, p) => ListTile(
                title: Text('Kamar ${p.roomNumber} · ${p.tenantName}'),
                subtitle: Text('${periodLabel(p.period)} · dikirim ${Payment.stamp(p.createdAt)}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rupiah(p.amount)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _chipColor(p.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(p.statusLabel, style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                onTap: () => _open(p),
              ),
            ),
          ),
        ],
      ),
    );
  }
}