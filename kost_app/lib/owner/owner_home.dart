import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/auth_store.dart';

class OwnerHome extends StatefulWidget {
  final AuthStore auth;
  const OwnerHome({super.key, required this.auth});

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final menus = <_Menu>[
      _Menu('Fasilitas', Icons.chair_alt_rounded, '/owner/facilities'),
      _Menu('Kamar', Icons.meeting_room_rounded, '/owner/rooms'),
      _Menu('Penyewa', Icons.people_rounded, '/owner/tenants'),
      _Menu('Tagihan', Icons.receipt_long_rounded, '/owner/invoices'),
      _Menu('Pembayaran', Icons.payments, '/owner/payments'),
      _Menu('Pengeluaran', Icons.money_off, '/owner/expenses'),
      _Menu('Kerusakan', Icons.build, '/owner/damages'),
      _Menu('Dashboard', Icons.bar_chart, '/owner/dashboard'),
      _Menu('Pengaturan', Icons.settings_rounded, '/owner/settings'),
      _Menu('Rating', Icons.star, '/owner/ratings'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: const Color(0xFFFFFFFF),
        elevation: 0,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Beranda Pemilik',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Kost Manager',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ganti password',
            icon: const Icon(
              Icons.lock_reset_rounded,
              color: Color(0xFF1A1A2E),
            ),
            onPressed: () => context.push('/change-password'),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFD20D0D),
            ),
            onPressed: () => widget.auth.clear(),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFEDE9F6),
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: menus.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final m = menus[index];
          final enabled = m.route != null;

          return Opacity(
            opacity: enabled ? 1.0 : 0.5,
            child: Material(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                splashColor: const Color(0xFFC484F5).withValues(alpha: 0.14),
                highlightColor: const Color(0xFFF8F0FF),
                onTap: enabled ? () => context.push(m.route!) : null,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDE9F6), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC484F5).withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: enabled
                              ? const Color(0xFFF8F0FF)
                              : const Color(0xFFFAFAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEDE9F6)),
                        ),
                        child: Icon(
                          m.icon,
                          size: 24,
                          color: enabled
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        m.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      if (!enabled) ...[
                        const SizedBox(height: 3),
                        const Text(
                          'Segera hadir',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFEDE9F6), width: 1),
          ),
        ),
        child: NavigationBar(
          height: 64,
          selectedIndex: _navIndex,
          backgroundColor: const Color(0xFFFFFFFF),
          indicatorColor: const Color(0xFFF8F0FF),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            if (index == 0) {
              setState(() => _navIndex = 0);
            } else if (index == 1) {
              context.push('/owner/invoices');
            } else if (index == 2) {
              context.push('/owner/settings');
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Color(0xFF6B7280)),
              selectedIcon: Icon(Icons.home_rounded, color: Color(0xFF7C3AED)),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined, color: Color(0xFF6B7280)),
              selectedIcon:
                  Icon(Icons.receipt_long_rounded, color: Color(0xFF7C3AED)),
              label: 'Tagihan',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Color(0xFF6B7280)),
              selectedIcon:
                  Icon(Icons.settings_rounded, color: Color(0xFF7C3AED)),
              label: 'Pengaturan',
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