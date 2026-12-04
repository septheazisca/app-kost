import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/snack.dart';
import '../facilities/facility_repository.dart';
import 'room.dart';
import 'room_detail_page.dart';
import 'room_form_page.dart';
import 'room_repository.dart';

class RoomPage extends StatefulWidget {
  final ApiClient api;
  const RoomPage({super.key, required this.api});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  late final _repo = RoomRepository(widget.api);
  late final _facilityRepo = FacilityRepository(widget.api);

  String? _status; // null = semua, 'vacant', 'occupied'
  List<Room> _items = [];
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
      final data = await _repo.list(status: _status);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RoomFormPage(repo: _repo, facilityRepo: _facilityRepo),
      ),
    );
    if (saved == true) {
      if (mounted) showSnack(context, 'Kamar ditambahkan');
      _load();
    }
  }

  Future<void> _openDetail(Room room) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomDetailPage(
          repo: _repo,
          facilityRepo: _facilityRepo,
          roomId: room.id,
        ),
      ),
    );
    _load(); // refresh setelah edit/hapus
  }

  void _setStatus(String? s) {
    _status = s;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kamar')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                    label: const Text('Semua'),
                    selected: _status == null,
                    onSelected: (_) => _setStatus(null)),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Kosong'),
                    selected: _status == 'vacant',
                    onSelected: (_) => _setStatus('vacant')),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Terisi'),
                    selected: _status == 'occupied',
                    onSelected: (_) => _setStatus('occupied')),
              ],
            ),
          ),
          Expanded(
            child: AsyncList<Room>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: 'Belum ada kamar',
              itemBuilder: (ctx, r) => ListTile(
                title: Text('Kamar ${r.roomNumber}'),
                subtitle: Text(
                  'Lantai ${r.floor} · ${rupiah(r.monthlyPrice)}'
                  '${r.occupied ? '\n${r.tenantName}' : ''}',
                ),
                isThreeLine: r.occupied,
                trailing: Chip(
                  label: Text(r.occupied ? 'Terisi' : 'Kosong'),
                  backgroundColor:
                      r.occupied ? Colors.orange.shade100 : Colors.green.shade100,
                ),
                onTap: () => _openDetail(r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}