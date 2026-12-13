import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../rooms/room.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_repository.dart';

class TenantFormPage extends StatefulWidget {
  final TenantRepository repo;
  final RoomRepository roomRepo;
  final Tenant? tenant; // null = tambah baru

  const TenantFormPage({
    super.key,
    required this.repo,
    required this.roomRepo,
    this.tenant,
  });

  @override
  State<TenantFormPage> createState() => _TenantFormPageState();
}

class _TenantFormPageState extends State<TenantFormPage> {
  late final _name = TextEditingController(text: widget.tenant?.fullName ?? '');
  late final _phone = TextEditingController(text: widget.tenant?.phone ?? '');
  late final _emergency =
      TextEditingController(text: widget.tenant?.emergencyContact ?? '');
  late String _marital = widget.tenant?.maritalStatus ?? 'single';
  late int? _roomId = widget.tenant?.roomId;
  late DateTime? _moveIn =
      widget.tenant == null ? DateTime.now() : DateTime.parse(widget.tenant!.moveInDate);

  List<Room> _rooms = [];
  bool _loadingRooms = true;
  bool _saving = false;
  String? _error;

  bool get _roomLocked => widget.tenant != null && !widget.tenant!.isActive;

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    try {
      final t = widget.tenant;
      List<Room> rooms;
      if (_roomLocked) {
        rooms = [
          Room(
              id: t!.roomId,
              roomNumber: t.roomNumber,
              floor: t.floor,
              monthlyPrice: t.monthlyPrice)
        ];
      } else {
        rooms = await widget.roomRepo.list(status: 'vacant');
        // saat edit, kamar yang sedang ditempati harus tetap muncul di pilihan
        if (t != null && !rooms.any((r) => r.id == t.roomId)) {
          rooms.insert(
              0,
              Room(
                  id: t.roomId,
                  roomNumber: t.roomNumber,
                  floor: t.floor,
                  monthlyPrice: t.monthlyPrice));
        }
      }
      if (mounted) setState(() => _rooms = rooms);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loadingRooms = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _moveIn ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Tanggal masuk',
    );
    if (picked != null) setState(() => _moveIn = picked);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();

    if (name.isEmpty) return setState(() => _error = 'Nama lengkap wajib diisi');
    if (phone.length < 9 || phone.length > 15) {
      return setState(() => _error = 'Nomor telepon harus 9-15 digit');
    }
    if (_roomId == null) return setState(() => _error = 'Pilih kamar');
    if (_moveIn == null) return setState(() => _error = 'Pilih tanggal masuk');

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repo.save(
        id: widget.tenant?.id,
        fullName: name,
        phone: phone,
        emergencyContact: _emergency.text.trim().isEmpty ? null : _emergency.text.trim(),
        maritalStatus: _marital,
        roomId: _roomId!,
        moveInDate: ymd(_moveIn!),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _emergency.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noRooms = !_loadingRooms && _rooms.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(widget.tenant == null ? 'Tambah Penyewa' : 'Edit Penyewa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama lengkap', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nomor telepon',
                helperText: 'Dipakai sebagai username dan password awal',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emergency,
              decoration: const InputDecoration(
                  labelText: 'Kontak darurat (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _marital,
              decoration: const InputDecoration(
                  labelText: 'Status pernikahan', border: OutlineInputBorder()),
              items: [
                for (final e in maritalLabels.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _marital = v!),
            ),
            const SizedBox(height: 16),
            if (_loadingRooms)
              const Center(child: CircularProgressIndicator())
            else
              DropdownButtonFormField<int>(
                value: _roomId,
                decoration: InputDecoration(
                  labelText: 'Kamar',
                  helperText: noRooms ? 'Tidak ada kamar kosong' : null,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final r in _rooms)
                    DropdownMenuItem(
                      value: r.id,
                      child: Text('Kamar ${r.roomNumber} · Lantai ${r.floor} · ${rupiah(r.monthlyPrice)}'),
                    ),
                ],
                onChanged: _roomLocked ? null : (v) => setState(() => _roomId = v),
              ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Tanggal masuk',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today)),
                child: Text(_moveIn == null ? '-' : dmy(ymd(_moveIn!))),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_saving || noRooms) ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}