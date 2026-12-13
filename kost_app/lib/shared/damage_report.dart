import 'package:flutter/material.dart';
import '../core/utils.dart';

const damageStatusLabels = {
  'submitted': 'Terkirim',
  'in_review': 'Ditinjau',
  'in_progress': 'Dikerjakan',
  'done': 'Selesai',
  'rejected': 'Ditolak',
};

class DamageReport {
  final int id;
  final String title;
  final String description;
  final String status; // submitted | in_review | in_progress | done | rejected
  final String? ownerNote;
  final String createdAt;
  final String roomNumber;
  final String tenantName; // hanya terisi di sisi pemilik
  final int? expenseId; // hanya terisi di sisi pemilik

  DamageReport({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.ownerNote,
    required this.createdAt,
    required this.roomNumber,
    this.tenantName = '',
    this.expenseId,
  });

  factory DamageReport.fromJson(Map<String, dynamic> j) => DamageReport(
        id: asInt(j['id']),
        title: j['title'],
        description: j['description'],
        status: j['status'],
        ownerNote: j['owner_note'],
        createdAt: j['created_at'],
        roomNumber: j['room_number'] ?? '',
        tenantName: j['tenant_name'] ?? '',
        expenseId: j['expense_id'] == null ? null : asInt(j['expense_id']),
      );

  String get statusLabel => damageStatusLabels[status] ?? status;
}

class DamageStatusChip extends StatelessWidget {
  final String status;
  final String label;
  const DamageStatusChip({super.key, required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final bg = switch (status) {
      'in_review' => Colors.orange.shade100,
      'in_progress' => Colors.blue.shade100,
      'done' => Colors.green.shade100,
      'rejected' => Colors.red.shade100,
      _ => Colors.grey.shade300,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}