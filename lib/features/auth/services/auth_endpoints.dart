class AuthEndpoints {
  static const register = '/auth/register/user';
  static const login = '/auth/login/user';
  static const logout = '/auth/logout/user';
  static const me = '/user';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyOtp = '/auth/verify-reset-otp';   // ← كان /auth/verify-otp
  static const resetPassword = '/auth/reset-password';
  static const fcmToken = '/auth/fcm-token';           // ← تحققي إذا موجود في route:list
}