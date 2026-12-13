import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import 'expense.dart';
import 'expense_form_page.dart';
import 'expense_repository.dart';

class ExpensePage extends StatefulWidget {
  final ApiClient api;
  const ExpensePage({super.key, required this.api});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  late final _repo = ExpenseRepository(widget.api);

  String? _month = recentPeriods()[1]; // bulan ini
  List<Expense> _items = [];
  bool _loading = true;
  String? _error;

  int get _total => _items.fold(0, (sum, e) => sum + e.amount);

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
      final data = await _repo.list(month: _month);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Expense? expense]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ExpenseFormPage(repo: _repo, expense: expense)),
    );
    if (saved == true) {
      if (mounted) {
        showSnack(context, expense == null ? 'Pengeluaran dicatat' : 'Pengeluaran diperbarui');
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
      if (mounted) showSnack(context, 'Pengeluaran dihapus');
      _load();
    } catch (err) {
      if (mounted) showSnack(context, errorMessage(err));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengeluaran')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Text('Bulan: '),
                const SizedBox(width: 8),
                DropdownButton<String?>(
                  value: _month,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Semua bulan')),
                    for (final p in recentPeriods())
                      DropdownMenuItem(value: p, child: Text(periodLabel(p))),
                  ],
                  onChanged: (v) {
                    _month = v;
                    _load();
                  },
                ),
              ],
            ),
          ),
          if (!_loading && _error == null)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: ListTile(
                title: Text(_month == null ? 'Total semua pengeluaran' : 'Total ${periodLabel(_month!)}'),
                trailing: Text(rupiah(_total),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          Expanded(
            child: AsyncList<Expense>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: 'Belum ada pengeluaran',
              itemBuilder: (ctx, e) => ListTile(
                title: Text(e.title),
                subtitle: Text(
                  '${e.categoryLabel} · ${dmy(e.expenseDate)}'
                  '${e.damageReportId != null ? ' · dari laporan kerusakan' : ''}',
                ),
                onTap: () => _openForm(e),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(rupiah(e.amount)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(e),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}