import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/invoice.dart';

class UploadProofPage extends StatefulWidget {
  final ApiClient api;
  final Invoice invoice;
  const UploadProofPage({super.key, required this.api, required this.invoice});

  @override
  State<UploadProofPage> createState() => _UploadProofPageState();
}

class _UploadProofPageState extends State<UploadProofPage> {
  static const _maxBytes = 2 * 1024 * 1024;

  final _picker = ImagePicker();
  Uint8List? _bytes;
  String _filename = 'bukti.jpg';
  bool _sending = false;
  String? _error;

  Future<void> _pick() async {
    try {
      // Kompres di sini: sisi terpanjang maksimal 1600 px, kualitas 80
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
        _filename = x.name.isEmpty ? 'bukti.jpg' : x.name;
        _error = null;
      });
    } catch (_) {
      setState(() => _error = 'Gagal membuka galeri');
    }
  }

  Future<void> _send() async {
    if (_bytes == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final form = FormData.fromMap({
        'proof': MultipartFile.fromBytes(_bytes!, filename: _filename),
      });
      await widget.api.dio
          .post('/api/tenant/invoices/${widget.invoice.id}/payments', data: form);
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
  Widget build(BuildContext context) {
    final inv = widget.invoice;
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Bukti Transfer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                title: Text('Tagihan ${periodLabel(inv.period)}'),
                subtitle: const Text('Transfer tepat sesuai nominal tagihan'),
                trailing: Text(rupiah(inv.amount),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),
            if (_bytes != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(_bytes!, fit: BoxFit.contain),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _sending ? null : _pick,
              icon: const Icon(Icons.photo_library),
              label: Text(_bytes == null ? 'Pilih gambar dari galeri' : 'Ganti gambar'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_bytes == null || _sending) ? null : _send,
              child: _sending
                  ? const SizedBox(
                      height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Kirim bukti'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Format JPG atau PNG, maksimal 2 MB.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}