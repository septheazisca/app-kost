
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../rooms/room.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantFormPage extends StatefulWidget {
  final TenantRepository repo;
  final RoomRepository roomRepo;
  final Tenant? tenant;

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
  late final _name =
      TextEditingController(text: widget.tenant?.fullName ?? '');

  late final _phone =
      TextEditingController(text: widget.tenant?.phone ?? '');

  late final _emergency =
      TextEditingController(text: widget.tenant?.emergencyContact ?? '');

  late String _marital = widget.tenant?.maritalStatus ?? 'single';

  late int? _roomId = widget.tenant?.roomId;

  late DateTime? _moveIn = widget.tenant == null
      ? DateTime.now()
      : DateTime.parse(widget.tenant!.moveInDate);

  List<Room> _rooms = [];
  bool _loadingRooms = true;
  bool _saving = false;
  String? _error;

  bool get _roomLocked =>
      widget.tenant != null && !widget.tenant!.isActive;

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
            monthlyPrice: t.monthlyPrice,
          ),
        ];
      } else {
        rooms = await widget.roomRepo.list(status: 'vacant');

        if (t != null && !rooms.any((r) => r.id == t.roomId)) {
          rooms.insert(
            0,
            Room(
              id: t.roomId,
              roomNumber: t.roomNumber,
              floor: t.floor,
              monthlyPrice: t.monthlyPrice,
            ),
          );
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF333333),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _moveIn = picked);
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();

    if (name.isEmpty) {
      return setState(() => _error = 'Nama lengkap wajib diisi');
    }

    if (phone.length < 9 || phone.length > 15) {
      return setState(
        () => _error = 'Nomor telepon harus 9-15 digit',
      );
    }

    if (_roomId == null) {
      return setState(() => _error = 'Pilih kamar');
    }

    if (_moveIn == null) {
      return setState(() => _error = 'Pilih tanggal masuk');
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.repo.save(
        id: widget.tenant?.id,
        fullName: name,
        phone: phone,
        emergencyContact: _emergency.text.trim().isEmpty
            ? null
            : _emergency.text.trim(),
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
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: Text(
          widget.tenant == null ? 'Tambah Penyewa' : 'Edit Penyewa',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Informasi pribadi
            _sectionCard(
              title: 'Informasi Pribadi',
              icon: Icons.person_outline,
              children: [
                _buildTextField(
                  controller: _name,
                  label: 'Nama lengkap',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.person_outline,
                  capitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _phone,
                  label: 'Nomor telepon',
                  hint: 'Contoh: 081234567890',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  helper: 'Dipakai sebagai username dan password awal',
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _emergency,
                  label: 'Kontak darurat',
                  hint: 'Masukkan nomor kontak darurat',
                  icon: Icons.contact_phone_outlined,
                  keyboardType: TextInputType.phone,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  helper: 'Opsional',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _marital,
                  isExpanded: true,
                  decoration: _inputDecoration(
                    label: 'Status pernikahan',
                    icon: Icons.favorite_border,
                  ),
                  items: [
                    for (final e in maritalLabels.entries)
                      DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _marital = v);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Informasi sewa
            _sectionCard(
              title: 'Informasi Sewa',
              icon: Icons.meeting_room_outlined,
              children: [
                if (_loadingRooms)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: primaryPurple,
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    value: _roomId,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      label: 'Pilih kamar',
                      icon: Icons.door_front_door_outlined,
                      helper: noRooms ? 'Tidak ada kamar kosong' : null,
                    ),
                    items: [
                      for (final r in _rooms)
                        DropdownMenuItem(
                          value: r.id,
                          child: Text(
                            'Kamar ${r.roomNumber} · Lantai ${r.floor} · ${rupiah(r.monthlyPrice)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _roomLocked
                        ? null
                        : (v) => setState(() => _roomId = v),
                  ),

                if (_roomLocked) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Kamar tidak dapat diubah karena penyewa sudah nonaktif.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: _inputDecoration(
                      label: 'Tanggal masuk',
                      icon: Icons.calendar_today_outlined,
                    ),
                    child: Text(
                      _moveIn == null ? '-' : dmy(ymd(_moveIn!)),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Error
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFFFCCCC),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Tombol simpan
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: (_saving || noRooms || _loadingRooms)
                    ? null
                    : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: primaryPurple,
                size: 21,
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(
            height: 1,
            color: Color(0xFFEEEEEE),
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    List<TextInputFormatter>? formatters,
    String? helper,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      inputFormatters: formatters,
      decoration: _inputDecoration(
        label: label,
        hint: hint,
        icon: icon,
        helper: helper,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? helper,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: Icon(
        icon,
        color: primaryPurple,
        size: 21,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFE0DDE5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFE0DDE5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: primaryPurple,
          width: 1.5,
        ),
      ),
    );
  }
}
