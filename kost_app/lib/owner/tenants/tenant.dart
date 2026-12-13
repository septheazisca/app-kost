import '../../core/utils.dart';

const maritalLabels = {
  'single': 'Belum menikah',
  'married': 'Menikah',
  'divorced': 'Cerai',
  'widowed': 'Janda/Duda',
};

class Tenant {
  final int id;
  final String fullName;
  final String phone;
  final String? emergencyContact;
  final String maritalStatus;
  final int roomId;
  final String roomNumber;
  final int floor;
  final int monthlyPrice;
  final String moveInDate;
  final String? moveOutDate;
  final bool isActive;

  Tenant({
    required this.id,
    required this.fullName,
    required this.phone,
    this.emergencyContact,
    required this.maritalStatus,
    required this.roomId,
    required this.roomNumber,
    required this.floor,
    required this.monthlyPrice,
    required this.moveInDate,
    this.moveOutDate,
    required this.isActive,
  });

  factory Tenant.fromJson(Map<String, dynamic> j) => Tenant(
        id: asInt(j['id']),
        fullName: j['full_name'],
        phone: j['phone'],
        emergencyContact: j['emergency_contact'],
        maritalStatus: j['marital_status'],
        roomId: asInt(j['room_id']),
        roomNumber: j['room_number'],
        floor: asInt(j['floor']),
        monthlyPrice: asInt(j['monthly_price']),
        moveInDate: j['move_in_date'],
        moveOutDate: j['move_out_date'],
        isActive: asInt(j['is_active']) == 1,
      );
}