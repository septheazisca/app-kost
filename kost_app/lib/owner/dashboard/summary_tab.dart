
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color pageBackground = Color(0xFFF7F5FA);

class SummaryTab extends StatelessWidget {
  final ApiClient api;

  const SummaryTab({
    super.key,
    required this.api,
  });

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/summary');
    return res.data['data'] as Map<String, dynamic>;
  }

  String _compare(int now, int before, String noun) {
    if (before == 0) {
      return now == 0
          ? 'Belum ada $noun bulan lalu'
          : 'Belum ada $noun bulan lalu';
    }

    final pct = ((now - before) / before * 100).round();

    if (pct == 0) return 'Sama dengan bulan lalu';

    return '${pct > 0 ? 'Naik' : 'Turun'} ${pct.abs()}% dari bulan lalu';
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
        final occupied = asInt(d['rooms_occupied']);
        final totalRooms = asInt(d['rooms_total']);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
          children: [
            // Header periode
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang kembali!',
                        style: TextStyle(
                          color: Color(0xFF85808D),
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Ringkasan Kost',
                        style: TextStyle(
                          color: Color(0xFF292333),
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 16,
                        color: primaryPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        periodLabel(d['month']),
                        style: const TextStyle(
                          color: Color(0xFF51465F),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Kartu laba bersih utama
            Container(
              padding: const EdgeInsets.all(21),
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
                    color: primaryPurple.withOpacity(0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -15,
                    top: -25,
                    child: Container(
                      width: 125,
                      height: 125,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 30,
                    bottom: -55,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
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
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.17),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Laba Bersih Bulan Ini',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        rupiah(net),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        net >= 0
                            ? 'Hasil keuangan bulan ini positif'
                            : 'Pengeluaran lebih besar dari pemasukan',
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
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(
                            Icons.insights_rounded,
                            color: Colors.white70,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Periode ${periodLabel(d['month'])}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 27),

            // Keuangan
            const Text(
              'Arus Keuangan',
              style: TextStyle(
                color: Color(0xFF292333),
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Perbandingan pemasukan dan pengeluaran',
              style: TextStyle(
                color: Color(0xFF918B99),
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _moneyCard(
                    title: 'Pemasukan',
                    amount: rupiah(incomeNow),
                    icon: Icons.south_west_rounded,
                    color: const Color(0xFF1B9B69),
                    background: const Color(0xFFE8F7EF),
                    comparison: _compare(
                      incomeNow,
                      incomeBefore,
                      'pemasukan',
                    ),
                    positive: incomeNow >= incomeBefore,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _moneyCard(
                    title: 'Pengeluaran',
                    amount: rupiah(expenseNow),
                    icon: Icons.north_east_rounded,
                    color: const Color(0xFFE05A61),
                    background: const Color(0xFFFFEEEE),
                    comparison: _compare(
                      expenseNow,
                      expenseBefore,
                      'pengeluaran',
                    ),
                    positive: expenseNow <= expenseBefore,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Aktivitas kost
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Aktivitas Kost',
                    style: TextStyle(
                      color: Color(0xFF292333),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'Lihat informasi',
                  style: TextStyle(
                    color: primaryPurple.withOpacity(0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            const Text(
              'Pantau aktivitas dan kondisi kost Anda',
              style: TextStyle(
                color: Color(0xFF918B99),
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 14),

            // Pembayaran
            _activityCard(
              icon: Icons.payments_rounded,
              title: 'Pembayaran',
              subtitle: 'Menunggu verifikasi',
              value: '$pending',
              unit: 'Pembayaran',
              color: const Color(0xFF9A63DB),
              background: const Color(0xFFF2EAFE),
              onTap: () => context.push('/owner/payments'),
            ),

            const SizedBox(height: 11),

            // Tagihan telat
            _activityCard(
              icon: Icons.receipt_long_rounded,
              title: 'Tagihan',
              subtitle: 'Tagihan melewati jatuh tempo',
              value: '$late',
              unit: 'Tagihan',
              color: const Color(0xFFE05A61),
              background: const Color(0xFFFFEEEE),
              onTap: () => context.push('/owner/invoices'),
            ),

            const SizedBox(height: 11),

            // Kamar
            _activityCard(
              icon: Icons.meeting_room_rounded,
              title: 'Hunian Kamar',
              subtitle: 'Jumlah kamar yang sedang terisi',
              value: '$occupied/$totalRooms',
              unit: 'Kamar',
              color: const Color(0xFF2789B8),
              background: const Color(0xFFE8F5FB),
              onTap: () => context.push('/owner/rooms'),
            ),

            const SizedBox(height: 15),
          ],
        );
      },
    );
  }

  Widget _moneyCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
    required Color background,
    required String comparison,
    required bool positive,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 17,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF77717F),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: Color(0xFF292333),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                positive
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  comparison,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _activityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required String unit,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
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
                        color: Color(0xFF9993A0),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    unit,
                    style: const TextStyle(
                      color: Color(0xFF9993A0),
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 7),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB5AFBA),
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
