import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/auth_store.dart';
import 'core/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthStore();
  await auth.load();
  final api = ApiClient(auth);
  runApp(KostApp(auth: auth, api: api));
}

class KostApp extends StatefulWidget {
  final AuthStore auth;
  final ApiClient api;
  const KostApp({super.key, required this.auth, required this.api});

  @override
  State<KostApp> createState() => _KostAppState();
}

class _KostAppState extends State<KostApp> {
  late final _router = buildRouter(widget.auth, widget.api);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kost Manager',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      routerConfig: _router,
    );
  }
}