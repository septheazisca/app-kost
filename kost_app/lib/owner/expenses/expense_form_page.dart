
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import 'expense.dart';
import 'expense_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class ExpenseFormPage extends StatefulWidget {
  final ExpenseRepository repo;
  final Expense? expense;
  final int? damageReportId;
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF333333),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _date = picked);
    }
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
    final isFromDamage = widget.damageReportId != null;

    final pageTitle = isFromDamage
        ? 'Jadikan Pengeluaran'
        : widget.expense == null
            ? 'Catat Pengeluaran'
            : 'Edit Pengeluaran';

    return Scaffold(
      backgroundColor: pageBackground,

      appBar: AppBar(
        title: Text(
          pageTitle,
          style: const TextStyle(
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER FORM
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC16BEA),
                    Color(0xFFA855E8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isFromDamage
                              ? 'Catat Biaya Perbaikan'
                              : widget.expense == null
                                  ? 'Pengeluaran Baru'
                                  : 'Perbarui Pengeluaran',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Lengkapi informasi pengeluaran kost.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // FORM INFORMASI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Pengeluaran',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF333333),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _fieldLabel('Judul Pengeluaran'),

                  TextField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      hint: 'Masukkan judul pengeluaran',
                      icon: Icons.edit_note_outlined,
                    ),
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Kategori'),

                  DropdownButtonFormField<String>(
                    value: _category,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      hint: 'Pilih kategori',
                      icon: Icons.category_outlined,
                    ),
                    items: [
                      for (final e in expenseCategories.entries)
                        DropdownMenuItem(
                          value: e.key,
                          child: Text(
                            e.value,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _category = v);
                      }
                    },
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Nominal Pengeluaran'),

                  TextField(
                    controller: _amount,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _inputDecoration(
                      hint: 'Masukkan nominal',
                      icon: Icons.payments_outlined,
                      prefix: 'Rp ',
                    ),
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Tanggal Pengeluaran'),

                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: _inputDecoration(
                        hint: 'Pilih tanggal',
                        icon: Icons.calendar_today_outlined,
                      ),
                      child: Text(
                        dmy(ymd(_date)),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Catatan (Opsional)'),

                  TextField(
                    controller: _note,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      hint: 'Tambahkan catatan jika diperlukan',
                      icon: Icons.notes_outlined,
                    ),
                  ),
                ],
              ),
            ),

            // ERROR
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 22),

            // BUTTON SIMPAN
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primaryPurple.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_outlined, size: 19),
                          SizedBox(width: 8),
                          Text(
                            'Simpan Pengeluaran',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // LABEL INPUT
  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF444444),
        ),
      ),
    );
  }

  // STYLE INPUT
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    String? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: primaryPurple,
      ),
      prefixText: prefix,
      prefixStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF333333),
      ),
      filled: true,
      fillColor: const Color(0xFFF8F7FA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: primaryPurple,
          width: 1.3,
        ),
      ),
    );
  }
}
