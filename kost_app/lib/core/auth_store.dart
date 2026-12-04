import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStore extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  String? token;
  String? role;
  bool mustChangePassword = false;

  bool get loggedIn => token != null;

  Future<void> load() async {
    token = await _storage.read(key: 'token');
    role = await _storage.read(key: 'role');
    mustChangePassword = (await _storage.read(key: 'must')) == '1';
    notifyListeners();
  }

  Future<void> save({
    required String token,
    required String role,
    required bool mustChange,
  }) async {
    this.token = token;
    this.role = role;
    mustChangePassword = mustChange;
    await _storage.write(key: 'token', value: token);
    await _storage.write(key: 'role', value: role);
    await _storage.write(key: 'must', value: mustChange ? '1' : '0');
    notifyListeners();
  }

  Future<void> setMustChange(bool value) async {
    mustChangePassword = value;
    await _storage.write(key: 'must', value: value ? '1' : '0');
    notifyListeners();
  }

  Future<void> clear() async {
    token = null;
    role = null;
    mustChangePassword = false;
    await _storage.deleteAll();
    notifyListeners();
  }
}