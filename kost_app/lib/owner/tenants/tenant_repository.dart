import '../../core/api_client.dart';
import 'tenant.dart';

class TenantRepository {
  final ApiClient api;
  TenantRepository(this.api);

  Future<List<Tenant>> list({String? status}) async {
    final res = await api.dio.get(
      '/api/owner/tenants',
      queryParameters: status == null ? null : {'status': status},
    );
    return (res.data['data'] as List)
        .map((e) => Tenant.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Tenant> detail(int id) async {
    final res = await api.dio.get('/api/owner/tenants/$id');
    return Tenant.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> save({
    int? id,
    required String fullName,
    required String phone,
    String? emergencyContact,
    required String maritalStatus,
    required int roomId,
    required String moveInDate,
  }) {
    final body = {
      'full_name': fullName,
      'phone': phone,
      'emergency_contact': emergencyContact,
      'marital_status': maritalStatus,
      'room_id': roomId,
      'move_in_date': moveInDate,
    };
    return id == null
        ? api.dio.post('/api/owner/tenants', data: body)
        : api.dio.put('/api/owner/tenants/$id', data: body);
  }

  Future<void> delete(int id) => api.dio.delete('/api/owner/tenants/$id');

  Future<void> resetPassword(int id) =>
      api.dio.post('/api/owner/tenants/$id/reset-password');

  Future<void> checkout(int id, String moveOutDate) => api.dio
      .post('/api/owner/tenants/$id/checkout', data: {'move_out_date': moveOutDate});
}