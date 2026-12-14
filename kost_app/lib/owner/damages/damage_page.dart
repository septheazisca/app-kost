import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/damage_report.dart';
import 'damage_detail_page.dart';
import 'damage_repository.dart';
import '../../shared/owner_management_sheet.dart';
import '../../shared/owner_bottom_nav.dart';

import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class OwnerDamagePage extends StatefulWidget {
  final ApiClient api;

  const OwnerDamagePage({super.key, required this.api});

  @override
  State<OwnerDamagePage> createState() => _OwnerDamagePageState();
}

class _OwnerDamagePageState extends State<OwnerDamagePage> {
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

  late final _repo = OwnerDamageRepository(widget.api);
  final TextEditingController _searchController = TextEditingController();

  String? _status = 'open';
  String? _selectedMonth;
  String? _selectedYear;
  String _search = '';

  List<DamageReport> _items = [];
  bool _loading = true;
  String? _error;

  static const _filters = <String?, String>{
    'open': 'Aktif',
    'submitted': 'Terkirim',
    'in_review': 'Ditinjau',
    'in_progress': 'Dikerjakan',
    'done': 'Selesai',
    'rejected': 'Ditolak',
    null: 'Semua',
  };

  static const _months = {
    '01': 'Januari',
    '02': 'Februari',
    '03': 'Maret',
    '04': 'April',
    '05': 'Mei',
    '06': 'Juni',
    '07': 'Juli',
    '08': 'Agustus',
    '09': 'September',
    '10': 'Oktober',
    '11': 'November',
    '12': 'Desember',
  };

  DateTime? _dateOf(DamageReport report) {
    return DateTime.tryParse(report.createdAt.toString());
  }

  List<DamageReport> get _periodItems {
    return _items.where((r) {
      final date = _dateOf(r);

      if (date == null) return false;

      if (_selectedYear != null && date.year.toString() != _selectedYear) {
        return false;
      }

      if (_selectedMonth != null &&
          date.month.toString().padLeft(2, '0') != _selectedMonth) {
        return false;
      }

      return true;
    }).toList();
  }

  List<String> get _availableYears {
    final years = _items
        .map(_dateOf)
        .whereType<DateTime>()
        .map((date) => date.year.toString())
        .toSet()
        .toList();

    years.sort((a, b) => b.compareTo(a));
    return years;
  }

  List<DamageReport> get _filteredItems {
    return _periodItems.where((r) {
      if (_status != null) {
        if (_status == 'open') {
          if (r.status == 'done' || r.status == 'rejected') {
            return false;
          }
        } else if (r.status != _status) {
          return false;
        }
      }

      if (_search.trim().isEmpty) return true;

      final query = _search.toLowerCase().trim();

      return r.title.toLowerCase().contains(query) ||
          r.roomNumber.toString().toLowerCase().contains(query) ||
          r.tenantName.toLowerCase().contains(query) ||
          r.statusLabel.toLowerCase().contains(query);
    }).toList();
  }

  int get _totalReports => _periodItems.length;

  int get _activeReports {
    return _periodItems.where((r) {
      return r.status != 'done' && r.status != 'rejected';
    }).length;
  }

  int get _completedReports {
    return _periodItems.where((r) => r.status == 'done').length;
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
      // Ambil semua status untuk kebutuhan ringkasan.
      final data = await _repo.list(status: null);

      if (mounted) {
        setState(() {
          _items = data;

          if (_selectedYear != null &&
              !_availableYears.contains(_selectedYear)) {
            _selectedYear = null;
          }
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

  Future<void> _open(DamageReport r) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            OwnerDamageDetailPage(api: widget.api, repo: _repo, reportId: r.id),
      ),
    );

    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: OwnerBottomNav(
        currentIndex: 3, // Sesuaikan dengan halaman
        onTap: _onNavigationTap,
      ),
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Laporan Kerusakan',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSummary(),
          _buildSearchAndFilter(),
          Expanded(child: _buildDamageList()),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC16BEA), Color(0xFFA855E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Laporan Kerusakan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _selectedMonth == null && _selectedYear == null
                ? 'Akumulasi seluruh periode'
                : '${_selectedMonth != null ? _months[_selectedMonth] : 'Semua bulan'} ${_selectedYear ?? ''}'
                      .trim(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  icon: Icons.assignment_rounded,
                  label: 'Total Laporan',
                  value: '$_totalReports',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryItem(
                  icon: Icons.pending_actions_rounded,
                  label: 'Aktif',
                  value: '$_activeReports',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryItem(
                  icon: Icons.check_circle_rounded,
                  label: 'Selesai',
                  value: '$_completedReports',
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
    return Container(
      constraints: const BoxConstraints(minHeight: 91),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 10,
            ),
          ),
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
          // Pencarian.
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
                hintText: 'Cari judul, kamar, atau penyewa...',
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
            'Periode Laporan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Expanded(
                child: _buildPeriodDropdown(
                  hint: 'Semua Bulan',
                  value: _selectedMonth,
                  items: _months.entries
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedMonth = value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPeriodDropdown(
                  hint: 'Semua Tahun',
                  value: _selectedYear,
                  items: _availableYears
                      .map(
                        (year) =>
                            DropdownMenuItem(value: year, child: Text(year)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedYear = value);
                  },
                ),
              ),
              if (_selectedMonth != null || _selectedYear != null)
                IconButton(
                  tooltip: 'Reset periode',
                  onPressed: () {
                    setState(() {
                      _selectedMonth = null;
                      _selectedYear = null;
                    });
                  },
                  icon: const Icon(
                    Icons.restart_alt_rounded,
                    color: primaryPurple,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            'Status Laporan',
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

  Widget _buildPeriodDropdown({
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: pageBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 12, color: Color(0xFF777777)),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: primaryPurple,
          ),
          style: const TextStyle(fontSize: 12, color: Color(0xFF333333)),
          items: [
            DropdownMenuItem<String>(value: null, child: Text(hint)),
            ...items,
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDamageList() {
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
                  : Icons.assignment_outlined,
              size: 48,
              color: const Color(0xFFBDBDBD),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _search.isNotEmpty
                    ? 'Laporan tidak ditemukan'
                    : 'Tidak ada laporan pada periode ini',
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
          return _buildDamageCard(items[index]);
        },
      ),
    );
  }

  Widget _buildDamageCard(DamageReport r) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(r),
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
                    Icons.home_repair_service_rounded,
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
                        r.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kamar ${r.roomNumber} · ${r.tenantName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF777777),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dmy(r.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Flexible(
                  child: DamageStatusChip(
                    status: r.status,
                    label: r.statusLabel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
