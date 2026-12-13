
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/invoice.dart';
import 'tenant_invoice_detail_page.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantInvoicePage extends StatefulWidget {
  final ApiClient api;

  const TenantInvoicePage({
    super.key,
    required this.api,
  });

  @override
  State<TenantInvoicePage> createState() => _TenantInvoicePageState();
}

class _TenantInvoicePageState extends State<TenantInvoicePage> {
  List<Invoice> _items = [];
  bool _loading = true;
  String? _error;
  String _filter = 'Semua';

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

  Future<void> _open(Invoice inv) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TenantInvoiceDetailPage(
          api: widget.api,
          invoiceId: inv.id,
        ),
      ),
    );

    if (mounted) _load();
  }

  List<Invoice> get _filteredItems {
    if (_filter == 'Belum Lunas') {
      return _items.where((e) => e.status == 'unpaid').toList();
    }

    if (_filter == 'Menunggu') {
      return _items.where((e) => e.status == 'pending').toList();
    }

    if (_filter == 'Lunas') {
      return _items.where((e) => e.status == 'paid').toList();
    }

    return _items;
  }

  int get _totalUnpaid => _items
      .where((e) => e.status == 'unpaid')
      .fold(0, (sum, e) => sum + e.amount);

  int get _totalPaid => _items
      .where((e) => e.status == 'paid')
      .fold(0, (sum, e) => sum + e.amount);

  int get _unpaidCount =>
      _items.where((e) => e.status == 'unpaid').length;

  int get _pendingCount =>
      _items.where((e) => e.status == 'pending').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Tagihan Saya',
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
      body: _loading && _items.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryPurple,
              ),
            )
          : _error != null && _items.isEmpty
              ? _errorView()
              : RefreshIndicator(
                  color: primaryPurple,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _summaryCard(),

                      const SizedBox(height: 22),

                      const Text(
                        'Daftar Tagihan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),

                      const SizedBox(height: 12),

                      _filterSection(),

                      const SizedBox(height: 14),

                      if (_error != null)
                        _errorNotice(),

                      if (_filteredItems.isEmpty)
                        _emptyView()
                      else
                        ..._filteredItems.map(_invoiceCard),
                    ],
                  ),
                ),
    );
  }

  Widget _summaryCard() {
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
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
                size: 25,
              ),
              SizedBox(width: 9),
              Text(
                'Ringkasan Tagihan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Total Belum Lunas',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            rupiah(_totalUnpaid),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _summaryItem(
                    'Belum lunas',
                    '$_unpaidCount',
                    Icons.pending_actions,
                  ),
                ),
                Container(
                  width: 1,
                  height: 35,
                  color: Colors.white30,
                ),
                Expanded(
                  child: _summaryItem(
                    'Menunggu',
                    '$_pendingCount',
                    Icons.hourglass_top,
                  ),
                ),
                Container(
                  width: 1,
                  height: 35,
                  color: Colors.white30,
                ),
                Expanded(
                  child: _summaryItem(
                    'Total lunas',
                    rupiah(_totalPaid),
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 19,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterSection() {
    final filters = [
      'Semua',
      'Belum Lunas',
      'Menunggu',
      'Lunas',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _filter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) {
                setState(() => _filter = filter);
              },
              selectedColor: primaryPurple,
              backgroundColor: Colors.white,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: selected ? Colors.white : Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _invoiceCard(Invoice inv) {
    Color statusColor;
    Color statusBackground;
    String statusText;

    switch (inv.status) {
      case 'paid':
        statusColor = const Color(0xFF2E7D32);
        statusBackground = const Color(0xFFE8F5E9);
        statusText = 'Lunas';
        break;
      case 'pending':
        statusColor = const Color(0xFF1565C0);
        statusBackground = const Color(0xFFE3F2FD);
        statusText = 'Menunggu';
        break;
      default:
        statusColor = const Color(0xFFC62828);
        statusBackground = const Color(0xFFFFEBEE);
        statusText = 'Belum Lunas';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _open(inv),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: lightPurple,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: primaryPurple,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          periodLabel(inv.period),
                          style: const TextStyle(
                            color: Color(0xFF333333),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Jatuh tempo ${dmy(inv.dueDate)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Container(
                height: 1,
                color: const Color(0xFFF1EDF4),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total tagihan',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    rupiah(inv.amount),
                    style: const TextStyle(
                      color: primaryPurple,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat detail',
                    style: TextStyle(
                      color: primaryPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: primaryPurple,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: lightPurple,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: primaryPurple,
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada tagihan',
            style: TextStyle(
              color: Color(0xFF333333),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Tagihan kost Anda akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Center(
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
    );
  }

  Widget _errorNotice() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _error!,
        style: const TextStyle(
          color: Color(0xFFC62828),
          fontSize: 12,
        ),
      ),
    );
  }
}
