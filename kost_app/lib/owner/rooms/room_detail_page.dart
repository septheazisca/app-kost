import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import '../facilities/facility_repository.dart';
import 'room.dart';
import 'room_form_page.dart';
import 'room_repository.dart';

class RoomDetailPage extends StatefulWidget {
  final RoomRepository repo;
  final FacilityRepository facilityRepo;
  final int roomId;

  const RoomDetailPage({
    super.key,
    required this.repo,
    required this.facilityRepo,
    required this.roomId,
  });

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  Room? _room;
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
      final room = await widget.repo.detail(widget.roomId);
      if (mounted) setState(() => _room = room);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RoomFormPage(
          repo: widget.repo,
          facilityRepo: widget.facilityRepo,
          room: _room,
        ),
      ),
    );
    if (saved == true) {
      if (mounted) showSnack(context, 'Kamar diperbarui');
      _load();
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus kamar?',
      message: 'Kamar ${_room!.roomNumber} akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await widget.repo.delete(widget.roomId);
      if (mounted) {
        showSnack(context, 'Kamar dihapus');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;
    return Scaffold(
      appBar: AppBar(
        title: Text(room == null ? 'Detail Kamar' : 'Kamar ${room.roomNumber}'),
        actions: [
          if (room != null) ...[
            IconButton(icon: const Icon(Icons.edit), onPressed: _edit),
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
                  ]),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _row('Status', room!.occupied ? 'Terisi' : 'Kosong'),
                    _row('Penghuni', room.tenantName ?? '-'),
                    _row('Lantai', '${room.floor}'),
                    _row('Harga sewa', '${rupiah(room.monthlyPrice)} / bulan'),
                    _row('Catatan', room.note ?? '-'),
                    const SizedBox(height: 16),
                    const Text('Fasilitas', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (room.facilities.isEmpty)
                      const Text('Belum ada fasilitas')
                    else
                      Wrap(
                        spacing: 8,
                        children: [for (final f in room.facilities) Chip(label: Text(f.name))],
                      ),
                  ],
                ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}