import '../../core/utils.dart';

class FacilityRef {
  final int id;
  final String name;
  FacilityRef({required this.id, required this.name});

  factory FacilityRef.fromJson(Map<String, dynamic> j) =>
      FacilityRef(id: asInt(j['id']), name: j['name']);
}

class Room {
  final int id;
  final String roomNumber;
  final int floor;
  final int monthlyPrice;
  final String? note;
  final int? tenantId;
  final String? tenantName;
  final List<FacilityRef> facilities; // hanya terisi di endpoint detail

  Room({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.monthlyPrice,
    this.note,
    this.tenantId,
    this.tenantName,
    this.facilities = const [],
  });

  bool get occupied => tenantId != null;

  factory Room.fromJson(Map<String, dynamic> j) => Room(
        id: asInt(j['id']),
        roomNumber: j['room_number'],
        floor: asInt(j['floor']),
        monthlyPrice: asInt(j['monthly_price']),
        note: j['note'],
        tenantId: j['tenant_id'] == null ? null : asInt(j['tenant_id']),
        tenantName: j['tenant_name'],
        facilities: ((j['facilities'] ?? []) as List)
            .map((e) => FacilityRef.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}