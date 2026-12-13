import 'package:flutter/material.dart';
import '../core/utils.dart';

class PaymentAttempt {
  final int id;
  final int amount;
  final String status; // pending | approved | rejected
  final String? rejectReason;
  final String createdAt;

  PaymentAttempt({
    required this.id,
    required this.amount,
    required this.status,
    this.rejectReason,
    required this.createdAt,
  });

  factory PaymentAttempt.fromJson(Map<String, dynamic> j) => PaymentAttempt(
        id: asInt(j['id']),
        amount: asInt(j['amount']),
        status: j['status'],
        rejectReason: j['reject_reason'],
        createdAt: j['created_at'],
      );

  String get statusLabel => const {
        'pending': 'Menunggu verifikasi',
        'approved': 'Diterima',
        'rejected': 'Ditolak',
      }[status] ?? status;
}

class Invoice {
  final int id;
  final int tenantId;
  final String period;
  final int amount;
  final String dueDate;
  final String status; // unpaid | pending | paid
  final String? paidAt;
  final bool isLate;
  final String tenantName;
  final String roomNumber;
  final List<PaymentAttempt> payments;

  Invoice({
    required this.id,
    required this.tenantId,
    required this.period,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paidAt,
    required this.isLate,
    required this.tenantName,
    required this.roomNumber,
    this.payments = const [],
  });

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        id: asInt(j['id']),
        tenantId: asInt(j['tenant_id']),
        period: j['period'],
        amount: asInt(j['amount']),
        dueDate: j['due_date'],
        status: j['status'],
        paidAt: j['paid_at'],
        isLate: asInt(j['is_late'] ?? 0) == 1,
        tenantName: j['tenant_name'] ?? '',
        roomNumber: j['room_number'] ?? '',
        payments: ((j['payments'] ?? []) as List)
            .map((e) => PaymentAttempt.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// 'late' hanya tampilan: unpaid yang lewat jatuh tempo
  String get displayStatus => (status == 'unpaid' && isLate) ? 'late' : status;

  String get statusLabel => const {
        'unpaid': 'Belum bayar',
        'late': 'Telat',
        'pending': 'Menunggu verifikasi',
        'paid': 'Lunas',
      }[displayStatus] ?? status;
}

class InvoiceStatusChip extends StatelessWidget {
  final Invoice invoice;
  const InvoiceStatusChip({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (invoice.displayStatus) {
      'late' => (Colors.red.shade100, Colors.red.shade900),
      'pending' => (Colors.blue.shade100, Colors.blue.shade900),
      'paid' => (Colors.green.shade100, Colors.green.shade900),
      _ => (Colors.orange.shade100, Colors.orange.shade900),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(invoice.statusLabel, style: TextStyle(fontSize: 12, color: fg)),
    );
  }
}