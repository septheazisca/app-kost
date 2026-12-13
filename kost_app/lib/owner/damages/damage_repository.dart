import '../../core/api_client.dart';
import '../../shared/damage_report.dart';

class OwnerDamageRepository {
  final ApiClient api;
  OwnerDamageRepository(this.api);

  Future<List<DamageReport>> list({String? status}) async {
    final res = await api.dio.get(
      '/api/owner/damage-reports',
      queryParameters: status == null ? null : {'status': status},
    );
    return (res.data['data'] as List)
        .map((e) => DamageReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DamageReport> detail(int id) async {
    final res = await api.dio.get('/api/owner/damage-reports/$id');
    return DamageReport.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> updateStatus(int id, String status, String note) =>
      api.dio.put('/api/owner/damage-reports/$id/status',
          data: {'status': status, 'owner_note': note});
}