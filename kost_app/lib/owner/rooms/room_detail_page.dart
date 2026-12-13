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
  static const Color primary = Color(0xFFC484F5);
  static const Color darkPurple = Color(0xFF8E63C7);
  static const Color background = Color(0xFFFAFAFC);
  static const Color borderColor = Color(0xFFEDE9F6);
  static const Color danger = Color(0xFFD20D0D);

  Room? _room;
  bool _loading = true;
  bool _deleting = false;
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

      if (mounted) {
        setState(() => _room = room);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Hapus Kamar?',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus kamar "${_room!.roomNumber}"? '
            'Data kamar yang dihapus tidak dapat dikembalikan.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF6B7280),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      side: const BorderSide(color: Color(0xFFEDE9F6)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      'Hapus',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    setState(() => _deleting = true);

    try {
      await widget.repo.delete(widget.roomId);

      if (mounted) {
        showSnack(context, 'Kamar dihapus');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, errorMessage(e));
        setState(() => _deleting = false);
      }
    }
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: darkPurple, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF4EBFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: darkPurple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _facilityItem(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EBFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 16, color: darkPurple),
          const SizedBox(width: 7),
          Text(
            name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: darkPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(Room room) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // INFORMASI KAMAR
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Informasi Kamar', Icons.meeting_room_outlined),

              const SizedBox(height: 12),

              _infoRow(
                'Nomor Kamar',
                room.roomNumber,
                Icons.door_front_door_outlined,
              ),

              const Divider(color: borderColor, height: 1),

              _infoRow(
                'Status Kamar',
                room.occupied ? 'Terisi' : 'Kosong',
                room.occupied ? Icons.person : Icons.check_circle_outline,
              ),

              const Divider(color: borderColor, height: 1),

              _infoRow(
                'Penghuni',
                room.tenantName ?? '-',
                Icons.person_outline,
              ),

              const Divider(color: borderColor, height: 1),

              _infoRow('Lantai', '${room.floor}', Icons.layers_outlined),

              const Divider(color: borderColor, height: 1),

              _infoRow(
                'Harga Sewa',
                '${rupiah(room.monthlyPrice)} / bulan',
                Icons.payments_outlined,
              ),

              const Divider(color: borderColor, height: 1),

              _infoRow(
                'Catatan',
                room.note?.isNotEmpty == true ? room.note! : '-',
                Icons.notes_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // FASILITAS KAMAR
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _sectionTitle('Fasilitas Kamar', Icons.chair_outlined),
                  const Spacer(),
                  Text(
                    '${room.facilities.length} fasilitas',
                    style: const TextStyle(
                      fontSize: 12,
                      color: darkPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (room.facilities.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Belum ada fasilitas yang ditambahkan pada kamar ini.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final f in room.facilities) _facilityItem(f.name),
                  ],
                ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // TOMBOL AKSI
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text(
              'Edit Kamar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _deleting ? null : _delete,
            icon: _deleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: danger,
                    ),
                  )
                : const Icon(Icons.delete_outline),
            label: Text(
              _deleting ? 'Menghapus...' : 'Hapus Kamar',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: danger,
              side: const BorderSide(color: danger),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          room == null ? 'Detail Kamar' : 'Kamar ${room.roomNumber}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primary))
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: danger, size: 40),
                  const SizedBox(height: 12),
                  Text(_error!),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          : room == null
          ? const Center(child: Text('Data kamar tidak ditemukan'))
          : _buildDetail(room),
    );
  }
}
