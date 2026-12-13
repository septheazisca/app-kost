import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/auth_store.dart';

class OwnerHome extends StatelessWidget {
  final AuthStore auth;
  const OwnerHome({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    final menus = <_Menu>[
      _Menu('Fasilitas', Icons.chair_alt, '/owner/facilities'),
      _Menu('Kamar', Icons.meeting_room, '/owner/rooms'),
      _Menu('Penyewa', Icons.people, '/owner/tenants'),
      _Menu('Tagihan', Icons.receipt_long, '/owner/invoices'),
      _Menu('Pembayaran', Icons.payments, null),
      _Menu('Pengeluaran', Icons.money_off, null),
      _Menu('Kerusakan', Icons.build, null),
      _Menu('Dashboard', Icons.bar_chart, null),
      _Menu('Pengaturan', Icons.settings, '/owner/settings'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Pemilik'),
        actions: [
          IconButton(
            tooltip: 'Ganti password',
            icon: const Icon(Icons.lock_reset),
            onPressed: () => context.push('/change-password'),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => auth.clear(),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (final m in menus)
            Card(
              child: InkWell(
                onTap: m.route == null ? null : () => context.push(m.route!),
                child: Opacity(
                  opacity: m.route == null ? 0.4 : 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(m.icon, size: 40),
                      const SizedBox(height: 8),
                      Text(m.label),
                    ],
                  ),
                ),
              ),
            ),
        ],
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