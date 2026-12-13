import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/invoice.dart';
import '../../shared/snack.dart';
import 'invoice_detail_page.dart';
import 'invoice_repository.dart';

class InvoicePage extends StatefulWidget {
  final ApiClient api;
  const InvoicePage({super.key, required this.api});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  late final _repo = InvoiceRepository(widget.api);

  String? _period = recentPeriods()[1]; // bulan ini
  String? _status; // null = semua
  List<Invoice> _items = [];
  bool _loading = true;
  String? _error;

  static const _statusFilters = {
    null: 'Semua',
    'unpaid': 'Belum bayar',
    'pending': 'Menunggu',
    'paid': 'Lunas',
    'late': 'Telat',
  };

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
      final data = await _repo.list(period: _period, status: _status);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generate() async {
    final period = await showDialog<String>(
      context: context,
      builder: (_) => const _GeneratePeriodDialog(),
    );
    if (period == null) return;

    try {
      final r = await _repo.generate(period);
      if (mounted) {
        showSnack(context,
            '${r['created']} tagihan dibuat, ${r['skipped']} sudah ada (${periodLabel(period)})');
      }
      _period = period;
      _load();
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  Future<void> _openDetail(Invoice inv) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceDetailPage(repo: _repo, invoiceId: inv.id),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generate,
        icon: const Icon(Icons.playlist_add),
        label: const Text('Buat Tagihan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Text('Periode: '),
                const SizedBox(width: 8),
                DropdownButton<String?>(
                  value: _period,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Semua periode')),
                    for (final p in recentPeriods())
                      DropdownMenuItem(value: p, child: Text(periodLabel(p))),
                  ],
                  onChanged: (v) {
                    _period = v;
                    _load();
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                for (final e in _statusFilters.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _status == e.key,
                    onSelected: (_) {
                      _status = e.key;
                      _load();
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: AsyncList<Invoice>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: 'Belum ada tagihan. Tekan "Buat Tagihan".',
              itemBuilder: (ctx, inv) => ListTile(
                title: Text('Kamar ${inv.roomNumber} · ${inv.tenantName}'),
                subtitle: Text('${periodLabel(inv.period)} · jatuh tempo ${dmy(inv.dueDate)}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rupiah(inv.amount)),
                    const SizedBox(height: 4),
                    InvoiceStatusChip(invoice: inv),
                  ],
                ),
                onTap: () => _openDetail(inv),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneratePeriodDialog extends StatefulWidget {
  const _GeneratePeriodDialog();

  @override
  State<_GeneratePeriodDialog> createState() => _GeneratePeriodDialogState();
}

class _GeneratePeriodDialogState extends State<_GeneratePeriodDialog> {
  String _selected = recentPeriods()[1]; // bulan ini

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Buat tagihan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
              'Satu tagihan dibuat untuk setiap penyewa aktif. Tagihan yang sudah ada tidak dibuat ulang.'),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selected,
            decoration: const InputDecoration(
                labelText: 'Periode', border: OutlineInputBorder()),
            items: [
              for (final p in recentPeriods())
                DropdownMenuItem(value: p, child: Text(periodLabel(p))),
            ],
            onChanged: (v) => setState(() => _selected = v!),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(context, _selected),
            child: const Text('Buat tagihan')),
      ],
    );
  }
}