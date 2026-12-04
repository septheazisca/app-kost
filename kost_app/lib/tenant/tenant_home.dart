import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api_client.dart';
import '../core/auth_store.dart';

class TenantHome extends StatelessWidget {
  final AuthStore auth;
  final ApiClient api;
  const TenantHome({super.key, required this.auth, required this.api});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Penyewa'),
        actions: [
          IconButton(
            tooltip: 'Ganti password',
            icon: const Icon(Icons.lock_reset),
            onPressed: () => context.push('/change-password'),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => auth.clear(),
          ),
        ],
      ),
      body: Center(
        child: FutureBuilder(
          future: api.dio.get('/api/auth/me'),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            if (snap.hasError) return Text(errorMessage(snap.error!));
            final user = snap.data!.data['data'];
            return Text('Login sebagai ${user['username']} (${user['role']})');
          },
        ),
      ),
    );
  }
}