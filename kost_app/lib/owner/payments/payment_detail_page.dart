
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/proof_page.dart';
import '../../shared/proof_view.dart';
import '../../shared/snack.dart';
import 'payment.dart';
import 'payment_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class PaymentDetailPage extends StatefulWidget {
  final ApiClient api;
  final PaymentRepository repo;
  final int paymentId;

  const PaymentDetailPage({
    super.key,
    required this.api,
    required this.repo,
    required this.paymentId,
  });

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  Payment? _payment;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  String get _proofPath =>
      '/api/owner/payments/${widget.paymentId}/proof';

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
      final p = await widget.repo.detail(widget.paymentId);

      if (mounted) {
        setState(() => _payment = p);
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

  Future<void> _approve() async {
    final p = _payment!;

    final ok = await confirmDialog(
      context,
      title: 'Terima pembayaran?',
      message:
          'Tagihan ${periodLabel(p.period)} atas nama ${p.tenantName} sebesar ${rupiah(p.amount)} akan ditandai lunas.',
      confirmLabel: 'Terima',
    );

    if (!ok) return;

    setState(() => _busy = true);

    try {
      await widget.repo.approve(p.id);

      if (mounted) {
        showSnack(context, 'Pembayaran diterima, tagihan lunas');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, errorMessage(e));
        _load();
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );

    if (reason == null) return;

    setState(() => _busy = true);

    try {
      await widget.repo.reject(widget.paymentId, reason);

      if (mounted) {
        showSnack(
          context,
          'Pembayaran ditolak, penyewa bisa upload ulang',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, errorMessage(e));
        _load();
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _payment;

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
            'Detail Pembayaran',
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
                : p == null
                    ? _buildError()
                    : _buildContent(p),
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
              _error ?? 'Data pembayaran tidak ditemukan',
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

  Widget _buildContent(Payment p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _buildHeader(p),

        const SizedBox(height: 16),

        _buildInformation(p),

        const SizedBox(height: 16),

        _buildProof(),

        if (p.status == 'pending') ...[
          const SizedBox(height: 16),
          _buildActions(),
        ],
      ],
    );
  }

  // Header pembayaran.
  Widget _buildHeader(Payment p) {
    final isApproved = p.status == 'approved';
    final isRejected = p.status == 'rejected';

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
                  Icons.payments_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const Spacer(),
              _buildStatusBadge(
                p.status,
                p.statusLabel,
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            'Total Pembayaran',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            rupiah(p.amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Periode ${periodLabel(p.period)}',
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
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';

    final foreground = isApproved
        ? const Color(0xFF388E3C)
        : isRejected
            ? const Color(0xFFD32F2F)
            : Colors.white;

    final background = isApproved
        ? const Color(0xFFE8F5E9)
        : isRejected
            ? const Color(0xFFFFEBEE)
            : Colors.white.withOpacity(0.22);

    final icon = isApproved
        ? Icons.check_circle_rounded
        : isRejected
            ? Icons.cancel_rounded
            : Icons.hourglass_top_rounded;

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
            color: foreground,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Informasi pembayaran.
  Widget _buildInformation(Payment p) {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.receipt_long_rounded,
            title: 'Informasi Pembayaran',
          ),

          const SizedBox(height: 17),

          _infoRow(
            icon: Icons.person_outline_rounded,
            label: 'Penyewa',
            value: p.tenantName,
          ),

          const SizedBox(height: 14),

          _infoRow(
            icon: Icons.meeting_room_outlined,
            label: 'Kamar',
            value: 'Kamar ${p.roomNumber}',
          ),

          const SizedBox(height: 14),

          _infoRow(
            icon: Icons.calendar_month_outlined,
            label: 'Periode',
            value: periodLabel(p.period),
          ),

          const SizedBox(height: 14),

          _infoRow(
            icon: Icons.payments_outlined,
            label: 'Nominal',
            value: rupiah(p.amount),
          ),

          const SizedBox(height: 14),

          _infoRow(
            icon: Icons.event_outlined,
            label: 'Jatuh Tempo',
            value: dmy(p.dueDate),
          ),

          const SizedBox(height: 14),

          _infoRow(
            icon: Icons.upload_file_outlined,
            label: 'Waktu Dikirim',
            value: Payment.stamp(p.createdAt),
          ),

          if (p.reviewedAt != null) ...[
            const SizedBox(height: 14),
            _infoRow(
              icon: Icons.fact_check_outlined,
              label: 'Waktu Diproses',
              value: Payment.stamp(p.reviewedAt),
            ),
          ],

          if (p.rejectReason != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFD32F2F),
                        size: 17,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Alasan Penolakan',
                        style: TextStyle(
                          color: Color(0xFFD32F2F),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    p.rejectReason!,
                    style: const TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 3),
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

  // Bukti transfer.
  Widget _buildProof() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.image_outlined,
            title: 'Bukti Transfer',
          ),

          const SizedBox(height: 5),

          const Text(
            'Ketuk gambar untuk melihat bukti transfer ukuran penuh.',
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
                    path: _proofPath,
                  ),
                ),
              );
            },
            child: Container(
              height: 280,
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
                    path: _proofPath,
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

  // Tombol verifikasi.
  Widget _buildActions() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.fact_check_outlined,
            title: 'Verifikasi Pembayaran',
          ),

          const SizedBox(height: 8),

          const Text(
            'Periksa bukti transfer sebelum menerima atau menolak pembayaran.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF777777),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: _busy ? null : _approve,
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 19,
              ),
              label: const Text(
                'Terima Pembayaran',
                style: TextStyle(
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

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: _busy ? null : _reject,
              icon: const Icon(
                Icons.cancel_outlined,
                size: 19,
              ),
              label: const Text(
                'Tolak Pembayaran',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD20D0D),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFD20D0D).withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                elevation: 0,
              ),
            ),
          ),

          if (_busy) ...[
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Sedang memproses pembayaran...',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF888888),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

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

// Dialog alasan penolakan.
class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _reason = TextEditingController();
  String? _error;

  void _submit() {
    final text = _reason.text.trim();

    if (text.isEmpty) {
      setState(() => _error = 'Alasan penolakan wajib diisi');
      return;
    }

    Navigator.pop(context, text);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: primaryPurple,
        ),
      ),
      child: AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Tolak Pembayaran',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF333333),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Alasan penolakan akan dilihat penyewa saat melakukan upload ulang.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF777777),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: _reason,
              autofocus: true,
              maxLength: 255,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alasan Penolakan',
                errorText: _error,
                filled: true,
                fillColor: pageBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(
                    color: primaryPurple,
                    width: 1.3,
                  ),
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF777777),
            ),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD20D0D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }
}
