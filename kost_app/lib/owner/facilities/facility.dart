import '../../core/utils.dart';

class Facility {
  final int id;
  final String name;
  final String category; // 'room' | 'common'
  final int usedCount;

  Facility({
    required this.id,
    required this.name,
    required this.category,
    required this.usedCount,
  });

  factory Facility.fromJson(Map<String, dynamic> j) => Facility(
        id: asInt(j['id']),
        name: j['name'],
        category: j['category'],
        usedCount: asInt(j['used_count'] ?? 0),
      );

  String get categoryLabel => category == 'room' ? 'Kamar' : 'Bersama';
}