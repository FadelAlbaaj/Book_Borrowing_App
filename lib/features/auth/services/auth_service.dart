import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:dio/dio.dart';

import '../models/user_model.dart';
import 'auth_endpoints.dart';

class AuthResult {
  const AuthResult({required this.token, required this.user});
  final String token;
  final UserModel user;
}

/// Backend login accepts max 10 chars, so we always send 09XXXXXXXX.
String normalizePhone(String input) {
  var d = input.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('00963')) {
    d = d.substring(5);
  } else if (d.startsWith('963')) {
    d = d.substring(3);
  }
  if (d.startsWith('0')) d = d.substring(1);
  return '0$d';
}

/// Message is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message, {this.unauthorized = false});
  final String message;
  final bool unauthorized;
  @override
  String toString() => message;
}

abstract class AuthService {
  Future<AuthResult> login({required String phone, required String password});
  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<UserModel> me();
  Future<void> logout();
  Future<void> sendResetCode(String email);
  Future<void> verifyResetCode(String email, String code);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  });
}

/// Works without a backend.
/// Password "000000" fails login. The reset code is always 123456.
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
    required String email,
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
  Future<UserModel> me() async =>
      const UserModel(id: 1, name: 'Lumen Reader', phone: '');

  @override
  Future<void> logout() async {}

  @override
  Future<void> sendResetCode(String email) async =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<void> verifyResetCode(String email, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (code != '123456') throw const AuthException('Invalid or expired code');
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async =>
      Future<void>.delayed(const Duration(milliseconds: 600));
}

/// Real Laravel API. Paths live in auth_endpoints.dart.
/// Response: { status, message, data: { user, token } }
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
        AuthEndpoints.login,
        data: {'phone': normalizePhone(phone), 'password': password},
      );
      return _parse(res);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    // The backend wants firstname + lastname (max 15 chars each).
    final parts = name.trim().split(RegExp(r'\s+'));
    final firstname = parts.first;
    final lastname =
        parts.length > 1 ? parts.sublist(1).join(' ') : parts.first;

    try {
      final res = await _api.post<Map<String, dynamic>>(
        AuthEndpoints.register,
        data: {
          'firstname': firstname,
          'lastname': lastname,
          'email': email.trim(),
          'phone': normalizePhone(phone),
          'password': password,
          'password_confirmation': password,
        },
      );
      return _parse(res);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// Current user. Throws AuthException(unauthorized: true) when the token
  /// is no longer valid.
  @override
  Future<UserModel> me() async {
    try {
      final res = await _api.get<Map<String, dynamic>>(AuthEndpoints.me);
      final body = res.data ?? {};
      final raw = body['data'] is Map ? body['data'] as Map : body;
      final map = Map<String, dynamic>.from(raw);
      return UserModel.fromJson(
        map['user'] is Map
            ? Map<String, dynamic>.from(map['user'] as Map)
            : map,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const AuthException('Session expired', unauthorized: true);
      }
      throw _mapError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post<dynamic>(AuthEndpoints.logout);
    } on DioException catch (_) {
      // Even if the server call fails we still log out locally.
    }
  }

  @override
  Future<void> sendResetCode(String email) async {
    try {
      await _api.post<dynamic>(
        AuthEndpoints.forgotPassword,
        data: {'email': email.trim()},
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> verifyResetCode(String email, String code) async {
    try {
      await _api.post<dynamic>(
        AuthEndpoints.verifyOtp,
        data: {'email': email.trim(), 'code': code.trim()},
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      await _api.post<dynamic>(
        AuthEndpoints.resetPassword,
        data: {
          'email': email.trim(),
          'code': code.trim(),
          'password': password,
          'password_confirmation': password,
        },
      );
    } on DioException catch (e) {
      throw _mapError(e);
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