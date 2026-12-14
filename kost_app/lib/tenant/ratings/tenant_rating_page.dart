import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/snack.dart';
import '../../shared/star_rating.dart';

class TenantRatingPage extends StatefulWidget {
  final ApiClient api;
  const TenantRatingPage({super.key, required this.api});

  @override
  State<TenantRatingPage> createState() => _TenantRatingPageState();
}

class _TenantRatingPageState extends State<TenantRatingPage> {
  final _comment = TextEditingController();

  String _period = '';
  bool _alreadyRated = false;
  List<Map<String, dynamic>> _ratings = [];

  int _score = 0;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _formError;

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
      final res = await widget.api.dio.get('/api/tenant/ratings');
      final d = res.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          _period = d['period'];
          _alreadyRated = d['already_rated'] == true;
          _ratings = (d['ratings'] as List).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    if (_score == 0) {
      setState(() => _formError = 'Pilih jumlah bintang dulu');
      return;
    }
    setState(() {
      _sending = true;
      _formError = null;
    });
    try {
      await widget.api.dio.post(
        '/api/tenant/ratings',
        data: {'score': _score, 'comment': _comment.text.trim()},
      );
      if (mounted) {
        showSnack(context, 'Terima kasih atas penilaianmu');
        _comment.clear();
        _score = 0;
      }
      await _load();
    } catch (e) {
      if (mounted) {
        setState(() => _formError = errorMessage(e));
        _load(); // status "sudah rating" mungkin sudah berubah
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Widget _form() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bagaimana kost ini di ${periodLabel(_period)}?',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          StarInput(
            value: _score,
            onChanged: (v) => setState(() => _score = v),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: 'Komentar (opsional)',
              border: OutlineInputBorder(),
            ),
          ),
          if (_formError != null) ...[
            const SizedBox(height: 4),
            Text(_formError!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _sending ? null : _send,
            child: _sending
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Kirim rating'),
          ),
          const SizedBox(height: 4),
          const Text(
            'Rating bisa diberikan sekali per bulan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Rating')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_alreadyRated)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Kamu sudah memberi rating untuk ${periodLabel(_period)}. Terima kasih!',
                      ),
                    )
                  else
                    _form(),
                  const SizedBox(height: 24),
                  const Text(
                    'Riwayat rating kamu',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (_ratings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Belum ada rating'),
                    ),
                  for (final r in _ratings)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          StarDisplay(
                            value: asInt(r['score']).toDouble(),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(periodLabel(r['period'])),
                        ],
                      ),
                      subtitle: r['comment'] == null
                          ? null
                          : Text(r['comment']),
                    ),
                ],
              ),
            ),
    );
  }
}
