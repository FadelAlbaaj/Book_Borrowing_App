import 'dart:async';
import 'dart:convert';

import 'package:book_borrowing_app/core/constants/api_constants.dart';
import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/core/providers/shared_prefs_provider.dart';
import 'package:book_borrowing_app/core/services/fcm_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final useMock = (dotenv.env['USE_MOCK'] ?? 'true') == 'true';
  return useMock
      ? MockAuthService()
      : ApiAuthService(ref.read(apiClientProvider));
});

class AuthState {
  const AuthState({this.isLoggedIn = false, this.user});
  final bool isLoggedIn;
  final UserModel? user;
}

class AuthNotifier extends Notifier<AuthState> {
  static const _userKey = 'user';

  @override
  AuthState build() {
    // Synchronous: prefs were loaded in main() before runApp.
    final prefs = ref.read(sharedPrefsProvider);
    if (prefs.getString(ApiConstants.tokenKey) == null) {
      return const AuthState();
    }
    UserModel? user;
    try {
      final raw = prefs.getString(_userKey);
      if (raw != null) {
        user = UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {}
    return AuthState(isLoggedIn: true, user: user);
  }

  Future<void> login({required String phone, required String password}) async {
    final result = await ref
        .read(authServiceProvider)
        .login(phone: phone, password: password);
    await _save(result);
  }

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final result = await ref
        .read(authServiceProvider)
        .register(name: name, phone: phone, email: email, password: password);
    await _save(result);
  }

  /// Called by the splash. True = session is fine (or we are offline),
  /// false = the token is no longer valid and was cleared.
  Future<bool> verifySession() async {
    if (!state.isLoggedIn) return false;
    final service = ref.read(authServiceProvider);
    if (service is MockAuthService) {
      _registerPush();
      return true;
    }

    final prefs = ref.read(sharedPrefsProvider);
    try {
      final user = await service.me();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
      state = AuthState(isLoggedIn: true, user: user);
      _registerPush();
      return true;
    } on AuthException catch (e) {
      if (e.unauthorized) {
        await ref.read(fcmServiceProvider).onLogout();
        await prefs.remove(ApiConstants.tokenKey);
        await prefs.remove(_userKey);
        state = const AuthState();
        return false;
      }
      _registerPush();
      return true; // no connection: keep the session
    } catch (_) {
      _registerPush();
      return true;
    }
  }

  Future<void> logout() async {
    final fcm = ref.read(fcmServiceProvider);
    // Both server calls still need the auth token.
    await fcm.removeFromServer();
    try {
      await ref.read(authServiceProvider).logout();
    } catch (_) {}
    await fcm.onLogout();
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.remove(ApiConstants.tokenKey);
    await prefs.remove(_userKey);
    state = const AuthState();
  }

  Future<void> _save(AuthResult result) async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(ApiConstants.tokenKey, result.token);
    await prefs.setString(_userKey, jsonEncode(result.user.toJson()));
    state = AuthState(isLoggedIn: true, user: result.user);
    _registerPush();
  }

  // Not awaited: push setup must not delay the UI.
  void _registerPush() => unawaited(ref.read(fcmServiceProvider).onLogin());
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);