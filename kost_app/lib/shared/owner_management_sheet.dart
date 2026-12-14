
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);

class OwnerManagementSheet {
  static void show(BuildContext context) {
    final menus = [
      _MenuItem(
        'Fasilitas',
        'Kelola fasilitas kost',
        Icons.chair_alt_rounded,
        Colors.blue,
        '/owner/facilities',
      ),
      _MenuItem(
        'Kamar',
        'Atur data kamar kost',
        Icons.meeting_room_rounded,
        primaryPurple,
        '/owner/rooms',
      ),
      _MenuItem(
        'Penyewa',
        'Kelola data penyewa',
        Icons.people_alt_rounded,
        Colors.teal,
        '/owner/tenants',
      ),
      _MenuItem(
        'Pengeluaran',
        'Catat biaya operasional',
        Icons.account_balance_wallet_rounded,
        Colors.orange,
        '/owner/expenses',
      ),
      _MenuItem(
        'Kerusakan',
        'Lihat laporan kerusakan',
        Icons.build_rounded,
        Colors.redAccent,
        '/owner/damages',
      ),
      _MenuItem(
        'Dashboard',
        'Lihat statistik kost',
        Icons.bar_chart_rounded,
        Colors.indigo,
        '/owner/dashboard',
      ),
      _MenuItem(
        'Rating',
        'Lihat penilaian penyewa',
        Icons.star_rounded,
        Colors.amber,
        '/owner/ratings',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.of(context).size.height * 0.78,
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF7F5FA),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(26),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    const Icon(
                      Icons.grid_view_rounded,
                      color: primaryPurple,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengelolaan Kost',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Pilih menu yang ingin dikelola.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: menus.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.25,
                    ),
                    itemBuilder: (context, index) {
                      final menu = menus[index];

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(17),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push(menu.route);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: menu.color.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    menu.icon,
                                    color: menu.color,
                                    size: 23,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  menu.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  menu.description,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MenuItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String route;

  const _MenuItem(
    this.title,
    this.description,
    this.icon,
    this.color,
    this.route,
  );
}
