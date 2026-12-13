
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import 'expense.dart';
import 'expense_repository.dart';

class ExpenseFormPage extends StatefulWidget {
  final ExpenseRepository repo;
  final Expense? expense; // null = tambah baru
  final int? damageReportId; // diisi bila dari laporan kerusakan
  final String? prefillTitle;
  final String? prefillNote;

  const ExpenseFormPage({
    super.key,
    required this.repo,
    this.expense,
    this.damageReportId,
    this.prefillTitle,
    this.prefillNote,
  });

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  late final _title = TextEditingController(
    text: widget.expense?.title ?? widget.prefillTitle ?? '',
  );

  late final _amount = TextEditingController(
    text: widget.expense == null ? '' : '${widget.expense!.amount}',
  );

  late final _note = TextEditingController(
    text: widget.expense?.note ?? widget.prefillNote ?? '',
  );

  late String _category = widget.expense?.category ??
      (widget.damageReportId != null ? 'perbaikan' : 'lainnya');

  late DateTime _date = widget.expense == null
      ? DateTime.now()
      : DateTime.parse(widget.expense!.expenseDate);

  bool _saving = false;
  String? _error;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Tanggal pengeluaran',
    );

    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final amount = int.tryParse(_amount.text);

    if (title.isEmpty) {
      return setState(() => _error = 'Judul wajib diisi');
    }

    if (amount == null || amount < 1) {
      return setState(() => _error = 'Nominal wajib diisi');
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.repo.save(
        id: widget.expense?.id,
        damageReportId: widget.damageReportId,
        title: title,
        category: _category,
        amount: amount,
        expenseDate: ymd(_date),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.damageReportId != null
              ? 'Jadikan Pengeluaran'
              : widget.expense == null
                  ? 'Catat Pengeluaran'
                  : 'Edit Pengeluaran',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final e in expenseCategories.entries)
                  DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(dmy(ymd(_date))),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
