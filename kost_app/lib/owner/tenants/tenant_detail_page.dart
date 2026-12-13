import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_form_page.dart';
import 'tenant_repository.dart';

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
      if (mounted) showSnack(context, 'Password dikembalikan ke nomor telepon');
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
      message: 'Data ${t.fullName} dan akun loginnya akan dihapus permanen.',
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
      appBar: AppBar(title: Text(t?.fullName ?? 'Detail Penyewa')),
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(t!.isActive ? 'Aktif' : 'Nonaktif'),
                        backgroundColor:
                            t.isActive ? Colors.green.shade100 : Colors.grey.shade300,
                      ),
                    ),
                    _row('Telepon', t.phone),
                    _row('Kontak darurat', t.emergencyContact ?? '-'),
                    _row('Status nikah', maritalLabels[t.maritalStatus] ?? '-'),
                    _row('Kamar', 'Kamar ${t.roomNumber} · Lantai ${t.floor}'),
                    _row('Harga sewa', '${rupiah(t.monthlyPrice)} / bulan'),
                    _row('Tanggal masuk', dmy(t.moveInDate)),
                    _row('Tanggal keluar', dmy(t.moveOutDate)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                        onPressed: _edit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit data')),
                    if (t.isActive) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                          onPressed: _resetPassword,
                          icon: const Icon(Icons.lock_reset),
                          label: const Text('Reset password')),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                          onPressed: _checkout,
                          icon: const Icon(Icons.logout),
                          label: const Text('Checkout')),
                    ],
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text('Hapus penyewa', style: TextStyle(color: Colors.red)),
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
            SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}