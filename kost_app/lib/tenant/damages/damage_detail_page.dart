import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/damage_report.dart';
import '../../shared/proof_page.dart';
import '../../shared/proof_view.dart';

class DamageDetailPage extends StatelessWidget {
  final ApiClient api;
  final DamageReport report;
  const DamageDetailPage({super.key, required this.api, required this.report});

  @override
  Widget build(BuildContext context) {
    final photoPath = '/api/tenant/damage-reports/${report.id}/photo';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: DamageStatusChip(status: report.status, label: report.statusLabel),
          ),
          const SizedBox(height: 12),
          Text(report.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${dmy(report.createdAt)} · Kamar ${report.roomNumber}',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Text(report.description),
          if (report.ownerNote != null && report.ownerNote!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Catatan pemilik', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(report.ownerNote!),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Text('Foto (ketuk untuk perbesar)',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProofPage(api: api, path: photoPath)),
            ),
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: ProofView(api: api, path: photoPath),
            ),
          ),
        ],
      ),
    );
  }
}