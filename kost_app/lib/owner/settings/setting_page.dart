import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../shared/snack.dart';

class SettingPage extends StatefulWidget {
  final ApiClient api;
  const SettingPage({super.key, required this.api});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final _kost = TextEditingController();
  final _bankName = TextEditingController();
  final _bankAccount = TextEditingController();
  final _bankHolder = TextEditingController();
  int _dueDay = 5;

  bool _loading = true;
  bool _saving = false;
  String? _error;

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
      final res = await widget.api.dio.get('/api/owner/settings');
      final d = res.data['data'] as Map<String, dynamic>;
      _kost.text = d['kost_name'] ?? '';
      _bankName.text = d['bank_name'] ?? '';
      _bankAccount.text = d['bank_account'] ?? '';
      _bankHolder.text = d['bank_holder'] ?? '';
      _dueDay = int.parse('${d['due_day']}');
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_kost.text.trim().isEmpty) {
      setState(() => _error = 'Nama kost wajib diisi');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.dio.put('/api/owner/settings', data: {
        'kost_name': _kost.text.trim(),
        'due_day': _dueDay,
        'bank_name': _bankName.text.trim(),
        'bank_account': _bankAccount.text.trim(),
        'bank_holder': _bankHolder.text.trim(),
      });
      if (mounted) showSnack(context, 'Pengaturan disimpan');
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _kost.dispose();
    _bankName.dispose();
    _bankAccount.dispose();
    _bankHolder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _kost,
                    decoration: const InputDecoration(
                        labelText: 'Nama kost', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _dueDay,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal jatuh tempo tiap bulan',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (var d = 1; d <= 28; d++)
                        DropdownMenuItem(value: d, child: Text('Tanggal $d')),
                    ],
                    onChanged: (v) => setState(() => _dueDay = v!),
                  ),
                  const SizedBox(height: 24),
                  const Text('Rekening tujuan transfer',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bankName,
                    decoration: const InputDecoration(
                        labelText: 'Nama bank', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _bankAccount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Nomor rekening', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _bankHolder,
                    decoration: const InputDecoration(
                        labelText: 'Atas nama', border: OutlineInputBorder()),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ),
    );
  }
}