import '../../core/api_client.dart';
import 'facility.dart';

class FacilityRepository {
  final ApiClient api;
  FacilityRepository(this.api);

  Future<List<Facility>> list({String? category}) async {
    final res = await api.dio.get(
      '/api/owner/facilities',
      queryParameters: category == null ? null : {'category': category},
    );
    return (res.data['data'] as List)
        .map((e) => Facility.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> create(String name, String category) =>
      api.dio.post('/api/owner/facilities', data: {'name': name, 'category': category});

  Future<void> update(int id, String name, String category) =>
      api.dio.put('/api/owner/facilities/$id', data: {'name': name, 'category': category});

  Future<void> delete(int id) => api.dio.delete('/api/owner/facilities/$id');
}