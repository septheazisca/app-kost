import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';
import '../../shared/stat_card.dart';
import '../expenses/expense.dart';

class FinanceTab extends StatefulWidget {
  final ApiClient api;
  const FinanceTab({super.key, required this.api});

  @override
  State<FinanceTab> createState() => _FinanceTabState();
}

class _FinanceTabState extends State<FinanceTab> {
  late String _month = recentPeriods()[1]; // bulan ini

  Future<Map<String, dynamic>> _load() async {
    final res = await widget.api.dio
        .get('/api/owner/dashboard/finance', queryParameters: {'month': _month});
    return res.data['data'] as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              const Text('Bulan: '),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _month,
                items: [
                  for (final p in recentPeriods().skip(1))
                    DropdownMenuItem(value: p, child: Text(periodLabel(p))),
                ],
                onChanged: (v) => setState(() => _month = v!),
              ),
            ],
          ),
        ),
        Expanded(
          child: LoadView<Map<String, dynamic>>(
            key: ValueKey(_month), // ganti bulan = muat ulang
            loader: _load,
            builder: (ctx, d) {
              final incomes = (d['incomes'] as List).cast<Map<String, dynamic>>();
              final expenses = (d['expenses'] as List).cast<Map<String, dynamic>>();
              final net = asInt(d['net']);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  StatCard(
                    title: 'Pemasukan',
                    value: rupiah(asInt(d['income_total'])),
                    valueColor: Colors.green.shade700,
                  ),
                  StatCard(
                    title: 'Pengeluaran',
                    value: rupiah(asInt(d['expense_total'])),
                    valueColor: Colors.red.shade700,
                  ),
                  StatCard(
                    title: 'Laba bersih',
                    value: rupiah(net),
                    valueColor: net >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                  const SizedBox(height: 12),
                  Text('Rincian pemasukan (${incomes.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (incomes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Belum ada pemasukan di bulan ini'),
                    ),
                  for (final i in incomes)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Kamar ${i['room_number']} · ${i['tenant_name']}'),
                      subtitle: Text(
                          'Tagihan ${periodLabel(i['period'])} · dibayar ${dmy(i['paid_at'])}'),
                      trailing: Text(rupiah(asInt(i['amount']))),
                    ),
                  const SizedBox(height: 12),
                  Text('Rincian pengeluaran (${expenses.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (expenses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Belum ada pengeluaran di bulan ini'),
                    ),
                  for (final e in expenses)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(e['title']),
                      subtitle: Text(
                          '${expenseCategories[e['category']] ?? e['category']} · ${dmy(e['expense_date'])}'),
                      trailing: Text(rupiah(asInt(e['amount']))),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}