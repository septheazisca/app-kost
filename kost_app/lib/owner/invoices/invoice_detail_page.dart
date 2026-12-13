
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/invoice.dart';
import '../../shared/invoice_info.dart';
import '../../shared/proof_page.dart';
import 'invoice_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);
const Color darkText = Color(0xFF333333);
const Color secondaryText = Color(0xFF777777);

class InvoiceDetailPage extends StatefulWidget {
  final InvoiceRepository repo;
  final int invoiceId;

  const InvoiceDetailPage({
    super.key,
    required this.repo,
    required this.invoiceId,
  });

  @override
  State<InvoiceDetailPage> createState() => _InvoiceDetailPageState();
}

class _InvoiceDetailPageState extends State<InvoiceDetailPage> {
  Invoice? _invoice;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final inv = await widget.repo.detail(widget.invoiceId);

      if (mounted) {
        setState(() => _invoice = inv);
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

  void _viewProof(PaymentAttempt p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProofPage(
          api: widget.repo.api,
          path: '/api/owner/payments/${p.id}/proof',
        ),
      ),
    );
  }

  ThemeData _purpleTheme(BuildContext context) {
    final base = Theme.of(context);

    return base.copyWith(
      primaryColor: primaryPurple,
      colorScheme: base.colorScheme.copyWith(
        primary: primaryPurple,
        secondary: primaryPurple,
        tertiary: primaryPurple,
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
      ),
      splashColor: primaryPurple.withOpacity(0.10),
      highlightColor: primaryPurple.withOpacity(0.06),
      focusColor: primaryPurple.withOpacity(0.10),
      hoverColor: primaryPurple.withOpacity(0.06),
      dividerColor: Colors.transparent,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryPurple,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: primaryPurple,
        selectionColor: lightPurple,
        selectionHandleColor: primaryPurple,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: darkText),
        titleTextStyle: TextStyle(
          color: darkText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryPurple,
          side: const BorderSide(color: primaryPurple),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _purpleTheme(context),
      child: Scaffold(
        backgroundColor: pageBackground,
        appBar: AppBar(
          title: const Text('Detail Tagihan'),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _invoice == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      );
    }

    if (_error != null && _invoice == null) {
      return _buildError();
    }

    if (_invoice == null) {
      return const SizedBox.shrink();
    }

    return RefreshIndicator(
      color: primaryPurple,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSectionTitle(),
          const SizedBox(height: 10),
          _buildInformationCard(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 155,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFC16BEA),
            Color(0xFFA855E8),
            Color(0xFF9145D4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -45,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            right: 35,
            bottom: -65,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Informasi Tagihan',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Kelola informasi dan pembayaran tagihan penyewa.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Row(
      children: [
        Icon(
          Icons.description_outlined,
          color: primaryPurple,
          size: 20,
        ),
        SizedBox(width: 8),
        Text(
          'Rincian Tagihan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InvoiceInfo(
        invoice: _invoice!,
        showTenant: true,
        onViewProof: _viewProof,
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: primaryPurple,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Tagihan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba lagi'),
              style: FilledButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
