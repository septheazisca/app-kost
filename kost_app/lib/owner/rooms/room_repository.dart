
import '../../core/api_client.dart';
import 'room.dart';

class RoomRepository {
  final ApiClient api;

  RoomRepository(this.api);

  // Mengambil daftar kamar
  Future<List<Room>> list({String? status}) async {
    final response = await api.dio.get(
      '/api/owner/rooms',
      queryParameters: status == null
          ? null
          : {'status': status},
    );

    final data = response.data['data'] as List;

    return data
        .map(
          (item) => Room.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // Mengambil detail kamar beserta fasilitas
  Future<Room> detail(int id) async {
    final response = await api.dio.get(
      '/api/owner/rooms/$id',
    );

    return Room.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // Menambah atau memperbarui kamar
  Future<void> save({
    int? id,
    required String roomNumber,
    required int floor,
    required int monthlyPrice,
    String? note,
    required List<int> facilityIds,
  }) async {
    final body = {
      'room_number': roomNumber,
      'floor': floor,
      'monthly_price': monthlyPrice,
      'note': note,
      'facility_ids': facilityIds,
    };

    if (id == null) {
      await api.dio.post(
        '/api/owner/rooms',
        data: body,
      );
    } else {
      await api.dio.put(
        '/api/owner/rooms/$id',
        data: body,
      );
    }
  }

  // Menghapus kamar
  Future<void> delete(int id) async {
    await api.dio.delete(
      '/api/owner/rooms/$id',
    );
  }
}
