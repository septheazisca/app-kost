import '../../core/api_client.dart';
import 'payment.dart';

class PaymentRepository {
  final ApiClient api;
  PaymentRepository(this.api);

  Future<List<Payment>> list({String? status}) async {
    final res = await api.dio.get(
      '/api/owner/payments',
      queryParameters: status == null ? null : {'status': status},
    );
    return (res.data['data'] as List)
        .map((e) => Payment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Payment> detail(int id) async {
    final res = await api.dio.get('/api/owner/payments/$id');
    return Payment.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> approve(int id) => api.dio.post('/api/owner/payments/$id/approve');

  Future<void> reject(int id, String reason) =>
      api.dio.post('/api/owner/payments/$id/reject', data: {'reason': reason});
}