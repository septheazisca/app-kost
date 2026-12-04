import 'package:dio/dio.dart';
import 'auth_store.dart';
import 'config.dart';

class ApiClient {
  final AuthStore auth;
  late final Dio dio;

  ApiClient(this.auth) {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': '1', // lewati halaman peringatan ngrok
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (auth.token != null) {
          options.headers['Authorization'] = 'Bearer ${auth.token}';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        // Token kedaluwarsa/tidak valid -> keluar, router otomatis ke login
        if (e.response?.statusCode == 401 && auth.loggedIn) {
          await auth.clear();
        }
        handler.next(e);
      },
    ));
  }
}

String errorMessage(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Tidak bisa terhubung ke server';
    }
  }
  return 'Terjadi kesalahan';
}