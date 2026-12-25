import 'package:book_borrowing_app/core/network/api_client.dart';
import 'package:book_borrowing_app/features/bag/models/bag_item.dart';
import 'package:book_borrowing_app/features/orders/models/borrow_order.dart';
import 'package:dio/dio.dart';

class OrdersException implements Exception {
  final String message;

  const OrdersException(this.message);

  @override
  String toString() => message;
}

class OrdersService {
  OrdersService(this._api);

  final ApiClient _api;

  /// GET /api/orders
  /// Fetch all orders belonging to the authenticated user.
  Future<List<BorrowOrder>> fetchOrders({
    Map<String, String> fallbackTitles = const {},
  }) async {
    try {
      final response = await _api.get<dynamic>('/orders');

      final body = _asMap(response.data);
      final rawOrders = body['data'];

      if (rawOrders is! List) {
        throw const OrdersException(
          'Unexpected orders response from the server.',
        );
      }

      return rawOrders
          .whereType<Map>()
          .map(
            (json) => BorrowOrder.fromJson(
              _asMap(json),
              fallbackTitles: fallbackTitles,
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// POST /api/orders
  /// Create a new borrowing order.
  Future<BorrowOrder> createOrder({
    required List<BagItem> items,
    required String location,
    required DateTime dueDate,
  }) async {
    if (items.isEmpty) {
      throw const OrdersException('Your borrow bag is empty.');
    }

    final cleanLocation = location.trim();

    if (cleanLocation.isEmpty) {
      throw const OrdersException('Please enter a delivery location.');
    }

    final payload = {
      'delivery_location': cleanLocation,
      'due_date': _formatDate(dueDate),
      'books': items.map((item) {
        return {'book_id': item.book.id.toString(), 'copies': 1};
      }).toList(),
    };

    try {
      final response = await _api.post<dynamic>('/orders', data: payload);

      final body = _asMap(response.data);

      // Support both direct order responses and wrapped responses.
      final rawOrder = body['data'];
      final orderJson = rawOrder is Map ? _asMap(rawOrder) : body;

      // Preserve book titles from the borrow bag.
      final titles = {for (final item in items) item.book.id: item.book.title};

      return BorrowOrder.fromJson(orderJson, fallbackTitles: titles);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// Convert a date to YYYY-MM-DD.
  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  /// Safely convert dynamic JSON maps.
  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }

    return <String, dynamic>{};
  }

  OrdersException _mapError(DioException e) {
    final data = e.response?.data;

    if (data is Map) {
      final errors = data['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          return OrdersException(firstError.first.toString());
        }
      }

      if (data['message'] != null) {
        return OrdersException(data['message'].toString());
      }
    }

    final offline =
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError;

    if (offline) {
      return const OrdersException(
        'Cannot reach the server. Check your connection.',
      );
    }

    return OrdersException(
      'Request failed${e.response?.statusCode != null ? ' (${e.response!.statusCode})' : ''}. Please try again.',
    );
  }
}
