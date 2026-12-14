import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';

class PunctualityTab extends StatelessWidget {
  final ApiClient api;
  const PunctualityTab({super.key, required this.api});

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/punctuality');
    return (res.data['data'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return LoadView<List<Map<String, dynamic>>>(
      loader: _load,
      builder: (ctx, rows) {
        if (rows.isEmpty) {
          return ListView(children: const [
            SizedBox(height: 120),
            Center(child: Text('Belum ada data penyewa')),
          ]);
        }
        return ListView.separated(
          itemCount: rows.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (ctx, i) {
            final r = rows[i];
            final onTime = asInt(r['on_time']);
            final late = asInt(r['late']);
            final overdue = asInt(r['overdue']);
            final active = asInt(r['is_active']) == 1;

            return ListTile(
              title: Text('${r['full_name']}${active ? '' : ' (nonaktif)'}'),
              subtitle: Text(
                'Kamar ${r['room_number']}\nTepat waktu: $onTime · Telat: $late',
              ),
              isThreeLine: true,
              trailing: overdue > 0
                  ? Chip(
                      label: Text('Menunggak $overdue'),
                      backgroundColor: Colors.red.shade100,
                    )
                  : (onTime + late == 0
                      ? const Text('Belum ada riwayat', style: TextStyle(color: Colors.grey))
                      : null),
            );
          },
        );
      },
    );
  }
}