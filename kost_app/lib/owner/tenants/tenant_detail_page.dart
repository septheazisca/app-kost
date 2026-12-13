
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_form_page.dart';
import 'tenant_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantDetailPage extends StatefulWidget {
  final TenantRepository repo;
  final RoomRepository roomRepo;
  final int tenantId;

  const TenantDetailPage({
    super.key,
    required this.repo,
    required this.roomRepo,
    required this.tenantId,
  });

  @override
  State<TenantDetailPage> createState() => _TenantDetailPageState();
}

class _TenantDetailPageState extends State<TenantDetailPage> {
  Tenant? _tenant;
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
      final t = await widget.repo.detail(widget.tenantId);
      if (mounted) setState(() => _tenant = t);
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
        builder: (_) => TenantFormPage(
          repo: widget.repo,
          roomRepo: widget.roomRepo,
          tenant: _tenant,
        ),
      ),
    );

    if (saved == true) {
      if (mounted) showSnack(context, 'Penyewa diperbarui');
      _load();
    }
  }

  Future<void> _resetPassword() async {
    final t = _tenant!;

    final ok = await confirmDialog(
      context,
      title: 'Reset password?',
      message:
          'Password ${t.fullName} dikembalikan ke nomor telepon dan wajib diganti saat login berikutnya.',
      confirmLabel: 'Reset',
    );

    if (!ok) return;

    try {
      await widget.repo.resetPassword(t.id);
      if (mounted) {
        showSnack(context, 'Password dikembalikan ke nomor telepon');
      }
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  Future<void> _checkout() async {
    final t = _tenant!;
    final moveIn = DateTime.parse(t.moveInDate);
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now.isBefore(moveIn) ? moveIn : now,
      firstDate: moveIn,
      lastDate: DateTime(2100),
      helpText: 'Tanggal keluar',
    );

    if (date == null || !mounted) return;

    final ok = await confirmDialog(
      context,
      title: 'Checkout penyewa?',
      message:
          '${t.fullName} akan dinonaktifkan dan Kamar ${t.roomNumber} kembali kosong. Tanggal keluar: ${dmy(ymd(date))}.',
      confirmLabel: 'Checkout',
    );

    if (!ok) return;

    try {
      await widget.repo.checkout(t.id, ymd(date));
      if (mounted) showSnack(context, 'Checkout berhasil');
      _load();
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  Future<void> _delete() async {
    final t = _tenant!;

    final ok = await confirmDialog(
      context,
      title: 'Hapus penyewa?',
      message:
          'Data ${t.fullName} dan akun loginnya akan dihapus permanen.',
      confirmLabel: 'Hapus',
    );

    if (!ok) return;

    try {
      await widget.repo.delete(t.id);

      if (mounted) {
        showSnack(context, 'Penyewa dihapus');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _tenant;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Detail Penyewa',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryPurple,
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _load,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Informasi utama penyewa
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: lightPurple,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.person_outline,
                                  color: primaryPurple,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t!.fullName,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Kamar ${t.roomNumber}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.isActive
                                      ? const Color(0xFFE5F5EA)
                                      : const Color(0xFFEEEEEE),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  t.isActive ? 'Aktif' : 'Nonaktif',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: t.isActive
                                        ? Colors.green.shade700
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Informasi penyewa
                    _sectionCard(
                      title: 'Informasi Penyewa',
                      icon: Icons.person_outline,
                      children: [
                        _infoRow('Nama lengkap', t.fullName),
                        _infoRow('Nomor telepon', t.phone),
                        _infoRow(
                          'Kontak darurat',
                          t.emergencyContact ?? '-',
                        ),
                        _infoRow(
                          'Status nikah',
                          maritalLabels[t.maritalStatus] ?? '-',
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Informasi kamar
                    _sectionCard(
                      title: 'Informasi Sewa',
                      icon: Icons.meeting_room_outlined,
                      children: [
                        _infoRow(
                          'Kamar',
                          'Kamar ${t.roomNumber}',
                        ),
                        _infoRow(
                          'Lantai',
                          'Lantai ${t.floor}',
                        ),
                        _infoRow(
                          'Harga sewa',
                          '${rupiah(t.monthlyPrice)} / bulan',
                        ),
                        _infoRow(
                          'Tanggal masuk',
                          dmy(t.moveInDate),
                        ),
                        _infoRow(
                          'Tanggal keluar',
                          dmy(t.moveOutDate),
                          isLast: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Tombol edit
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _edit,
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        label: const Text(
                          'Edit Data Penyewa',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    if (t.isActive) ...[
                      const SizedBox(height: 10),

                      SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: _resetPassword,
                          icon: const Icon(Icons.lock_reset, size: 19),
                          label: const Text('Reset Password'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryPurple,
                            side: const BorderSide(
                              color: primaryPurple,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: _checkout,
                          icon: const Icon(Icons.logout, size: 19),
                          label: const Text('Checkout Penyewa'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange.shade800,
                            side: BorderSide(
                              color: Colors.orange.shade300,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: _delete,
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 19,
                        ),
                        label: const Text('Hapus Penyewa'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD20D0D),
                          side: const BorderSide(
                            color: Color(0xFFD20D0D),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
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
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        top: 9,
        bottom: isLast ? 0 : 13,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
