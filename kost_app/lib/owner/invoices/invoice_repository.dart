import '../../core/api_client.dart';
import '../../shared/invoice.dart';

class InvoiceRepository {
  final ApiClient api;
  InvoiceRepository(this.api);

  Future<List<Invoice>> list({String? period, String? status}) async {
    final res = await api.dio.get('/api/owner/invoices', queryParameters: {
      if (period != null) 'period': period,
      if (status != null) 'status': status,
    });
    return (res.data['data'] as List)
        .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Invoice> detail(int id) async {
    final res = await api.dio.get('/api/owner/invoices/$id');
    return Invoice.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  /// Mengembalikan {period, due_date, created, skipped}
  Future<Map<String, dynamic>> generate(String period) async {
    final res = await api.dio.post('/api/owner/invoices/generate', data: {'period': period});
    return res.data['data'] as Map<String, dynamic>;
  }
}