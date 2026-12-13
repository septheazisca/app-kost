import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../shared/invoice.dart';
import '../../shared/invoice_info.dart';
import '../../shared/snack.dart';

class TenantInvoiceDetailPage extends StatefulWidget {
  final ApiClient api;
  final int invoiceId;
  const TenantInvoiceDetailPage({super.key, required this.api, required this.invoiceId});

  @override
  State<TenantInvoiceDetailPage> createState() => _TenantInvoiceDetailPageState();
}

class _TenantInvoiceDetailPageState extends State<TenantInvoiceDetailPage> {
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
        widget.api.dio.get('/api/tenant/invoices/${widget.invoiceId}'),
        widget.api.dio.get('/api/tenant/settings/bank'),
      ]);
      if (mounted) {
        setState(() {
          _invoice = Invoice.fromJson(results[0].data['data'] as Map<String, dynamic>);
          _bank = results[1].data['data'] as Map<String, dynamic>;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _bankCard() {
    final b = _bank!;
    final account = b['bank_account'] as String?;
    if (b['bank_name'] == null || account == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Rekening tujuan belum diatur pemilik kost.'),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Transfer ke', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 4),
            Text(b['bank_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                  child: SelectableText(account, style: const TextStyle(fontSize: 20)),
                ),
                IconButton(
                  tooltip: 'Salin nomor rekening',
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: account));
                    if (mounted) showSnack(context, 'Nomor rekening disalin');
                  },
                ),
              ],
            ),
            if (b['bank_holder'] != null) Text('a.n. ${b['bank_holder']}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tagihan')),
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
                    InvoiceInfo(invoice: _invoice!),
                    if (_invoice!.status != 'paid') ...[
                      const SizedBox(height: 16),
                      _bankCard(),
                    ],
                  ],
                ),
    );
  }
}