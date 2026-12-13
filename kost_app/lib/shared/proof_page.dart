import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../core/api_client.dart';

class ProofPage extends StatefulWidget {
  final ApiClient api;
  final String path; // contoh: /api/tenant/payments/3/proof
  const ProofPage({super.key, required this.api, required this.path});

  @override
  State<ProofPage> createState() => _ProofPageState();
}

class _ProofPageState extends State<ProofPage> {
  Uint8List? _bytes;
  bool _loading = true;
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
      final res = await widget.api.dio.get<List<int>>(
        widget.path,
        options: Options(responseType: ResponseType.bytes),
      );
      if (mounted) setState(() => _bytes = Uint8List.fromList(res.data!));
    } on DioException catch (e) {
      if (mounted) {
        setState(() => _error =
            e.response?.statusCode == 404 ? 'File bukti tidak ditemukan' : errorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bukti Transfer')),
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
              : InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 5,
                  child: Center(child: Image.memory(_bytes!)),
                ),
    );
  }
}