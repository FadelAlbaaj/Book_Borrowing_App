import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:dio/dio.dart';

import '../models/user_model.dart';
//هذا الملف الوحيد الذي يتكلم مع السيرفر في موضوع المصادقة، وفيه نسختان: وهمية وحقيقية.
class AuthResult {
  const AuthResult({required this.token, required this.user});
  final String token;
  final UserModel user;
}

/// Message is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class AuthService {
  Future<AuthResult> login({required String phone, required String password});
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String password,
  });
  Future<void> logout();
}

/// Works without a backend. Password "000000" fails, to test the error path.
class MockAuthService implements AuthService {
  @override
  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (password == '000000') {
      throw const AuthException('Wrong phone number or password');
    }
    return AuthResult(
      token: 'mock-token',
      user: UserModel(id: 1, name: 'Lumen Reader', phone: phone),
    );
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return AuthResult(
      token: 'mock-token',
      user: UserModel(id: 1, name: name, phone: phone),
    );
  }

  @override
  Future<void> logout() async {}
}

/// Real Laravel API. Agree on the endpoints and JSON keys with the backend team.
/// Assumed: POST /login, /register, /logout  ->  { token, user: {id,name,phone} }
class ApiAuthService implements AuthService {
  ApiAuthService(this._api);
  final ApiClient _api;

  @override
  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/auth/login/user',
        data: {'phone': phone, 'password': password},
      );
      return _parse(res);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/auth/register/user',
        data: {
          'name': name,
          'phone': phone,
          'password': password,
          'password_confirmation': password,
        },
      );
      return _parse(res);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post<dynamic>('/auth/logout/user');
    } on DioException catch (_) {
      // Even if the server call fails we still log out locally.
    }
  }

  AuthResult _parse(Response<Map<String, dynamic>> res) {
    final body = res.data ?? {};
    final data = body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : body;
    return AuthResult(
      token: data['token'].toString(),
      user: UserModel.fromJson(Map<String, dynamic>.from(data['user'] as Map)),
    );
  }

  AuthException _mapError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return AuthException(first.first.toString());
        }
      }
      if (data['message'] != null) {
        return AuthException(data['message'].toString());
      }
    }
    final offline = e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError;
    return AuthException(
      offline
          ? 'Cannot reach the server. Check your connection.'
          : 'Something went wrong. Please try again.',
    );
  }
}