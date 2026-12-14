
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/damage_report.dart';
import '../../shared/snack.dart';
import 'damage_detail_page.dart';
import 'damage_form_page.dart';
import '../../shared/tenant_bottom_nav.dart';
import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class DamageListPage extends StatefulWidget {
  final ApiClient api;

  const DamageListPage({
    super.key,
    required this.api,
  });

  @override
  State<DamageListPage> createState() => _DamageListPageState();
}

class _DamageListPageState extends State<DamageListPage> {
  List<DamageReport> _items = [];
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
      final res = await widget.api.dio.get(
        '/api/tenant/damage-reports',
      );

      final data = (res.data['data'] as List)
          .map(
            (e) => DamageReport.fromJson(
              e as Map<String, dynamic>,
            ),
          )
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

  Future<void> _add() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DamageFormPage(api: widget.api),
      ),
    );

    if (sent == true) {
      if (mounted) {
        showSnack(context, 'Laporan terkirim');
      }
      _load();
    }
  }

  Future<void> _openDetail(DamageReport report) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DamageDetailPage(
          api: widget.api,
          report: report,
        ),
      ),
    );

    if (mounted) {
      _load();
    }
  }

  List<DamageReport> get _filteredItems {
    if (_filter == 'Menunggu') {
      return _items.where((e) => e.status == 'pending').toList();
    }

    if (_filter == 'Diproses') {
      return _items.where((e) => e.status == 'in_progress').toList();
    }

    if (_filter == 'Selesai') {
      return _items.where((e) => e.status == 'resolved').toList();
    }

    return _items;
  }

  int _count(String status) {
    return _items.where((e) => e.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      bottomNavigationBar: TenantBottomNav(
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/tenant');
              break;
            case 1:
              context.go('/tenant/invoices');
              break;
            case 2:
              context.go('/tenant/payments');
              break;
            case 3:
              context.go('/tenant/damages');
              break;
            case 4:
              context.go('/tenant/profile');
              break;
          }
        },
      ),
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Laporan Kerusakan',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _add,
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text(
          'Buat Laporan',
          style: TextStyle(fontWeight: FontWeight.w600),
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                        ...filtered.map(_reportCard),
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
            'Ringkasan Laporan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Pantau perkembangan laporan kerusakan kamar Anda.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  icon: Icons.description_outlined,
                  label: 'Total Laporan',
                  value: _items.length.toString(),
                ),
              ),
              Container(
                width: 1,
                height: 42,
                color: Colors.white30,
              ),
              Expanded(
                child: _summaryItem(
                  icon: Icons.hourglass_empty_rounded,
                  label: 'Menunggu',
                  value: _count('pending').toString(),
                ),
              ),
              Container(
                width: 1,
                height: 42,
                color: Colors.white30,
              ),
              Expanded(
                child: _summaryItem(
                  icon: Icons.check_circle_outline,
                  label: 'Selesai',
                  value: _count('resolved').toString(),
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
          size: 20,
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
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
            'Riwayat Laporan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ),
        Text(
          '${_filteredItems.length} laporan',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _filterSection() {
    final filters = [
      'Semua',
      'Menunggu',
      'Diproses',
      'Selesai',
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

  Widget _reportCard(DamageReport report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _openDetail(report),
          child: Padding(
            padding: const EdgeInsets.all(15),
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
                        Icons.home_repair_service_outlined,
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
                            report.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Kamar ${report.roomNumber}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: DamageStatusChip(
                        status: report.status,
                        label: report.statusLabel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dmy(report.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Lihat detail',
                      style: TextStyle(
                        color: primaryPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: primaryPurple,
                      size: 12,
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
              Icons.home_repair_service_outlined,
              color: primaryPurple,
              size: 34,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _filter == 'Semua'
                ? 'Belum Ada Laporan'
                : 'Tidak Ada Laporan $_filter',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _filter == 'Semua'
                ? 'Jika terdapat kerusakan di kamar, tekan tombol Buat Laporan untuk menyampaikannya kepada pemilik.'
                : 'Belum ada laporan dengan status ini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Colors.grey,
            ),
          ),
          if (_filter == 'Semua') ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Buat Laporan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryPurple,
                side: const BorderSide(color: primaryPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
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
          'Gagal Memuat Laporan',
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
