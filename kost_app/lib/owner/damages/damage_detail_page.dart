
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/damage_report.dart';
import '../../shared/proof_page.dart';
import '../../shared/proof_view.dart';
import '../../shared/snack.dart';
import '../expenses/expense_form_page.dart';
import '../expenses/expense_repository.dart';
import 'damage_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class OwnerDamageDetailPage extends StatefulWidget {
  final ApiClient api;
  final OwnerDamageRepository repo;
  final int reportId;

  const OwnerDamageDetailPage({
    super.key,
    required this.api,
    required this.repo,
    required this.reportId,
  });

  @override
  State<OwnerDamageDetailPage> createState() =>
      _OwnerDamageDetailPageState();
}

class _OwnerDamageDetailPageState extends State<OwnerDamageDetailPage> {
  late final _expenseRepo = ExpenseRepository(widget.api);
  final _note = TextEditingController();

  DamageReport? _report;
  String _status = 'submitted';
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _formError;

  String get _photoPath =>
      '/api/owner/damage-reports/${widget.reportId}/photo';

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
      final r = await widget.repo.detail(widget.reportId);

      if (mounted) {
        setState(() {
          _report = r;
          _status = r.status;
          _note.text = r.ownerNote ?? '';
          _formError = null;
        });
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

  Future<void> _saveStatus() async {
    final note = _note.text.trim();

    if (_status == 'rejected' && note.isEmpty) {
      setState(() {
        _formError = 'Catatan wajib diisi bila laporan ditolak';
      });
      return;
    }

    setState(() {
      _saving = true;
      _formError = null;
    });

    try {
      await widget.repo.updateStatus(
        widget.reportId,
        _status,
        note,
      );

      if (mounted) {
        showSnack(context, 'Status laporan diperbarui');
      }

      await _load();
    } catch (e) {
      if (mounted) {
        setState(() => _formError = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _toExpense() async {
    final r = _report!;

    var title = 'Perbaikan: ${r.title}';

    if (title.length > 150) {
      title = title.substring(0, 150);
    }

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseFormPage(
          repo: _expenseRepo,
          damageReportId: r.id,
          prefillTitle: title,
          prefillNote: 'Kamar ${r.roomNumber}, dilaporkan ${r.tenantName}',
        ),
      ),
    );

    if (saved == true) {
      if (mounted) {
        showSnack(context, 'Pengeluaran dicatat dari laporan ini');
      }

      _load();
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _report;

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: primaryPurple,
          secondary: primaryPurple,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: primaryPurple,
          selectionColor: Color(0x55A855E8),
          selectionHandleColor: primaryPurple,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: primaryPurple,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: pageBackground,
          labelStyle: const TextStyle(
            color: Color(0xFF777777),
            fontSize: 13,
          ),
          floatingLabelStyle: const TextStyle(
            color: primaryPurple,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: primaryPurple,
              width: 1.3,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: pageBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'Detail Laporan',
            style: TextStyle(
              color: Color(0xFF333333),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: primaryPurple,
                ),
              )
            : _error != null
                ? _buildError()
                : r == null
                    ? _buildError()
                    : _buildContent(r),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: primaryPurple,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Data laporan tidak ditemukan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _load,
              style: FilledButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(DamageReport r) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _buildHeader(r),

        const SizedBox(height: 16),

        _buildInformation(r),

        const SizedBox(height: 16),

        _buildPhoto(),

        const SizedBox(height: 16),

        _buildFollowUp(),

        const SizedBox(height: 16),

        _buildExpenseSection(r),
      ],
    );
  }

  // Header informasi laporan.
  Widget _buildHeader(DamageReport r) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFC16BEA),
            Color(0xFFA855E8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.home_repair_service_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const Spacer(),
              _buildStatusBadge(r.status, r.statusLabel),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            r.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Dilaporkan pada ${dmy(r.createdAt)}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, String label) {
    Color background;
    IconData icon;

    switch (status) {
      case 'done':
        background = const Color(0xFFE8F5E9);
        icon = Icons.check_circle_rounded;
        break;
      case 'rejected':
        background = const Color(0xFFFFEBEE);
        icon = Icons.cancel_rounded;
        break;
      default:
        background = Colors.white.withOpacity(0.22);
        icon = Icons.access_time_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: status == 'done'
                ? const Color(0xFF388E3C)
                : status == 'rejected'
                    ? const Color(0xFFD32F2F)
                    : Colors.white,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: status == 'done'
                  ? const Color(0xFF388E3C)
                  : status == 'rejected'
                      ? const Color(0xFFD32F2F)
                      : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Informasi laporan.
  Widget _buildInformation(DamageReport r) {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.info_outline_rounded,
            title: 'Informasi Laporan',
          ),

          const SizedBox(height: 16),

          _infoRow(
            icon: Icons.meeting_room_outlined,
            label: 'Nomor Kamar',
            value: 'Kamar ${r.roomNumber}',
          ),

          const SizedBox(height: 13),

          _infoRow(
            icon: Icons.person_outline_rounded,
            label: 'Nama Penyewa',
            value: r.tenantName,
          ),

          const SizedBox(height: 13),

          _infoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Tanggal Laporan',
            value: dmy(r.createdAt),
          ),

          const SizedBox(height: 16),

          const Text(
            'Deskripsi Kerusakan',
            style: TextStyle(
              color: Color(0xFF444444),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pageBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              r.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF555555),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 17,
            color: primaryPurple,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF999999),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Foto laporan.
  Widget _buildPhoto() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.image_outlined,
            title: 'Foto Kerusakan',
          ),

          const SizedBox(height: 5),

          const Text(
            'Ketuk foto untuk melihat ukuran penuh.',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF999999),
            ),
          ),

          const SizedBox(height: 13),

          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProofPage(
                    api: widget.api,
                    path: _photoPath,
                  ),
                ),
              );
            },
            child: Container(
              height: 230,
              width: double.infinity,
              decoration: BoxDecoration(
                color: pageBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProofView(
                    api: widget.api,
                    path: _photoPath,
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.zoom_in_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tindak lanjut laporan.
  Widget _buildFollowUp() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Tindak Lanjut',
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _status,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Status Laporan',
              prefixIcon: Icon(
                Icons.flag_outlined,
                color: primaryPurple,
                size: 20,
              ),
            ),
            items: [
              for (final e in damageStatusLabels.entries)
                DropdownMenuItem(
                  value: e.key,
                  child: Text(
                    e.value,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  _status = v;
                  _formError = null;
                });
              }
            },
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: _status == 'rejected'
                  ? 'Catatan untuk penyewa (wajib)'
                  : 'Catatan untuk penyewa (opsional)',
              alignLabelWithHint: true,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 42),
                child: Icon(
                  Icons.edit_note_rounded,
                  color: primaryPurple,
                  size: 21,
                ),
              ),
            ),
          ),

          if (_formError != null) ...[
            const SizedBox(height: 4),
            Text(
              _formError!,
              style: const TextStyle(
                color: Color(0xFFD20D0D),
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: _saving ? null : _saveStatus,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.save_rounded,
                      size: 18,
                    ),
              label: Text(
                _saving ? 'Menyimpan...' : 'Simpan Status',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                disabledBackgroundColor: primaryPurple.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hubungan laporan dengan pengeluaran.
  Widget _buildExpenseSection(DamageReport r) {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.receipt_long_rounded,
            title: 'Pengeluaran',
          ),

          const SizedBox(height: 12),

          if (r.expenseId != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF388E3C),
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Laporan ini sudah dicatat sebagai pengeluaran. Lihat atau ubah di menu Pengeluaran.',
                      style: TextStyle(
                        color: Color(0xFF388E3C),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const Text(
              'Catat biaya perbaikan laporan ini ke dalam data pengeluaran kost.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF777777),
              ),
            ),

            const SizedBox(height: 13),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: r.status == 'rejected' ? null : _toExpense,
                icon: const Icon(
                  Icons.add_card_rounded,
                  size: 19,
                ),
                label: Text(
                  r.status == 'rejected'
                      ? 'Laporan Ditolak'
                      : 'Jadikan Pengeluaran',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryPurple,
                  disabledForegroundColor: const Color(0xFFAAAAAA),
                  side: BorderSide(
                    color: r.status == 'rejected'
                        ? const Color(0xFFDDDDDD)
                        : primaryPurple,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),

            if (r.status == 'rejected') ...[
              const SizedBox(height: 8),
              const Text(
                'Laporan yang ditolak tidak dapat dijadikan pengeluaran.',
                style: TextStyle(
                  color: Color(0xFFD32F2F),
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // Komponen kartu putih.
  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryPurple,
          size: 20,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}
