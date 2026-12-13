import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../owner/tenants/tenant.dart' show maritalLabels;

class ProfilePage extends StatelessWidget {
  final ApiClient api;
  const ProfilePage({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: FutureBuilder(
        future: api.dio.get('/api/tenant/profile'),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text(errorMessage(snap.error!)));

          final p = snap.data!.data['data'] as Map<String, dynamic>;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row('Nama', p['full_name']),
              _row('Telepon', p['phone']),
              _row('Kontak darurat', p['emergency_contact'] ?? '-'),
              _row('Status nikah', maritalLabels[p['marital_status']] ?? '-'),
              _row('Kamar', 'Kamar ${p['room_number']} · Lantai ${p['floor']}'),
              _row('Harga sewa', '${rupiah(asInt(p['monthly_price']))} / bulan'),
              _row('Tanggal masuk', dmy(p['move_in_date'])),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}