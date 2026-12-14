import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../owner/payments/payment.dart' show Payment;
import '../../shared/async_list.dart';
import '../../shared/proof_page.dart';

class _Attempt {
  final int id;
  final int amount;
  final String status; // pending | approved | rejected
  final String? rejectReason;
  final String createdAt;
  final String period;

  _Attempt({
    required this.id,
    required this.amount,
    required this.status,
    this.rejectReason,
    required this.createdAt,
    required this.period,
  });

  factory _Attempt.fromJson(Map<String, dynamic> j) => _Attempt(
        id: asInt(j['id']),
        amount: asInt(j['amount']),
        status: j['status'],
        rejectReason: j['reject_reason'],
        createdAt: j['created_at'],
        period: j['period'],
      );

  String get label => const {
        'pending': 'Menunggu verifikasi',
        'approved': 'Diterima',
        'rejected': 'Ditolak',
      }[status] ?? status;

  Color get color => switch (status) {
        'approved' => Colors.green.shade100,
        'rejected' => Colors.red.shade100,
        _ => Colors.blue.shade100,
      };
}

class PaymentHistoryPage extends StatefulWidget {
  final ApiClient api;
  const PaymentHistoryPage({super.key, required this.api});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  List<_Attempt> _items = [];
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
      final res = await widget.api.dio.get('/api/tenant/payments');
      final data = (res.data['data'] as List)
          .map((e) => _Attempt.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pembayaran')),
      body: AsyncList<_Attempt>(
        loading: _loading,
        error: _error,
        items: _items,
        onRefresh: _load,
        emptyText: 'Belum ada pembayaran',
        itemBuilder: (ctx, a) => ListTile(
          title: Text('${periodLabel(a.period)} · ${rupiah(a.amount)}'),
          subtitle: Text([
            'Dikirim ${Payment.stamp(a.createdAt)}',
            if (a.status == 'rejected' && a.rejectReason != null)
              'Alasan ditolak: ${a.rejectReason}',
          ].join('\n')),
          isThreeLine: a.status == 'rejected' && a.rejectReason != null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: a.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(a.label, style: const TextStyle(fontSize: 12)),
              ),
              IconButton(
                tooltip: 'Lihat bukti',
                icon: const Icon(Icons.image_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProofPage(
                      api: widget.api,
                      path: '/api/tenant/payments/${a.id}/proof',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}