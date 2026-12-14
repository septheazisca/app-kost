
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/auth_store.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantHome extends StatelessWidget {
  final AuthStore auth;

  const TenantHome({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    final menus = <_Menu>[
      _Menu('Profil', Icons.person_outline, '/tenant/profile'),
      _Menu('Kamar Kosong', Icons.meeting_room_outlined, '/tenant/rooms'),
      _Menu('Tagihan', Icons.receipt_long_outlined, '/tenant/invoices'),
      _Menu('Riwayat Bayar', Icons.history, '/tenant/payments'),
      _Menu('Lapor Kerusakan', Icons.build_outlined, '/tenant/damages'),
      _Menu('Beri Rating', Icons.star_outline, '/tenant/ratings'),
    ];

    return Scaffold(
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
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Ganti password',
            icon: const Icon(
              Icons.lock_reset,
              color: primaryPurple,
            ),
            onPressed: () => context.push('/change-password'),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout,
              color: Color(0xFFD20D0D),
            ),
            onPressed: () => auth.clear(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC16BEA),
                    Color(0xFFA855E8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.home_work_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kelola kebutuhan kost Anda dengan mudah melalui menu berikut.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Menu Utama',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),

            const SizedBox(height: 14),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menus.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final menu = menus[index];
                final isActive = menu.route != null;

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: isActive
                        ? () => context.push(menu.route!)
                        : null,
                    child: Opacity(
                      opacity: isActive ? 1 : 0.45,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: lightPurple,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                menu.icon,
                                color: primaryPurple,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              menu.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF333333),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Menu {
  final String label;
  final IconData icon;
  final String? route;

  _Menu(this.label, this.icon, this.route);
}
