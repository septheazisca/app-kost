import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/damage_report.dart';
import '../../shared/proof_page.dart';
import '../../shared/proof_view.dart';
import '../../shared/snack.dart';
import '../expenses/expense_form_page.dart';
import '../expenses/expense_repository.dart';
import 'damage_repository.dart';

class OwnerDamageDetailPage extends StatefulWidget {
  final ApiClient api;
  final OwnerDamageRepository repo;
  final int reportId;

  const OwnerDamageDetailPage({
    super.key,
    required this.api,
    required this.repo,
    required this.reportId,
  });

  @override
  State<OwnerDamageDetailPage> createState() => _OwnerDamageDetailPageState();
}

class _OwnerDamageDetailPageState extends State<OwnerDamageDetailPage> {
  late final _expenseRepo = ExpenseRepository(widget.api);
  final _note = TextEditingController();

  DamageReport? _report;
  String _status = 'submitted';
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _formError;

  String get _photoPath => '/api/owner/damage-reports/${widget.reportId}/photo';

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
      final r = await widget.repo.detail(widget.reportId);
      if (mounted) {
        setState(() {
          _report = r;
          _status = r.status;
          _note.text = r.ownerNote ?? '';
          _formError = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveStatus() async {
    final note = _note.text.trim();
    if (_status == 'rejected' && note.isEmpty) {
      setState(() => _formError = 'Catatan wajib diisi bila laporan ditolak');
      return;
    }
    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await widget.repo.updateStatus(widget.reportId, _status, note);
      if (mounted) showSnack(context, 'Status laporan diperbarui');
      await _load();
    } catch (e) {
      if (mounted) setState(() => _formError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toExpense() async {
    final r = _report!;
    var title = 'Perbaikan: ${r.title}';
    if (title.length > 150) title = title.substring(0, 150);

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseFormPage(
          repo: _expenseRepo,
          damageReportId: r.id,
          prefillTitle: title,
          prefillNote: 'Kamar ${r.roomNumber}, dilaporkan ${r.tenantName}',
        ),
      ),
    );
    if (saved == true) {
      if (mounted) showSnack(context, 'Pengeluaran dicatat dari laporan ini');
      _load();
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _report;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
                  ]),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(r!.title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('Kamar ${r.roomNumber} · ${r.tenantName} · ${dmy(r.createdAt)}',
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    Text(r.description),
                    const SizedBox(height: 16),
                    const Text('Foto (ketuk untuk perbesar)',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ProofPage(api: widget.api, path: _photoPath)),
                      ),
                      child: Container(
                        height: 300,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ProofView(api: widget.api, path: _photoPath),
                      ),
                    ),
                    const Divider(height: 40),
                    const Text('Tindak lanjut', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(
                          labelText: 'Status', border: OutlineInputBorder()),
                      items: [
                        for (final e in damageStatusLabels.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _note,
                      maxLines: 3,
                      maxLength: 1000,
                      decoration: InputDecoration(
                        labelText: _status == 'rejected'
                            ? 'Catatan untuk penyewa (wajib)'
                            : 'Catatan untuk penyewa (opsional)',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (_formError != null) ...[
                      const SizedBox(height: 4),
                      Text(_formError!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _saving ? null : _saveStatus,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Simpan status'),
                    ),
                    const SizedBox(height: 24),
                    if (r.expenseId != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                            'Laporan ini sudah dicatat sebagai pengeluaran. Lihat atau ubah di menu Pengeluaran.'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: r.status == 'rejected' ? null : _toExpense,
                        icon: const Icon(Icons.receipt_long),
                        label: Text(r.status == 'rejected'
                            ? 'Laporan ditolak, tidak bisa dijadikan pengeluaran'
                            : 'Jadikan Pengeluaran'),
                      ),
                  ],
                ),
    );
  }
}