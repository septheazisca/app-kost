import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';

class OccupancyTab extends StatelessWidget {
  final ApiClient api;
  const OccupancyTab({super.key, required this.api});

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/occupancy');
    return res.data['data'] as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return LoadView<Map<String, dynamic>>(
      loader: _load,
      builder: (ctx, d) {
        final total = asInt(d['total']);
        final occupied = asInt(d['occupied']);
        final vacant = asInt(d['vacant']);
        final rooms = (d['rooms'] as List).cast<Map<String, dynamic>>();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$occupied dari $total kamar terisi',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : occupied / total,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 8),
                    Text('$vacant kamar kosong'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (rooms.isEmpty) const Center(child: Text('Belum ada kamar')),
            for (final r in rooms)
              ListTile(
                title: Text('Kamar ${r['room_number']} · Lantai ${r['floor']}'),
                subtitle: Text(r['status'] == 'occupied'
                    ? '${r['tenant_name']}'
                    : '${rupiah(asInt(r['monthly_price']))} / bulan'),
                trailing: Chip(
                  label: Text(r['status'] == 'occupied' ? 'Terisi' : 'Kosong'),
                  backgroundColor: r['status'] == 'occupied'
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
                ),
              ),
          ],
        );
      },
    );
  }
}