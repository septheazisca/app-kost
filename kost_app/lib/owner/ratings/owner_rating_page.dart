import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';
import '../../shared/star_rating.dart';

class OwnerRatingPage extends StatelessWidget {
  final ApiClient api;
  const OwnerRatingPage({super.key, required this.api});

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/ratings');
    return res.data['data'] as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rating Penyewa')),
      body: LoadView<Map<String, dynamic>>(
        loader: _load,
        builder: (ctx, d) {
          final count = asInt(d['count']);
          final average = d['average'] == null
              ? 0.0
              : double.parse('${d['average']}');
          final ratings = (d['ratings'] as List).cast<Map<String, dynamic>>();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: count == 0
                      ? const Text('Belum ada rating dari penyewa')
                      : Column(
                          children: [
                            Text(
                              average.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            StarDisplay(value: average, size: 28),
                            const SizedBox(height: 4),
                            Text('dari $count ulasan'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 8),
              for (final r in ratings)
                ListTile(
                  title: Row(
                    children: [
                      StarDisplay(
                        value: asInt(r['score']).toDouble(),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(periodLabel(r['period']))),
                    ],
                  ),
                  subtitle: Text(
                    [
                      'Kamar ${r['room_number']} · ${r['tenant_name']}',
                      if (r['comment'] != null) r['comment'],
                    ].join('\n'),
                  ),
                  isThreeLine: r['comment'] != null,
                ),
            ],
          );
        },
      ),
    );
  }
}
