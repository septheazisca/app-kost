import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';

class DamageFormPage extends StatefulWidget {
  final ApiClient api;
  const DamageFormPage({super.key, required this.api});

  @override
  State<DamageFormPage> createState() => _DamageFormPageState();
}

class _DamageFormPageState extends State<DamageFormPage> {
  static const _maxBytes = 2 * 1024 * 1024;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();

  Uint8List? _bytes;
  String _filename = 'foto.jpg';
  bool _sending = false;
  String? _error;

  Future<void> _pick() async {
    try {
      // Kompres: sisi terpanjang maksimal 1600 px, kualitas 80
      final x = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (x == null) return;

      final bytes = await x.readAsBytes();
      if (bytes.length > _maxBytes) {
        setState(() => _error = 'Ukuran gambar masih di atas 2 MB, pilih gambar lain');
        return;
      }
      setState(() {
        _bytes = bytes;
        _filename = x.name.isEmpty ? 'foto.jpg' : x.name;
        _error = null;
      });
    } catch (_) {
      setState(() => _error = 'Gagal membuka galeri');
    }
  }

  Future<void> _send() async {
    final title = _title.text.trim();
    final description = _description.text.trim();

    if (title.isEmpty) return setState(() => _error = 'Judul wajib diisi');
    if (description.isEmpty) return setState(() => _error = 'Deskripsi wajib diisi');
    if (_bytes == null) return setState(() => _error = 'Foto kerusakan wajib dilampirkan');

    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final form = FormData.fromMap({
        'title': title,
        'description': description,
        'photo': MultipartFile.fromBytes(_bytes!, filename: _filename),
      });
      await widget.api.dio.post('/api/tenant/damage-reports', data: form);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
          _sending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapor Kerusakan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              maxLength: 150,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Judul (contoh: Lampu kamar mati)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              maxLines: 4,
              maxLength: 2000,
              decoration: const InputDecoration(
                  labelText: 'Deskripsi kerusakan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            if (_bytes != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(_bytes!, fit: BoxFit.contain),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _sending ? null : _pick,
              icon: const Icon(Icons.photo_library),
              label: Text(_bytes == null ? 'Pilih foto dari galeri' : 'Ganti foto'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: _sending
                  ? const SizedBox(
                      height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Kirim laporan'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Foto wajib, format JPG atau PNG, maksimal 2 MB.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}