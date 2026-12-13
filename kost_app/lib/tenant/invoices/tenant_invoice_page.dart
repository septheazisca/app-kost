import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/invoice.dart';
import 'tenant_invoice_detail_page.dart';


class TenantInvoicePage extends StatefulWidget {
  final ApiClient api;
  const TenantInvoicePage({super.key, required this.api});

  @override
  State<TenantInvoicePage> createState() => _TenantInvoicePageState();
}

class _TenantInvoicePageState extends State<TenantInvoicePage> {
  List<Invoice> _items = [];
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
      final res = await widget.api.dio.get('/api/tenant/invoices');
      final data = (res.data['data'] as List)
          .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Invoice inv) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TenantInvoiceDetailPage(api: widget.api, invoiceId: inv.id),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan Saya')),
      body: AsyncList<Invoice>(
        loading: _loading,
        error: _error,
        items: _items,
        onRefresh: _load,
        emptyText: 'Belum ada tagihan',
        itemBuilder: (ctx, inv) => ListTile(
          title: Text(periodLabel(inv.period)),
          subtitle: Text('Jatuh tempo ${dmy(inv.dueDate)}'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(rupiah(inv.amount)),
              const SizedBox(height: 4),
              InvoiceStatusChip(invoice: inv),
            ],
          ),
          onTap: () => _open(inv),
        ),
      ),
    );
  }
}