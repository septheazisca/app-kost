import '../../core/utils.dart';

const expenseCategories = {
  'listrik': 'Listrik',
  'air': 'Air',
  'perbaikan': 'Perbaikan',
  'kebersihan': 'Kebersihan',
  'lainnya': 'Lainnya',
};

class Expense {
  final int id;
  final String title;
  final String category;
  final int amount;
  final String expenseDate;
  final String? note;
  final int? damageReportId;

  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.note,
    this.damageReportId,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: asInt(j['id']),
        title: j['title'],
        category: j['category'],
        amount: asInt(j['amount']),
        expenseDate: j['expense_date'],
        note: j['note'],
        damageReportId: j['damage_report_id'] == null ? null : asInt(j['damage_report_id']),
      );

  String get categoryLabel => expenseCategories[category] ?? category;
}