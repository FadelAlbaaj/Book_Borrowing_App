/// Every auth path in one place (relative to API_BASE_URL).
class AuthEndpoints {
  static const register = '/auth/register/user';
  static const login = '/auth/login/user';
  static const logout = '/auth/logout/user';
  static const me = '/user';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyOtp = '/auth/verify-otp';
  static const resetPassword = '/auth/reset-password';
  static const fcmToken = '/auth/fcm-token';
}