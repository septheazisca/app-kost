
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/auth_store.dart';
import '../core/api_client.dart';
import '../shared/owner_bottom_nav.dart';
import '../shared/owner_management_sheet.dart';

const Color _primaryPurple = Color(0xFFA855E8);
const Color _pageBackground = Color(0xFFF7F5FA);

class OwnerHome extends StatefulWidget {
  final AuthStore auth;

  const OwnerHome({
    super.key,
    required this.auth,
  });

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  late final ApiClient _api;
  late Future<Map<String, dynamic>> _summaryFuture;

  int _navIndex = 0;

  @override
  void initState() {
    super.initState();

    _api = ApiClient(widget.auth);
    _summaryFuture = _loadSummary();
  }

  Future<Map<String, dynamic>> _loadSummary() async {
    final response = await _api.dio.get(
      '/api/owner/dashboard/summary',
    );

    final result = response.data;

    if (result is Map && result['data'] is Map) {
      return Map<String, dynamic>.from(result['data']);
    }

    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception('Format data dashboard tidak sesuai');
  }

  int _number(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _rupiah(dynamic value) {
    final amount = _number(value);

    final formatted = amount.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return '${amount < 0 ? '-' : ''}Rp $formatted';
  }

  Future<void> _logout() async {
    await widget.auth.clear();
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _onNavigationTap(int index) {
    if (index == 3) {
      OwnerManagementSheet.show(context);
      return;
    }

    setState(() {
      _navIndex = index;
    });

    switch (index) {
      case 0:
        context.go('/owner');
        break;
      case 1:
        context.go('/owner/invoices');
        break;
      case 2:
        context.go('/owner/payments');
        break;
      case 4:
        context.go('/owner/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Beranda Pemilik',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF292333),
            fontSize: 18,
          ),
        ),
      ),

      body: _homeContent(),

      bottomNavigationBar: OwnerBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavigationTap,
      ),
    );
  }

  // ============================================================
  // BERANDA
  // ============================================================

  Widget _homeContent() {
    return RefreshIndicator(
      color: _primaryPurple,
      onRefresh: () async {
        setState(() {
          _summaryFuture = _loadSummary();
        });

        await _summaryFuture;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _welcomeHeader(),

            const SizedBox(height: 20),

            FutureBuilder<Map<String, dynamic>>(
              future: _summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _primaryPurple,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return _errorCard();
                }

                final data = snapshot.data!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _financialSummary(data),

                    const SizedBox(height: 22),

                    _sectionTitle('Informasi Kost'),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _informationCard(
                            title: 'Kamar Terisi',
                            value:
                                '${_number(data['rooms_occupied'])}/${_number(data['rooms_total'])}',
                            subtitle: 'Total kamar',
                            icon: Icons.meeting_room_rounded,
                            color: _primaryPurple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _informationCard(
                            title: 'Menunggu Verifikasi',
                            value:
                                '${_number(data['pending_payments'])}',
                            subtitle: 'Pembayaran',
                            icon: Icons.pending_actions_rounded,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    _sectionTitle('Perlu Diperhatikan'),

                    const SizedBox(height: 12),

                    _alertCard(
                      title: 'Tagihan Terlambat',
                      subtitle:
                          'Periksa tagihan penyewa yang belum lunas.',
                      count: _number(data['late_invoices']),
                      icon: Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      onTap: () {
                        context.go('/owner/invoices');
                      },
                    ),

                    const SizedBox(height: 10),

                    _alertCard(
                      title: 'Pembayaran Masuk',
                      subtitle:
                          'Periksa bukti pembayaran penyewa.',
                      count: _number(data['pending_payments']),
                      icon: Icons.receipt_long_rounded,
                      color: Colors.orange,
                      onTap: () {
                        context.go('/owner/payments');
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _welcomeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFBB69E8),
            Color(0xFFA855E8),
            Color(0xFF7738B9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat datang kembali!',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Ringkasan Kost',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Pantau dan kelola kost Anda dengan lebih mudah.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RINGKASAN KEUANGAN
  // ============================================================

  Widget _financialSummary(Map<String, dynamic> data) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFA855E8),
                Color(0xFF7738B9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Laba Bersih Bulan Ini',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                _rupiah(data['net_this_month']),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Periode ${data['month'] ?? '-'}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _moneyCard(
                title: 'Pemasukan',
                amount: _rupiah(data['income_this_month']),
                icon: Icons.trending_up_rounded,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _moneyCard(
                title: 'Pengeluaran',
                amount: _rupiah(data['expense_this_month']),
                icon: Icons.trending_down_rounded,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // KARTU PEMASUKAN DAN PENGELUARAN
  // ============================================================

  Widget _moneyCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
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
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF77717F),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFORMASI KOST
  // ============================================================

  Widget _informationCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF302B38),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NOTIFIKASI / PERLU DIPERHATIKAN
  // ============================================================

  Widget _alertCard({
    required String title,
    required String subtitle,
    required int count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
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
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // JUDUL BAGIAN
  // ============================================================

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF302B38),
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _errorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Colors.grey,
            size: 35,
          ),
          const SizedBox(height: 10),
          const Text(
            'Data ringkasan belum dapat dimuat',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _summaryFuture = _loadSummary();
              });
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
