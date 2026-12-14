
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';
import '../expenses/expense.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color pageBackground = Color(0xFFF7F5FA);

class FinanceTab extends StatefulWidget {
  final ApiClient api;

  const FinanceTab({
    super.key,
    required this.api,
  });

  @override
  State<FinanceTab> createState() => _FinanceTabState();
}

class _FinanceTabState extends State<FinanceTab> {
  late String _month = recentPeriods()[1];

  Future<Map<String, dynamic>> _load() async {
    final res = await widget.api.dio.get(
      '/api/owner/dashboard/finance',
      queryParameters: {'month': _month},
    );

    return res.data['data'] as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Pemilih bulan
        Container(
          width: double.infinity,
          color: pageBackground,
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 12),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Laporan Keuangan',
                      style: TextStyle(
                        color: Color(0xFF292333),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pantau arus keuangan kost Anda',
                      style: TextStyle(
                        color: Color(0xFF918B99),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _month,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: primaryPurple,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    style: const TextStyle(
                      color: Color(0xFF51465F),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      for (final p in recentPeriods().skip(1))
                        DropdownMenuItem(
                          value: p,
                          child: Text(periodLabel(p)),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _month = v);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: LoadView<Map<String, dynamic>>(
            key: ValueKey(_month),
            loader: _load,
            builder: (ctx, d) {
              final incomes =
                  (d['incomes'] as List).cast<Map<String, dynamic>>();

              final expenses =
                  (d['expenses'] as List).cast<Map<String, dynamic>>();

              final incomeTotal = asInt(d['income_total']);
              final expenseTotal = asInt(d['expense_total']);
              final net = asInt(d['net']);

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                children: [
                  // Ringkasan utama
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFBB69E8),
                          Color(0xFF9145D5),
                          Color(0xFF7738B9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: primaryPurple.withOpacity(0.2),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          top: -30,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.07),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.17),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Total Laba Bersih',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              rupiah(net),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              periodLabel(_month),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              height: 1,
                              color: Colors.white.withOpacity(0.2),
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: _totalMini(
                                    'Pemasukan',
                                    rupiah(incomeTotal),
                                    Icons.south_west_rounded,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 35,
                                  color: Colors.white.withOpacity(0.25),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: _totalMini(
                                    'Pengeluaran',
                                    rupiah(expenseTotal),
                                    Icons.north_east_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Jumlah transaksi
                  const Text(
                    'Aktivitas Keuangan',
                    style: TextStyle(
                      color: Color(0xFF292333),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Rincian transaksi berdasarkan jenisnya',
                    style: TextStyle(
                      color: Color(0xFF918B99),
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _countCard(
                          title: 'Pemasukan',
                          count: incomes.length,
                          icon: Icons.south_west_rounded,
                          color: const Color(0xFF1B9B69),
                          background: const Color(0xFFE8F7EF),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _countCard(
                          title: 'Pengeluaran',
                          count: expenses.length,
                          icon: Icons.north_east_rounded,
                          color: const Color(0xFFE05A61),
                          background: const Color(0xFFFFEEEE),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  // Rincian pemasukan
                  _sectionHeader(
                    title: 'Rincian Pemasukan',
                    count: incomes.length,
                    color: const Color(0xFF1B9B69),
                  ),

                  const SizedBox(height: 12),

                  if (incomes.isEmpty)
                    _emptyCard(
                      icon: Icons.south_west_rounded,
                      message: 'Belum ada pemasukan',
                      description: 'Transaksi pemasukan akan muncul di sini.',
                    )
                  else
                    ...incomes.map((i) => _transactionCard(
                          title:
                              'Kamar ${i['room_number']}',
                          subtitle:
                              i['tenant_name']?.toString() ?? '-',
                          detail:
                              'Tagihan ${periodLabel(i['period'])}',
                          date: dmy(i['paid_at']),
                          amount: rupiah(asInt(i['amount'])),
                          icon: Icons.meeting_room_rounded,
                          color: const Color(0xFF1B9B69),
                          background: const Color(0xFFE8F7EF),
                          prefix: '+',
                        )),

                  const SizedBox(height: 25),

                  // Rincian pengeluaran
                  _sectionHeader(
                    title: 'Rincian Pengeluaran',
                    count: expenses.length,
                    color: const Color(0xFFE05A61),
                  ),

                  const SizedBox(height: 12),

                  if (expenses.isEmpty)
                    _emptyCard(
                      icon: Icons.receipt_long_outlined,
                      message: 'Belum ada pengeluaran',
                      description: 'Transaksi pengeluaran akan muncul di sini.',
                    )
                  else
                    ...expenses.map((e) {
                      final category =
                          expenseCategories[e['category']] ??
                              e['category'].toString();

                      return _transactionCard(
                        title: e['title']?.toString() ?? '-',
                        subtitle: category,
                        detail: 'Pengeluaran kost',
                        date: dmy(e['expense_date']),
                        amount: rupiah(asInt(e['amount'])),
                        icon: Icons.receipt_long_rounded,
                        color: const Color(0xFFE05A61),
                        background: const Color(0xFFFFEEEE),
                        prefix: '-',
                      );
                    }),

                  const SizedBox(height: 15),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _totalMini(
    String title,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: Colors.white70,
              size: 15,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _countCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFF292333),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF918B99),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required int count,
    required Color color,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF292333),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count transaksi',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _transactionCard({
    required String title,
    required String subtitle,
    required String detail,
    required String date,
    required String amount,
    required IconData icon,
    required Color color,
    required Color background,
    required String prefix,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF332D3B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF77717F),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: Color(0xFFAAA4B0),
                      size: 11,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '$detail · $date',
                        style: const TextStyle(
                          color: Color(0xFF9993A0),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '$prefix$amount',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String message,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3EDFA),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: primaryPurple,
              size: 23,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              color: Color(0xFF51465F),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF9993A0),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
