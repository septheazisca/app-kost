import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';
import '../../shared/stat_card.dart';

class SummaryTab extends StatelessWidget {
  final ApiClient api;
  const SummaryTab({super.key, required this.api});

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/summary');
    return res.data['data'] as Map<String, dynamic>;
  }

  String _compare(int now, int before, String noun) {
    if (before == 0) {
      return now == 0 ? 'Belum ada $noun bulan lalu' : 'Bulan lalu tidak ada $noun';
    }
    final pct = ((now - before) / before * 100).round();
    if (pct == 0) return 'Sama dengan bulan lalu (${rupiah(before)})';
    return '${pct > 0 ? 'Naik' : 'Turun'} ${pct.abs()}% dari bulan lalu (${rupiah(before)})';
  }

  @override
  Widget build(BuildContext context) {
    return LoadView<Map<String, dynamic>>(
      loader: _load,
      builder: (ctx, d) {
        final incomeNow = asInt(d['income_this_month']);
        final incomeBefore = asInt(d['income_last_month']);
        final expenseNow = asInt(d['expense_this_month']);
        final expenseBefore = asInt(d['expense_last_month']);
        final net = asInt(d['net_this_month']);
        final pending = asInt(d['pending_payments']);
        final late = asInt(d['late_invoices']);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(periodLabel(d['month']),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            StatCard(
              title: 'Pemasukan bulan ini',
              value: rupiah(incomeNow),
              subtitle: _compare(incomeNow, incomeBefore, 'pemasukan'),
              valueColor: Colors.green.shade700,
            ),
            StatCard(
              title: 'Pengeluaran bulan ini',
              value: rupiah(expenseNow),
              subtitle: _compare(expenseNow, expenseBefore, 'pengeluaran'),
              valueColor: Colors.red.shade700,
            ),
            StatCard(
              title: 'Laba bersih bulan ini',
              value: rupiah(net),
              valueColor: net >= 0 ? Colors.green.shade700 : Colors.red.shade700,
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.payments),
                    title: const Text('Pembayaran menunggu verifikasi'),
                    trailing: Text('$pending',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    onTap: () => context.push('/owner/payments'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.warning_amber,
                        color: late > 0 ? Colors.red : null),
                    title: const Text('Tagihan telat'),
                    trailing: Text('$late',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    onTap: () => context.push('/owner/invoices'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.meeting_room),
                    title: const Text('Kamar terisi'),
                    trailing: Text('${d['rooms_occupied']} dari ${d['rooms_total']}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    onTap: () => context.push('/owner/rooms'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}