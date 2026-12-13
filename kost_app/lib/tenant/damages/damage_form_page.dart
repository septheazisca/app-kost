
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class DamageFormPage extends StatefulWidget {
  final ApiClient api;

  const DamageFormPage({
    super.key,
    required this.api,
  });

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
      final x = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );

      if (x == null) return;

      final bytes = await x.readAsBytes();

      if (bytes.length > _maxBytes) {
        setState(() {
          _error = 'Ukuran gambar masih di atas 2 MB, pilih gambar lain.';
        });
        return;
      }

      setState(() {
        _bytes = bytes;
        _filename = x.name.isEmpty ? 'foto.jpg' : x.name;
        _error = null;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal membuka galeri.';
      });
    }
  }

  Future<void> _send() async {
    final title = _title.text.trim();
    final description = _description.text.trim();

    if (title.isEmpty) {
      setState(() => _error = 'Judul wajib diisi.');
      return;
    }

    if (description.isEmpty) {
      setState(() => _error = 'Deskripsi wajib diisi.');
      return;
    }

    if (_bytes == null) {
      setState(() => _error = 'Foto kerusakan wajib dilampirkan.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final form = FormData.fromMap({
        'title': title,
        'description': description,
        'photo': MultipartFile.fromBytes(
          _bytes!,
          filename: _filename,
        ),
      });

      await widget.api.dio.post(
        '/api/tenant/damage-reports',
        data: form,
      );

      if (mounted) {
        Navigator.pop(context, true);
      }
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

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? helper,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: Icon(icon, color: primaryPurple),
      filled: true,
      fillColor: pageBackground,
      labelStyle: const TextStyle(color: Colors.grey),
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 13,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryPurple,
          width: 1.5,
        ),
      ),
      counterStyle: const TextStyle(color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Lapor Kerusakan',
          style: TextStyle(
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
            fontSize: 18,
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _introCard(),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        color: primaryPurple,
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Informasi Kerusakan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextField(
                    controller: _title,
                    maxLength: 150,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      label: 'Judul laporan',
                      hint: 'Contoh: Lampu kamar mati',
                      icon: Icons.title_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _description,
                    maxLines: 5,
                    maxLength: 2000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      label: 'Deskripsi kerusakan',
                      hint: 'Jelaskan kondisi kerusakan secara detail...',
                      icon: Icons.description_outlined,
                      helper: 'Jelaskan lokasi dan kondisi kerusakan.',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _photoSection(),

            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFD20D0D),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFD20D0D),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 22),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 19),
                label: Text(
                  _sending ? 'Mengirim laporan...' : 'Kirim Laporan',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primaryPurple.withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Pastikan informasi dan foto yang dilampirkan sudah sesuai sebelum mengirim laporan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _introCard() {
    return Container(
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
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ada kerusakan di kamar?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Sampaikan laporan agar pemilik dapat mengetahui dan menindaklanjutinya.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Icon(
            Icons.home_repair_service_outlined,
            color: Colors.white,
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _photoSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.camera_alt_outlined,
                color: primaryPurple,
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'Foto Kerusakan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              SizedBox(width: 5),
              Text(
                '*',
                style: TextStyle(
                  color: Color(0xFFD20D0D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Lampirkan foto sebagai bukti kondisi kerusakan.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),

          if (_bytes != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                _bytes!,
                width: double.infinity,
                height: 230,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: lightPurple,
                  child: const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: primaryPurple,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _filename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF555555),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _sending
                      ? null
                      : () {
                          setState(() {
                            _bytes = null;
                            _filename = 'foto.jpg';
                            _error = null;
                          });
                        },
                  child: const Text(
                    'Hapus',
                    style: TextStyle(color: Color(0xFFD20D0D)),
                  ),
                ),
              ],
            ),
          ] else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: primaryPurple.withOpacity(0.2),
                  style: BorderStyle.solid,
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    color: primaryPurple,
                    size: 44,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada foto dipilih',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF555555),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: _sending ? null : _pick,
              icon: const Icon(
                Icons.photo_library_outlined,
                size: 19,
              ),
              label: Text(
                _bytes == null ? 'Pilih Foto dari Galeri' : 'Ganti Foto',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryPurple,
                side: const BorderSide(color: primaryPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 15,
                color: Colors.grey,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Format JPG atau PNG, maksimal 2 MB.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
