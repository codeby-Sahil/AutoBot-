import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String symbol;
  final int qty;
  final OrderSide side;
  final OrderStatus status;

  const OrderModel({
    required this.id,
    required this.symbol,
    required this.qty,
    required this.side,
    required this.status,
  });

  factory OrderModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();

    return OrderModel(
      id: doc.id,
      symbol: (data['symbol'] ?? '').toString(),
      qty: _parseQty(data['qty']),
      side: OrderSideX.fromValue(data['side']),
      status: OrderStatusX.fromValue(data['status']),
    );
  }

  static int _parseQty(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

enum OrderSide { buy, sell }

extension OrderSideX on OrderSide {
  static OrderSide fromValue(Object? value) {
    return value.toString().toUpperCase() == 'SELL'
        ? OrderSide.sell
        : OrderSide.buy;
  }

  String get label => this == OrderSide.buy ? 'BUY' : 'SELL';
}

enum OrderStatus { pending, success, failed }

extension OrderStatusX on OrderStatus {
  static OrderStatus fromValue(Object? value) {
    switch (value.toString().toLowerCase()) {
      case 'success':
      case 'filled':
      case 'completed':
        return OrderStatus.success;
      case 'failed':
      case 'error':
      case 'cancelled':
        return OrderStatus.failed;
      default:
        return OrderStatus.pending;
    }
  }

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.success:
        return 'Success';
      case OrderStatus.failed:
        return 'Failed';
    }
  }
}
