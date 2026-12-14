import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/api_client.dart';
import '../core/auth_store.dart';
import '../core/utils.dart';
import '../core/auth_store.dart';
import '../core/api_client.dart';
import '../shared/tenant_bottom_nav.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantHome extends StatefulWidget {
  final AuthStore auth;
  final ApiClient api;

  const TenantHome({super.key, required this.auth, required this.api});

  @override
  State<TenantHome> createState() => _TenantHomeState();
}

class _TenantHomeState extends State<TenantHome> {
  late Future<Map<String, dynamic>> _homeFuture;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHome();
  }

  Future<Map<String, dynamic>> _loadHome() async {
    final results = await Future.wait([
      widget.api.dio.get('/api/tenant/profile'),
      widget.api.dio.get('/api/tenant/invoices'),
    ]);

    final profile = results[0].data['data'] as Map<String, dynamic>;

    final invoices = (results[1].data['data'] as List)
        .cast<Map<String, dynamic>>();

    final unpaid = invoices.where((e) => e['status'] == 'unpaid');
    final pending = invoices.where((e) => e['status'] == 'pending');
    final paid = invoices.where((e) => e['status'] == 'paid');

    final totalUnpaid = unpaid.fold<int>(
      0,
      (sum, e) => sum + asInt(e['amount']),
    );

    final totalPaid = paid.fold<int>(0, (sum, e) => sum + asInt(e['amount']));

    return {
      'profile': profile,
      'invoiceCount': invoices.length,
      'unpaidCount': unpaid.length,
      'pendingCount': pending.length,
      'paidCount': paid.length,
      'totalUnpaid': totalUnpaid,
      'totalPaid': totalPaid,
    };
  }

  Future<void> _refresh() async {
    setState(() {
      _homeFuture = _loadHome();
    });

    await _homeFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: TenantBottomNav(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/tenant');
              break;
            case 1:
              context.go('/tenant/invoices');
              break;
            case 2:
              context.go('/tenant/payments');
              break;
            case 3:
              context.go('/tenant/profile');
              break;
          }
        },
      ),
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Beranda Penyewa',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _homeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      errorMessage(snapshot.error!),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _refresh,
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryPurple,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final p = data['profile'] as Map<String, dynamic>;

          return RefreshIndicator(
            color: primaryPurple,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _welcomeCard(p),
                const SizedBox(height: 22),

                _sectionTitle('Ringkasan Tagihan'),
                const SizedBox(height: 12),
                _invoiceSummary(data),

                const SizedBox(height: 22),

                _sectionTitle('Informasi Hunian'),
                const SizedBox(height: 12),
                _roomCard(p),

                const SizedBox(height: 22),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _welcomeCard(Map<String, dynamic> p) {
    final name = p['full_name']?.toString() ?? 'Penyewa';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC16BEA), Color(0xFFA855E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang,',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Nikmati kemudahan mengelola kebutuhan kost Anda.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF333333),
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _invoiceSummary(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Tagihan Belum Lunas',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            rupiah(data['totalUnpaid'] as int),
            style: const TextStyle(
              color: primaryPurple,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: _invoiceItem(
                  'Belum Lunas',
                  '${data['unpaidCount']}',
                  Icons.pending_actions_rounded,
                  const Color(0xFFC62828),
                ),
              ),
              Expanded(
                child: _invoiceItem(
                  'Menunggu',
                  '${data['pendingCount']}',
                  Icons.hourglass_top_rounded,
                  const Color(0xFF1565C0),
                ),
              ),
              Expanded(
                child: _invoiceItem(
                  'Lunas',
                  '${data['paidCount']}',
                  Icons.check_circle_outline_rounded,
                  const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total pembayaran lunas',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              Text(
                rupiah(data['totalPaid'] as int),
                style: const TextStyle(
                  color: Color(0xFF2E7D32),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.push('/tenant/invoices'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryPurple,
                side: const BorderSide(color: primaryPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Lihat Semua Tagihan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _invoiceItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF333333),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
      ],
    );
  }

  Widget _roomCard(Map<String, dynamic> p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _roomInfo(
            Icons.meeting_room_outlined,
            'Nomor kamar',
            'Kamar ${p['room_number'] ?? '-'}',
          ),
          const Divider(height: 22),
          _roomInfo(Icons.layers_outlined, 'Lantai', '${p['floor'] ?? '-'}'),
          const Divider(height: 22),
          _roomInfo(
            Icons.payments_outlined,
            'Harga sewa per bulan',
            rupiah(asInt(p['monthly_price'])),
          ),
          const Divider(height: 22),
          _roomInfo(
            Icons.calendar_month_outlined,
            'Tanggal masuk',
            dmy(p['move_in_date']),
          ),
        ],
      ),
    );
  }

  Widget _roomInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryPurple, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _shortcutGrid() {
    final menus = [
      _Menu('Profil', Icons.person_outline, '/tenant/profile'),
      _Menu('Tagihan', Icons.receipt_long_outlined, '/tenant/invoices'),
      _Menu('Riwayat Bayar', Icons.history_rounded, '/tenant/payments'),
      _Menu(
        'Lapor Kerusakan',
        Icons.home_repair_service_outlined,
        '/tenant/damages',
      ),
      _Menu('Kamar Kosong', Icons.meeting_room_outlined, '/tenant/rooms'),
      _Menu('Rating Kamar', Icons.star_outline_rounded, '/tenant/ratings'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final menu = menus[index];

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => context.push(menu.route),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: lightPurple,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(menu.icon, color: primaryPurple, size: 25),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    menu.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(
                      color: Color(0xFF333333),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _accountCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          _accountMenu(
            Icons.person_outline,
            'Informasi Profil',
            'Lihat data pribadi dan hunian',
            () => context.push('/tenant/profile'),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _accountMenu(
            Icons.lock_reset_rounded,
            'Ganti Password',
            'Perbarui keamanan akun',
            () => context.push('/change-password'),
          ),
        ],
      ),
    );
  }

  Widget _accountMenu(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: lightPurple,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: primaryPurple),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
    );
  }
}

class _Menu {
  final String label;
  final IconData icon;
  final String route;

  const _Menu(this.label, this.icon, this.route);
}
