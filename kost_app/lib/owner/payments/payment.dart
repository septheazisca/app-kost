import '../../core/utils.dart';

class Payment {
  final int id;
  final int invoiceId;
  final int amount;
  final String status; // pending | approved | rejected
  final String? rejectReason;
  final String createdAt;
  final String? reviewedAt;
  final String period;
  final String dueDate;
  final String tenantName;
  final String roomNumber;

  Payment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.status,
    this.rejectReason,
    required this.createdAt,
    this.reviewedAt,
    required this.period,
    required this.dueDate,
    required this.tenantName,
    required this.roomNumber,
  });

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
    id: asInt(j['id']),
    invoiceId: asInt(j['invoice_id']),
    amount: asInt(j['amount']),
    status: j['status'],
    rejectReason: j['reject_reason'],
    createdAt: j['created_at'],
    reviewedAt: j['reviewed_at'],
    period: j['period'],
    dueDate: j['due_date'],
    tenantName: j['tenant_name'],
    roomNumber: j['room_number'],
  );

  String get statusLabel =>
      const {
        'pending': 'Menunggu',
        'approved': 'Diterima',
        'rejected': 'Ditolak',
      }[status] ??
      status;

  /// "13/12/2026 14:30"
  static String stamp(String? s) {
    if (s == null || s.length < 16) return dmy(s);
    return '${dmy(s)} ${s.substring(11, 16)}';
  }
}
