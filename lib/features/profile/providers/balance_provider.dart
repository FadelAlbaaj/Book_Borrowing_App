import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/auth/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userBalanceProvider = FutureProvider.autoDispose<double>((ref) async {
  final user = ref.watch(authProvider.select((s) => s.user));
  if (user == null) return 0.0;

  final api = ref.read(apiClientProvider).dio;
  final response = await api.get('/money-accounts/${user.id}');
  final data = response.data;

  if (data is Map<String, dynamic>) {
    final raw = data['balance'];
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw) ?? 0.0;
  }

  return 0.0;
});
