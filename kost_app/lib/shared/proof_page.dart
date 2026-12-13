import 'package:flutter/material.dart';
import '../core/api_client.dart';
import 'proof_view.dart';

class ProofPage extends StatelessWidget {
  final ApiClient api;
  final String path;
  const ProofPage({super.key, required this.api, required this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bukti Transfer')),
      body: ProofView(api: api, path: path, interactive: true),
    );
  }
}