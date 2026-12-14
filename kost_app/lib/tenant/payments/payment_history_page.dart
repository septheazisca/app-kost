
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../owner/payments/payment.dart' show Payment;
import '../../shared/proof_page.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class _Attempt {
  final int id;
  final int amount;
  final String status;
  final String? rejectReason;
  final String createdAt;
  final String period;

  _Attempt({
    required this.id,
    required this.amount,
    required this.status,
    this.rejectReason,
    required this.createdAt,
    required this.period,
  });

  factory _Attempt.fromJson(Map<String, dynamic> j) => _Attempt(
        id: asInt(j['id']),
        amount: asInt(j['amount']),
        status: j['status'],
        rejectReason: j['reject_reason'],
        createdAt: j['created_at'],
        period: j['period'],
      );

  String get label => const {
        'pending': 'Menunggu Verifikasi',
        'approved': 'Diterima',
        'rejected': 'Ditolak',
      }[status] ??
      status;

  Color get color => switch (status) {
        'approved' => const Color(0xFFE4F5E9),
        'rejected' => const Color(0xFFFFE8E8),
        _ => const Color(0xFFFFF2D9),
      };

  Color get textColor => switch (status) {
        'approved' => const Color(0xFF238443),
        'rejected' => const Color(0xFFD20D0D),
        _ => const Color(0xFFB7791F),
      };

  IconData get icon => switch (status) {
        'approved' => Icons.check_circle_outline,
        'rejected' => Icons.cancel_outlined,
        _ => Icons.hourglass_empty_rounded,
      };
}

class PaymentHistoryPage extends StatefulWidget {
  final ApiClient api;

  const PaymentHistoryPage({
    super.key,
    required this.api,
  });

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  List<_Attempt> _items = [];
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
      final res = await widget.api.dio.get('/api/tenant/payments');

      final data = (res.data['data'] as List)
          .map((e) => _Attempt.fromJson(e as Map<String, dynamic>))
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

  List<_Attempt> get _filteredItems {
    switch (_filter) {
      case 'Menunggu':
        return _items.where((e) => e.status == 'pending').toList();
      case 'Diterima':
        return _items.where((e) => e.status == 'approved').toList();
      case 'Ditolak':
        return _items.where((e) => e.status == 'rejected').toList();
      default:
        return _items;
    }
  }

  int _count(String status) {
    return _items.where((e) => e.status == status).length;
  }

  int get _totalApproved {
    return _items
        .where((e) => e.status == 'approved')
        .fold(0, (sum, e) => sum + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Riwayat Pembayaran',
          style: TextStyle(
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF333333),
        ),
      ),
      body: RefreshIndicator(
        color: primaryPurple,
        onRefresh: _load,
        child: _loading && _items.isEmpty
            ? const Center(
                child: CircularProgressIndicator(
                  color: primaryPurple,
                ),
              )
            : _error != null && _items.isEmpty
                ? _errorView()
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      _summaryCard(),
                      const SizedBox(height: 22),
                      _sectionHeader(),
                      const SizedBox(height: 12),
                      _filterSection(),
                      const SizedBox(height: 16),
                      if (_error != null) _errorNotice(),
                      if (filtered.isEmpty)
                        _emptyView()
                      else
                        ...filtered.map(_paymentCard),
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
          const Text(
            'Ringkasan Pembayaran',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Pantau status bukti pembayaran yang telah dikirim.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pembayaran Diterima',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  rupiah(_totalApproved),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Total',
                  value: _items.length.toString(),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  icon: Icons.hourglass_empty_rounded,
                  label: 'Menunggu',
                  value: _count('pending').toString(),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  icon: Icons.check_circle_outline,
                  label: 'Diterima',
                  value: _count('approved').toString(),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  icon: Icons.cancel_outlined,
                  label: 'Ditolak',
                  value: _count('rejected').toString(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 19,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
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
    );
  }

  Widget _sectionHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Riwayat Transfer',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ),
        Text(
          '${_filteredItems.length} pembayaran',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _filterSection() {
    const filters = [
      'Semua',
      'Menunggu',
      'Diterima',
      'Ditolak',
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
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: lightPurple,
              labelStyle: TextStyle(
                color: selected ? primaryPurple : Colors.grey.shade700,
                fontSize: 12,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: selected
                    ? primaryPurple
                    : Colors.grey.shade200,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _paymentCard(_Attempt attempt) {
    final hasRejectReason = attempt.status == 'rejected' &&
        attempt.rejectReason != null &&
        attempt.rejectReason!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: lightPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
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
                        periodLabel(attempt.period),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Dikirim ${Payment.stamp(attempt.createdAt)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: _statusBadge(attempt),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: pageBackground,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Jumlah transfer',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  Text(
                    rupiah(attempt.amount),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
            if (hasRejectReason) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFFD20D0D),
                          size: 17,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Alasan Penolakan',
                          style: TextStyle(
                            color: Color(0xFFD20D0D),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      attempt.rejectReason!,
                      style: const TextStyle(
                        color: Color(0xFF555555),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: OutlinedButton.icon(
                onPressed: () => _viewProof(attempt),
                icon: const Icon(
                  Icons.image_outlined,
                  size: 18,
                ),
                label: const Text('Lihat Bukti Transfer'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryPurple,
                  side: const BorderSide(color: primaryPurple),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(_Attempt attempt) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: attempt.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            attempt.icon,
            size: 13,
            color: attempt.textColor,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              attempt.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: attempt.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _viewProof(_Attempt attempt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProofPage(
          api: widget.api,
          path: '/api/tenant/payments/${attempt.id}/proof',
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: lightPurple,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: primaryPurple,
              size: 34,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _filter == 'Semua'
                ? 'Belum Ada Riwayat'
                : 'Tidak Ada Pembayaran $_filter',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _filter == 'Semua'
                ? 'Riwayat pembayaran dan bukti transfer yang sudah dikirim akan muncul di sini.'
                : 'Belum ada pembayaran dengan status ini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.wifi_off_rounded,
          color: Colors.grey,
          size: 48,
        ),
        const SizedBox(height: 14),
        const Text(
          'Gagal Memuat Riwayat',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _error ?? 'Terjadi kesalahan.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryPurple,
            ),
          ),
        ),
      ],
    );
  }

  Widget _errorNotice() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Color(0xFFD20D0D),
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                color: Color(0xFFD20D0D),
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: _load,
            icon: const Icon(
              Icons.refresh,
              color: Color(0xFFD20D0D),
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
