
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
  final Room? room;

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
  static const Color primary = Color(0xFFC484F5);
  static const Color darkPurple = Color(0xFF8E63C7);
  static const Color background = Color(0xFFFAFAFC);
  static const Color borderColor = Color(0xFFEDE9F6);
  static const Color danger = Color(0xFFD20D0D);

  late final _number = TextEditingController(
    text: widget.room?.roomNumber ?? '',
  );

  late final _floor = TextEditingController(
    text: '${widget.room?.floor ?? 1}',
  );

  late final _price = TextEditingController(
    text: widget.room == null ? '' : '${widget.room!.monthlyPrice}',
  );

  late final _note = TextEditingController(
    text: widget.room?.note ?? '',
  );

  late final Set<int> _selected = {
    ...?widget.room?.facilities.map((f) => f.id),
  };

  List<Facility> _facilities = [];

  bool _loadingFacilities = true;
  bool _saving = false;
  bool _deleting = false;

  String? _error;

  bool get isEdit => widget.room != null;

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  Future<void> _loadFacilities() async {
    try {
      final data = await widget.facilityRepo.list(category: 'room');

      if (mounted) {
        setState(() => _facilities = data);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _loadingFacilities = false);
      }
    }
  }

  Future<void> _save() async {
    final number = _number.text.trim();
    final floor = int.tryParse(_floor.text);
    final price = int.tryParse(_price.text);

    if (number.isEmpty) {
      setState(() => _error = 'Nomor kamar wajib diisi');
      return;
    }

    if (floor == null || floor < 1) {
      setState(() => _error = 'Lantai harus angka minimal 1');
      return;
    }

    if (price == null || price < 1) {
      setState(() => _error = 'Harga sewa wajib diisi');
      return;
    }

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
        note: _note.text.trim().isEmpty
            ? null
            : _note.text.trim(),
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

  Future<void> _delete() async {
    if (widget.room == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Hapus kamar?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Kamar "${widget.room!.roomNumber}" akan dihapus. '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _deleting = true;
      _error = null;
    });

    try {
      await widget.repo.delete(widget.room!.id);

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
          _deleting = false;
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

  InputDecoration _decoration(
    String label, {
    String? prefix,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      prefixIcon: icon == null ? null : Icon(icon, color: darkPurple),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          isEdit ? 'Edit Kamar' : 'Tambah Kamar',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  _sectionTitle(
                    'Informasi Kamar',
                    Icons.meeting_room_outlined,
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _number,
                    decoration: _decoration(
                      'Nomor kamar',
                      icon: Icons.door_front_door_outlined,
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _floor,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _decoration(
                      'Lantai',
                      icon: Icons.layers_outlined,
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _decoration(
                      'Harga sewa per bulan',
                      prefix: 'Rp ',
                      icon: Icons.payments_outlined,
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _note,
                    maxLines: 3,
                    decoration: _decoration(
                      'Catatan (opsional)',
                      icon: Icons.notes_outlined,
                    ),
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
                      _sectionTitle(
                        'Fasilitas Kamar',
                        Icons.chair_outlined,
                      ),
                      const Spacer(),
                      if (!_loadingFacilities)
                        Text(
                          '${_selected.length} dipilih',
                          style: const TextStyle(
                            color: darkPurple,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Pilih fasilitas yang tersedia di kamar ini.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (_loadingFacilities)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: primary,
                        ),
                      ),
                    )
                  else if (_facilities.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Belum ada fasilitas kategori Kamar. '
                        'Tambahkan terlebih dahulu melalui menu Fasilitas.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        for (final f in _facilities)
                          FilterChip(
                            label: Text(f.name),
                            selected: _selected.contains(f.id),
                            showCheckmark: true,
                            selectedColor: primary.withOpacity(0.18),
                            backgroundColor: background,
                            checkmarkColor: darkPurple,
                            side: BorderSide(
                              color: _selected.contains(f.id)
                                  ? primary
                                  : borderColor,
                            ),
                            labelStyle: TextStyle(
                              color: _selected.contains(f.id)
                                  ? darkPurple
                                  : Colors.black87,
                              fontWeight: _selected.contains(f.id)
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            onSelected: (on) {
                              setState(() {
                                if (on) {
                                  _selected.add(f.id);
                                } else {
                                  _selected.remove(f.id);
                                }
                              });
                            },
                          ),
                      ],
                    ),

                  if (_selected.isNotEmpty && _facilities.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(color: borderColor),
                    const SizedBox(height: 8),
                    const Text(
                      'Fasilitas terpilih',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final f in _facilities)
                          if (_selected.contains(f.id))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4EBFC),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: darkPurple,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    f.name,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: darkPurple,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // PESAN ERROR
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: danger,
                    fontSize: 13,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // TOMBOL SIMPAN
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: (_saving || _deleting) ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _saving
                      ? 'Menyimpan...'
                      : isEdit
                          ? 'Simpan Perubahan'
                          : 'Simpan Kamar',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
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

            // TOMBOL HAPUS KHUSUS MODE EDIT
            if (isEdit) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: (_saving || _deleting) ? null : _delete,
                  icon: _deleting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: danger,
                          ),
                        )
                      : const Icon(Icons.delete_outline),
                  label: Text(
                    _deleting ? 'Menghapus...' : 'Hapus Kamar',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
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
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
