import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api_client.dart';
import '../core/auth_store.dart';

class ChangePasswordPage extends StatefulWidget {
  final AuthStore auth;
  final ApiClient api;
  const ChangePasswordPage({super.key, required this.auth, required this.api});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_old.text.isEmpty || _new.text.isEmpty) {
      setState(() => _error = 'Semua kolom wajib diisi');
      return;
    }
    if (_new.text.length < 6) {
      setState(() => _error = 'Password baru minimal 6 karakter');
      return;
    }
    if (_new.text != _confirm.text) {
      setState(() => _error = 'Konfirmasi password tidak sama');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.api.dio.post('/api/auth/change-password', data: {
        'old_password': _old.text,
        'new_password': _new.text,
      });
      await widget.auth.setMustChange(false);
      if (!mounted) return;
      context.go(widget.auth.role == 'owner' ? '/owner' : '/tenant');
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ganti Password'),
        actions: [
          TextButton(
            onPressed: () => widget.auth.clear(),
            child: const Text('Keluar'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.auth.mustChangePassword)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Demi keamanan, ganti password awal kamu sebelum melanjutkan.'),
              ),
            TextField(
              controller: _old,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Password lama', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _new,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Password baru (min. 6 karakter)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirm,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Ulangi password baru', border: OutlineInputBorder()),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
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