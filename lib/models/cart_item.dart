// lib/models/cart_item.dart
import 'menu_item.dart';

class CartItem {
  final MenuItem menuItem;
  int quantity;

  CartItem({required this.menuItem, this.quantity = 1});

  double get totalPrice => menuItem.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
    );
  }
}

// lib/models/order.dart
enum OrderStatus {
  placed,
  confirmed,
  preparing,
  ready,
  delivered,
  rejected,
}

enum PaymentMethod {
  cashOnDelivery,
  onlinePayment,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.rejected:
        return 'Rejected';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.placed:
        return 'Your order has been placed successfully';
      case OrderStatus.confirmed:
        return 'Restaurant has confirmed your order';
      case OrderStatus.preparing:
        return 'Chef is preparing your food';
      case OrderStatus.ready:
        return 'Your order is ready!';
      case OrderStatus.delivered:
        return 'Order delivered. Enjoy your meal!';
      case OrderStatus.rejected:
        return 'Order was rejected by the restaurant';
    }
  }

  String get emoji {
    switch (this) {
      case OrderStatus.placed:
        return '📋';
      case OrderStatus.confirmed:
        return '✅';
      case OrderStatus.preparing:
        return '👨‍🍳';
      case OrderStatus.ready:
        return '🔔';
      case OrderStatus.delivered:
        return '🎉';
      case OrderStatus.rejected:
        return '❌';
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.confirmed:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.ready:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.rejected:
        return -1;
    }
  }
}

class Order {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double total;
  final String address;
  final PaymentMethod paymentMethod;
  OrderStatus status;
  final DateTime createdAt;
  final String? specialInstructions;

  Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.total,
    required this.address,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.specialInstructions,
  });

  String get orderNumber => '#${id.substring(0, 6).toUpperCase()}';

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}
