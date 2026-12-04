import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../facilities/facility.dart';
import '../facilities/facility_repository.dart';
import 'room.dart';
import 'room_repository.dart';

class RoomFormPage extends StatefulWidget {
  final RoomRepository repo;
  final FacilityRepository facilityRepo;
  final Room? room; // null = tambah baru (untuk edit, kirim hasil detail)

  const RoomFormPage({
    super.key,
    required this.repo,
    required this.facilityRepo,
    this.room,
  });

  @override
  State<RoomFormPage> createState() => _RoomFormPageState();
}

class _RoomFormPageState extends State<RoomFormPage> {
  late final _number = TextEditingController(text: widget.room?.roomNumber ?? '');
  late final _floor = TextEditingController(text: '${widget.room?.floor ?? 1}');
  late final _price = TextEditingController(
      text: widget.room == null ? '' : '${widget.room!.monthlyPrice}');
  late final _note = TextEditingController(text: widget.room?.note ?? '');
  late final Set<int> _selected = {...?widget.room?.facilities.map((f) => f.id)};

  List<Facility> _facilities = [];
  bool _loadingFacilities = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  Future<void> _loadFacilities() async {
    try {
      final data = await widget.facilityRepo.list(category: 'room');
      if (mounted) setState(() => _facilities = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loadingFacilities = false);
    }
  }

  Future<void> _save() async {
    final number = _number.text.trim();
    final floor = int.tryParse(_floor.text);
    final price = int.tryParse(_price.text);

    if (number.isEmpty) return setState(() => _error = 'Nomor kamar wajib diisi');
    if (floor == null || floor < 1) return setState(() => _error = 'Lantai harus angka minimal 1');
    if (price == null || price < 1) return setState(() => _error = 'Harga sewa wajib diisi');

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repo.save(
        id: widget.room?.id,
        roomNumber: number,
        floor: floor,
        monthlyPrice: price,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        facilityIds: _selected.toList(),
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
    _number.dispose();
    _floor.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.room == null ? 'Tambah Kamar' : 'Edit Kamar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _number,
              decoration: const InputDecoration(
                  labelText: 'Nomor kamar', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _floor,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration:
                  const InputDecoration(labelText: 'Lantai', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Harga sewa per bulan',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            const Text('Fasilitas kamar', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_loadingFacilities)
              const Center(child: CircularProgressIndicator())
            else if (_facilities.isEmpty)
              const Text('Belum ada fasilitas kategori Kamar. Tambahkan dulu di menu Fasilitas.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final f in _facilities)
                    FilterChip(
                      label: Text(f.name),
                      selected: _selected.contains(f.id),
                      onSelected: (on) => setState(() {
                        on ? _selected.add(f.id) : _selected.remove(f.id);
                      }),
                    ),
                ],
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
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