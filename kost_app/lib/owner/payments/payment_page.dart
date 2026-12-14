import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import 'payment.dart';
import 'payment_detail_page.dart';
import 'payment_repository.dart';
import '../../shared/owner_management_sheet.dart';
import '../../shared/owner_bottom_nav.dart';

import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class PaymentPage extends StatefulWidget {
  final ApiClient api;

  const PaymentPage({super.key, required this.api});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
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

  late final _repo = PaymentRepository(widget.api);
  final TextEditingController _searchController = TextEditingController();

  String? _status = 'pending';
  String _search = '';

  List<Payment> _items = [];
  bool _loading = true;
  String? _error;

  static const _filters = {
    'pending': 'Menunggu',
    'approved': 'Diterima',
    'rejected': 'Ditolak',
    null: 'Semua',
  };

  List<Payment> get _filteredItems {
    if (_search.trim().isEmpty) return _items;

    final query = _search.toLowerCase().trim();

    return _items.where((p) {
      return p.roomNumber.toString().toLowerCase().contains(query) ||
          p.tenantName.toLowerCase().contains(query) ||
          periodLabel(p.period).toLowerCase().contains(query) ||
          p.statusLabel.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _repo.list(status: _status);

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

  Future<void> _open(Payment p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PaymentDetailPage(api: widget.api, repo: _repo, paymentId: p.id),
      ),
    );

    _load();
  }

  Color _chipBackground(String status) => switch (status) {
    'approved' => const Color(0xFFE8F5E9),
    'rejected' => const Color(0xFFFFEBEE),
    _ => lightPurple,
  };

  Color _chipForeground(String status) => switch (status) {
    'approved' => const Color(0xFF388E3C),
    'rejected' => const Color(0xFFD32F2F),
    _ => primaryPurple,
  };

  IconData _statusIcon(String status) => switch (status) {
    'approved' => Icons.check_circle_rounded,
    'rejected' => Icons.cancel_rounded,
    _ => Icons.hourglass_top_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: OwnerBottomNav(
        currentIndex: 2, // Sesuaikan dengan halaman
        onTap: _onNavigationTap,
      ),

      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Verifikasi Pembayaran',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(child: _buildPaymentList()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: pageBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _search = value);
              },
              style: const TextStyle(fontSize: 13, color: Color(0xFF333333)),
              decoration: InputDecoration(
                hintText: 'Cari kamar, penyewa, atau periode...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: primaryPurple,
                  size: 21,
                ),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: Color(0xFF888888),
                        ),
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Status Pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),

          const SizedBox(height: 9),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final e in _filters.entries) ...[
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

  Widget _buildPaymentList() {
    final items = _filteredItems;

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
                color: primaryPurple,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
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

    if (items.isEmpty) {
      return RefreshIndicator(
        color: primaryPurple,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 90),
            Icon(
              _search.isNotEmpty
                  ? Icons.search_off_rounded
                  : _status == 'pending'
                  ? Icons.mark_email_read_outlined
                  : Icons.receipt_long_outlined,
              size: 48,
              color: const Color(0xFFBDBDBD),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _search.isNotEmpty
                    ? 'Pembayaran tidak ditemukan'
                    : _status == 'pending'
                    ? 'Tidak ada pembayaran yang menunggu verifikasi'
                    : 'Belum ada data',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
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
        padding: const EdgeInsets.only(top: 10, bottom: 24),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _buildPaymentCard(items[index]);
        },
      ),
    );
  }

  Widget _buildPaymentCard(Payment p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(p),
          splashColor: primaryPurple.withOpacity(0.10),
          highlightColor: primaryPurple.withOpacity(0.05),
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
                    Icons.payments_rounded,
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
                        'Kamar ${p.roomNumber}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.tenantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF777777),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${periodLabel(p.period)} · Dikirim ${Payment.stamp(p.createdAt)}',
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
                      rupiah(p.amount),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _chipBackground(p.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _statusIcon(p.status),
                            size: 12,
                            color: _chipForeground(p.status),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            p.statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _chipForeground(p.status),
                            ),
                          ),
                        ],
                      ),
                    ),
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
