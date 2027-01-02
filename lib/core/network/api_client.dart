import 'package:book_borrowing_app/core/navigation/navigator_key.dart';
import 'package:book_borrowing_app/core/providers/shared_prefs_provider.dart';
import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../constants/api_constants.dart';

class ApiClient {
  ApiClient(this._prefs) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _prefs.getString(ApiConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          final path = e.requestOptions.path;
         final isAuthCall = path.contains('login') ||
    path.contains('register') ||
    path.contains('fcm-token');
          if (e.response?.statusCode == 401 && !isAuthCall) {
            await _prefs.remove(ApiConstants.tokenKey);
            await _prefs.remove('user');
            try { await FirebaseMessaging.instance.unregister(); } catch (_) {}
            navigatorKey.currentState?.pushNamedAndRemoveUntil(
              AuthScreen.loginRoute,
              (_) => false,
            );
          }
          handler.next(e);
        },
      ),
    );
  }

  final SharedPreferences _prefs;
  late final Dio dio;

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) =>
      dio.get<T>(path, queryParameters: query);
  Future<Response<T>> post<T>(String path, {Object? data}) =>
      dio.post<T>(path, data: data);
  Future<Response<T>> put<T>(String path, {Object? data}) =>
      dio.put<T>(path, data: data);
  Future<Response<T>> delete<T>(String path) => dio.delete<T>(path);
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.read(sharedPrefsProvider)),
);