import '../../core/api_client.dart';
import 'room.dart';

class RoomRepository {
  final ApiClient api;
  RoomRepository(this.api);

  Future<List<Room>> list({String? status}) async {
    final res = await api.dio.get(
      '/api/owner/rooms',
      queryParameters: status == null ? null : {'status': status},
    );
    return (res.data['data'] as List)
        .map((e) => Room.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Room> detail(int id) async {
    final res = await api.dio.get('/api/owner/rooms/$id');
    return Room.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> save({
    int? id,
    required String roomNumber,
    required int floor,
    required int monthlyPrice,
    String? note,
    required List<int> facilityIds,
  }) {
    final body = {
      'room_number': roomNumber,
      'floor': floor,
      'monthly_price': monthlyPrice,
      'note': note,
      'facility_ids': facilityIds,
    };
    return id == null
        ? api.dio.post('/api/owner/rooms', data: body)
        : api.dio.put('/api/owner/rooms/$id', data: body);
  }

  Future<void> delete(int id) => api.dio.delete('/api/owner/rooms/$id');
}