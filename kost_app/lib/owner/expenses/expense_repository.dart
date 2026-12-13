import '../../core/api_client.dart';
import 'expense.dart';

class ExpenseRepository {
  final ApiClient api;
  ExpenseRepository(this.api);

  Future<List<Expense>> list({String? month}) async {
    final res = await api.dio.get(
      '/api/owner/expenses',
      queryParameters: month == null ? null : {'month': month},
    );
    return (res.data['data'] as List)
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save({
    int? id,
    int? damageReportId,
    required String title,
    required String category,
    required int amount,
    required String expenseDate,
    String? note,
  }) {
    final body = {
      'title': title,
      'category': category,
      'amount': amount,
      'expense_date': expenseDate,
      'note': note,
    };
    if (damageReportId != null) {
      return api.dio.post(
        '/api/owner/damage-reports/$damageReportId/to-expense',
        data: body,
      );
    }
    return id == null
        ? api.dio.post('/api/owner/expenses', data: body)
        : api.dio.put('/api/owner/expenses/$id', data: body);
  }

  Future<void> delete(int id) => api.dio.delete('/api/owner/expenses/$id');
}
