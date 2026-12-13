import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../shared/invoice.dart';
import '../../shared/invoice_info.dart';
import 'invoice_repository.dart';
import '../../shared/proof_page.dart';

class InvoiceDetailPage extends StatefulWidget {
  final InvoiceRepository repo;
  final int invoiceId;
  const InvoiceDetailPage({super.key, required this.repo, required this.invoiceId});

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final inv = await widget.repo.detail(widget.invoiceId);
      if (mounted) setState(() => _invoice = inv);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _viewProof(PaymentAttempt p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProofPage(api: widget.repo.api, path: '/api/owner/payments/${p.id}/proof'),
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
                  children: [InvoiceInfo(invoice: _invoice!, showTenant: true, onViewProof: _viewProof)],
                ),
    );
  }
}