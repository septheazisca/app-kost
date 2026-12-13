
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/invoice.dart';
import '../../shared/invoice_info.dart';
import '../../shared/proof_page.dart';
import '../../shared/snack.dart';
import 'upload_proof_page.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantInvoiceDetailPage extends StatefulWidget {
  final ApiClient api;
  final int invoiceId;

  const TenantInvoiceDetailPage({
    super.key,
    required this.api,
    required this.invoiceId,
  });

  @override
  State<TenantInvoiceDetailPage> createState() =>
      _TenantInvoiceDetailPageState();
}

class _TenantInvoiceDetailPageState
    extends State<TenantInvoiceDetailPage> {
  Invoice? _invoice;
  Map<String, dynamic>? _bank;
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
      final results = await Future.wait([
        widget.api.dio.get(
          '/api/tenant/invoices/${widget.invoiceId}',
        ),
        widget.api.dio.get('/api/tenant/settings/bank'),
      ]);

      if (mounted) {
        setState(() {
          _invoice = Invoice.fromJson(
            results[0].data['data'] as Map<String, dynamic>,
          );
          _bank = results[1].data['data'] as Map<String, dynamic>;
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

  Future<void> _upload() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UploadProofPage(
          api: widget.api,
          invoice: _invoice!,
        ),
      ),
    );

    if (sent == true) {
      if (mounted) {
        showSnack(
          context,
          'Bukti transfer terkirim, menunggu verifikasi pemilik',
        );
      }
      _load();
    }
  }

  void _viewProof(PaymentAttempt p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProofPage(
          api: widget.api,
          path: '/api/tenant/payments/${p.id}/proof',
        ),
      ),
    );
  }

  Widget _bankCard() {
    final b = _bank!;
    final account = b['bank_account'] as String?;

    if (b['bank_name'] == null || account == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Colors.orange,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Rekening tujuan belum diatur pemilik kost.',
                style: TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_outlined,
                color: primaryPurple,
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'Rekening Tujuan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            'Transfer ke',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            b['bank_name'].toString(),
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    account,
                    style: const TextStyle(
                      color: primaryPurple,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Salin nomor rekening',
                  icon: const Icon(
                    Icons.copy,
                    color: primaryPurple,
                    size: 20,
                  ),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: account),
                    );

                    if (mounted) {
                      showSnack(
                        context,
                        'Nomor rekening disalin',
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          if (b['bank_holder'] != null) ...[
            const SizedBox(height: 10),
            Text(
              'a.n. ${b['bank_holder']}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _notice(
    String text,
    Color background,
    Color foreground,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: foreground,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(Invoice inv) {
    final status = inv.status;

    Color statusColor;
    String statusText;

    switch (status) {
      case 'paid':
        statusColor = const Color(0xFF2E7D32);
        statusText = 'Lunas';
        break;
      case 'pending':
        statusColor = const Color(0xFF1565C0);
        statusText = 'Menunggu Verifikasi';
        break;
      default:
        statusColor = Colors.white;
        statusText = 'Belum Dibayar';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFC16BEA),
            Color(0xFFA855E8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(height: 14),
          const Text(
            'Detail Tagihan',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: status == 'paid'
                  ? const Color(0xFFE8F5E9)
                  : status == 'pending'
                      ? const Color(0xFFE3F2FD)
                      : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = _invoice;

    final lastRejected = inv != null &&
        inv.status == 'unpaid' &&
        inv.payments.isNotEmpty &&
        inv.payments.first.status == 'rejected';

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Tagihan',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFF333333),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryPurple,
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _load,
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryPurple,
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: primaryPurple,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _header(inv!),

                      const SizedBox(height: 16),

                      if (lastRejected) ...[
                        _notice(
                          'Pembayaran terakhir ditolak: ${inv.payments.first.rejectReason ?? '-'}. Silakan upload ulang bukti transfer.',
                          const Color(0xFFFFEBEE),
                          const Color(0xFFC62828),
                          Icons.error_outline,
                        ),
                        const SizedBox(height: 12),
                      ],

                      if (inv.status == 'pending') ...[
                        _notice(
                          'Bukti transfer sudah dikirim dan sedang menunggu verifikasi pemilik.',
                          const Color(0xFFE3F2FD),
                          const Color(0xFF1565C0),
                          Icons.info_outline,
                        ),
                        const SizedBox(height: 12),
                      ],

                      InvoiceInfo(
                        invoice: inv,
                        onViewProof: _viewProof,
                      ),

                      if (inv.status == 'unpaid') ...[
                        const SizedBox(height: 18),

                        const Text(
                          'Pembayaran',
                          style: TextStyle(
                            color: Color(0xFF333333),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        _bankCard(),

                        const SizedBox(height: 18),

                        SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _upload,
                            icon: const Icon(Icons.upload_file),
                            label: Text(
                              lastRejected
                                  ? 'Upload Ulang Bukti'
                                  : 'Upload Bukti Transfer',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: primaryPurple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
    );
  }
}
