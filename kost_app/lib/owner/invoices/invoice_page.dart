import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/invoice.dart';
import '../../shared/snack.dart';
import 'invoice_detail_page.dart';
import 'invoice_repository.dart';
import '../../shared/owner_management_sheet.dart';
import '../../shared/owner_bottom_nav.dart';

import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class InvoicePage extends StatefulWidget {
  final ApiClient api;

  const InvoicePage({super.key, required this.api});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  void _onNavigationTap(int index) {
    if (index == 3) {
      OwnerManagementSheet.show(context);
      return;
    }

    switch (index) {
      case 0:
        context.go('/owner');
        break;
      case 1:
        context.go('/owner/invoices');
        break;
      case 2:
        context.go('/owner/payments');
        break;
      case 4:
        context.go('/owner/settings');
        break;
    }
  }

  late final _repo = InvoiceRepository(widget.api);

  String? _period = recentPeriods()[1];
  String? _status;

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
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final data = await _repo.list(period: _period, status: _status);

      if (mounted) {
        setState(() => _items = data);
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

  Future<void> _generate() async {
    final period = await showDialog<String>(
      context: context,
      builder: (_) => const _GeneratePeriodDialog(),
    );

    if (period == null) return;

    try {
      final r = await _repo.generate(period);

      if (mounted) {
        showSnack(
          context,
          '${r['created']} tagihan dibuat, ${r['skipped']} sudah ada (${periodLabel(period)})',
        );
      }

      setState(() => _period = period);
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
      bottomNavigationBar: OwnerBottomNav(
        currentIndex: 1, // Sesuaikan dengan halaman
        onTap: _onNavigationTap,
      ),

      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Tagihan',
          style: TextStyle(
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generate,
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.playlist_add_rounded),
        label: const Text(
          'Buat Tagihan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(child: _buildInvoiceList()),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Tagihan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: pageBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: primaryPurple,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Text(
                  'Periode',
                  style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
                ),
                const Spacer(),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _period,
                    borderRadius: BorderRadius.circular(12),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: primaryPurple,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF333333),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Semua periode'),
                      ),
                      for (final p in recentPeriods())
                        DropdownMenuItem(value: p, child: Text(periodLabel(p))),
                    ],
                    onChanged: (v) {
                      setState(() => _period = v);
                      _load();
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Status pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final e in _statusFilters.entries) ...[
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _status == e.key,
                    onSelected: (_) {
                      setState(() => _status = e.key);
                      _load();
                    },
                    selectedColor: lightPurple,
                    backgroundColor: pageBackground,
                    side: BorderSide(
                      color: _status == e.key
                          ? primaryPurple
                          : Colors.transparent,
                    ),
                    labelStyle: TextStyle(
                      color: _status == e.key
                          ? primaryPurple
                          : const Color(0xFF666666),
                      fontSize: 12,
                      fontWeight: _status == e.key
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceList() {
    if (_loading && _items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryPurple),
      );
    }

    if (_error != null && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF666666), fontSize: 13),
              ),
              const SizedBox(height: 12),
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

    if (_items.isEmpty) {
      return RefreshIndicator(
        color: primaryPurple,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 100),
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Color(0xFFBDBDBD),
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada tagihan.\nTekan "Buat Tagihan".',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888888),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: primaryPurple,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 90),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final inv = _items[index];

          return _buildInvoiceCard(inv);
        },
      ),
    );
  }

  Widget _buildInvoiceCard(Invoice inv) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDetail(inv),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: lightPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: primaryPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kamar ${inv.roomNumber}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        inv.tenantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF777777),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${periodLabel(inv.period)} · Jatuh tempo ${dmy(inv.dueDate)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      rupiah(inv.amount),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InvoiceStatusChip(invoice: inv),
                  ],
                ),
              ],
            ),
          ),
        ),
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
  String _selected = recentPeriods()[1];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme
            .copyWith(primary: primaryPurple, surface: Colors.white),
      ),
      child: AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Buat tagihan',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Satu tagihan dibuat untuk setiap penyewa aktif. '
              'Tagihan yang sudah ada tidak dibuat ulang.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selected,
              decoration: InputDecoration(
                labelText: 'Periode',
                filled: true,
                fillColor: pageBackground,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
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
              ),
              items: [
                for (final p in recentPeriods())
                  DropdownMenuItem(value: p, child: Text(periodLabel(p))),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _selected = v);
                }
              },
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF777777),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _selected),
            style: FilledButton.styleFrom(
              backgroundColor: primaryPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Buat tagihan'),
          ),
        ],
      ),
    );
  }
}
