import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';

class VacantRoom {
  final int id;
  final String roomNumber;
  final int floor;
  final int monthlyPrice;
  final String? note;
  final List<String> facilities;

  VacantRoom({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.monthlyPrice,
    this.note,
    required this.facilities,
  });

  factory VacantRoom.fromJson(Map<String, dynamic> j) => VacantRoom(
        id: asInt(j['id']),
        roomNumber: j['room_number'],
        floor: asInt(j['floor']),
        monthlyPrice: asInt(j['monthly_price']),
        note: j['note'],
        facilities:
            ((j['facilities'] ?? []) as List).map((e) => e['name'] as String).toList(),
      );
}

class VacantRoomPage extends StatefulWidget {
  final ApiClient api;
  const VacantRoomPage({super.key, required this.api});

  @override
  State<VacantRoomPage> createState() => _VacantRoomPageState();
}

class _VacantRoomPageState extends State<VacantRoomPage> {
  List<VacantRoom> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.api.dio.get('/api/tenant/rooms/vacant');
      final data = (res.data['data'] as List)
          .map((e) => VacantRoom.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kamar Kosong')),
      body: AsyncList<VacantRoom>(
        loading: _loading,
        error: _error,
        items: _items,
        onRefresh: _load,
        emptyText: 'Tidak ada kamar kosong saat ini',
        itemBuilder: (ctx, r) => ListTile(
          title: Text('Kamar ${r.roomNumber} · Lantai ${r.floor}'),
          subtitle: Text([
            '${rupiah(r.monthlyPrice)} / bulan',
            if (r.facilities.isNotEmpty) r.facilities.join(', '),
            if (r.note != null) r.note!,
          ].join('\n')),
          isThreeLine: r.facilities.isNotEmpty || r.note != null,
        ),
      ),
    );
  }
}