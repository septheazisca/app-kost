
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import 'expense.dart';
import 'expense_form_page.dart';
import 'expense_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class ExpensePage extends StatefulWidget {
  final ApiClient api;

  const ExpensePage({super.key, required this.api});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  late final _repo = ExpenseRepository(widget.api);

  final TextEditingController _searchController = TextEditingController();

  String? _month = recentPeriods()[1];
  String _search = '';

  List<Expense> _items = [];
  bool _loading = true;
  String? _error;

  int get _total => _items.fold(0, (sum, e) => sum + e.amount);

  List<Expense> get _filteredItems {
    if (_search.trim().isEmpty) return _items;

    final query = _search.toLowerCase().trim();

    return _items.where((e) {
      return e.title.toLowerCase().contains(query) ||
          e.categoryLabel.toLowerCase().contains(query);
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
      final data = await _repo.list(month: _month);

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

  Future<void> _openForm([Expense? expense]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseFormPage(
          repo: _repo,
          expense: expense,
        ),
      ),
    );

    if (saved == true) {
      if (mounted) {
        showSnack(
          context,
          expense == null
              ? 'Pengeluaran dicatat'
              : 'Pengeluaran diperbarui',
        );
      }
      _load();
    }
  }

  Future<void> _delete(Expense e) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus pengeluaran?',
      message: '"${e.title}" sebesar ${rupiah(e.amount)} akan dihapus.',
      confirmLabel: 'Hapus',
    );

    if (!ok) return;

    try {
      await _repo.delete(e.id);

      if (mounted) {
        showSnack(context, 'Pengeluaran dihapus');
      }

      _load();
    } catch (err) {
      if (mounted) {
        showSnack(context, errorMessage(err));
      }
    }
  }

  void _changeMonth(String? value) {
    if (_month == value) return;

    setState(() {
      _month = value;
    });

    _load();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      backgroundColor: pageBackground,

      appBar: AppBar(
        title: const Text(
          'Pengeluaran',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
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
        onPressed: () => _openForm(),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.add),
        label: const Text(
          'Catat',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: RefreshIndicator(
        color: primaryPurple,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            // HEADER KELOLA PENGELUARAN
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Container(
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
                      'Kelola Pengeluaran Kost',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Catat dan pantau biaya operasional kost.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _statCard(
                            Icons.payments_outlined,
                            _loading ? '-' : rupiah(_total),
                            'Total Pengeluaran',
                          ),
                        ),

                        const SizedBox(width: 9),

                        Expanded(
                          child: _statCard(
                            Icons.receipt_long_outlined,
                            _loading ? '-' : '${_items.length}',
                            'Transaksi',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // FILTER BULAN
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Periode Pengeluaran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: primaryPurple,
                          size: 20,
                        ),

                        const SizedBox(width: 10),

                        const Text(
                          'Bulan',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String?>(
                              value: _month,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: primaryPurple,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF333333),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua bulan'),
                                ),
                                for (final p in recentPeriods())
                                  DropdownMenuItem(
                                    value: p,
                                    child: Text(periodLabel(p)),
                                  ),
                              ],
                              onChanged: _changeMonth,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _search = value);
                  },
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Cari judul pengeluaran...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: primaryPurple,
                      size: 20,
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _search = '');
                            },
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // JUDUL DAFTAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Pengeluaran',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),

                  Text(
                    '${filtered.length} pengeluaran',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // LOADING
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 45),
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryPurple,
                  ),
                ),
              )

            // ERROR
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 40,
                      color: Colors.grey,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: _load,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryPurple,
                      ),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              )

            // DATA KOSONG
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: Column(
                  children: [
                    Icon(
                      _search.isNotEmpty
                          ? Icons.search_off
                          : Icons.receipt_long_outlined,
                      size: 45,
                      color: Colors.grey.shade400,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _search.isNotEmpty
                          ? 'Pengeluaran tidak ditemukan'
                          : 'Belum ada pengeluaran',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )

            // DAFTAR CARD
            else
              ...filtered.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openForm(e),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            // ICON PENGELUARAN
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: lightPurple,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.receipt_long_outlined,
                                color: primaryPurple,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // INFORMASI PENGELUARAN
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF333333),
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.category_outlined,
                                        size: 13,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          e.categoryLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 4),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 12,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          dmy(e.expenseDate),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  if (e.damageReportId != null) ...[
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.build_outlined,
                                          size: 12,
                                          color: primaryPurple,
                                        ),
                                        const SizedBox(width: 4),
                                        const Expanded(
                                          child: Text(
                                            'Dari laporan kerusakan',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: primaryPurple,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(width: 7),

                            // NOMINAL DAN HAPUS
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  rupiah(e.amount),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primaryPurple,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                IconButton(
                                  onPressed: () => _delete(e),
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 19,
                                    color: Color(0xFFD20D0D),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // CARD STATISTIK
  Widget _statCard(
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 19,
          ),

          const SizedBox(height: 9),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
