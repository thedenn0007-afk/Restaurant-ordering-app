import 'package:flutter/foundation.dart';
import 'dart:async';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

// Inline order models to avoid import complexity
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
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.rejected:
        return 'Rejected';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.placed:
        return 'Waiting for restaurant to confirm';
      case OrderStatus.confirmed:
        return 'Restaurant confirmed your order';
      case OrderStatus.preparing:
        return 'Chef is cooking your food';
      case OrderStatus.ready:
        return 'Your order is ready for pickup!';
      case OrderStatus.delivered:
        return 'Order delivered. Enjoy! 🎉';
      case OrderStatus.rejected:
        return 'Restaurant rejected the order';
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
  String customerName;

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
    this.customerName = 'Customer',
  });

  String get orderNumber => '#${id.substring(0, 6).toUpperCase()}';

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}

class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = [];
  bool _isOwnerMode = false;
  Timer? _autoProgressTimer;

  List<Order> get orders => List.unmodifiable(_orders);

  List<Order> get activeOrders => _orders
      .where((o) =>
          o.status != OrderStatus.delivered &&
          o.status != OrderStatus.rejected)
      .toList();

  List<Order> get ownerPendingOrders =>
      _orders.where((o) => o.status == OrderStatus.placed).toList();

  List<Order> get ownerActiveOrders => _orders
      .where((o) =>
          o.status == OrderStatus.confirmed ||
          o.status == OrderStatus.preparing ||
          o.status == OrderStatus.ready)
      .toList();

  List<Order> get ownerCompletedOrders => _orders
      .where((o) =>
          o.status == OrderStatus.delivered ||
          o.status == OrderStatus.rejected)
      .toList();

  bool get isOwnerMode => _isOwnerMode;

  Order? get latestOrder => _orders.isNotEmpty ? _orders.last : null;

  void toggleOwnerMode() {
    _isOwnerMode = !_isOwnerMode;
    notifyListeners();
  }

  Order placeOrder({
    required List<CartItem> items,
    required double subtotal,
    required double tax,
    required double deliveryFee,
    required double total,
    required String address,
    required PaymentMethod paymentMethod,
    String? specialInstructions,
    String customerName = 'You',
  }) {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: List.from(items),
      subtotal: subtotal,
      tax: tax,
      deliveryFee: deliveryFee,
      total: total,
      address: address,
      paymentMethod: paymentMethod,
      status: OrderStatus.placed,
      createdAt: DateTime.now(),
      specialInstructions: specialInstructions,
      customerName: customerName,
    );
    _orders.add(order);
    notifyListeners();

    // Add demo orders for owner mode if first order
    if (_orders.length == 1) {
      _addDemoOrders();
    }

    return order;
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orders[idx].status = newStatus;
    notifyListeners();
  }

  void acceptOrder(String orderId) {
    updateOrderStatus(orderId, OrderStatus.confirmed);
    // Auto progress after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      final order = _orders.firstWhere(
        (o) => o.id == orderId,
        orElse: () => _orders.first,
      );
      if (order.status == OrderStatus.confirmed) {
        updateOrderStatus(orderId, OrderStatus.preparing);
      }
    });
  }

  void rejectOrder(String orderId) {
    updateOrderStatus(orderId, OrderStatus.rejected);
  }

  void setReady(String orderId) {
    updateOrderStatus(orderId, OrderStatus.ready);
  }

  void setPreparing(String orderId) {
    updateOrderStatus(orderId, OrderStatus.preparing);
  }

  void _addDemoOrders() {
    // Simulated incoming orders for owner mode
    final demoItems = [
      CartItem(
        menuItem: const MenuItem(
          id: 'demo_1',
          name: 'Dal Makhani Supreme',
          description: '',
          price: 329,
          categoryId: 'cat_main',
          image: '',
          isVeg: true,
          isBestseller: true,
          isSpicy: false,
          rating: 4.9,
          reviewCount: 834,
          prepTime: '25 min',
          calories: 450,
          tags: [],
        ),
        quantity: 2,
      ),
      CartItem(
        menuItem: const MenuItem(
          id: 'demo_2',
          name: 'Watermelon Mint Cooler',
          description: '',
          price: 179,
          categoryId: 'cat_drinks',
          image: '',
          isVeg: true,
          isBestseller: true,
          isSpicy: false,
          rating: 4.8,
          reviewCount: 445,
          prepTime: '3 min',
          calories: 85,
          tags: [],
        ),
        quantity: 2,
      ),
    ];

    _orders.insert(
      0,
      Order(
        id: 'DEMO01${DateTime.now().millisecondsSinceEpoch}',
        items: demoItems,
        subtotal: 1016,
        tax: 50.8,
        deliveryFee: 49,
        total: 1115.8,
        address: '45, HSR Layout, Sector 2, Bengaluru',
        paymentMethod: PaymentMethod.onlinePayment,
        status: OrderStatus.placed,
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
        customerName: 'Priya S.',
        specialInstructions: 'Less spicy please',
      ),
    );

    _orders.insert(
      0,
      Order(
        id: 'DEMO02${DateTime.now().millisecondsSinceEpoch}',
        items: [
          CartItem(
            menuItem: const MenuItem(
              id: 'demo_3',
              name: 'Ember Truffle Pizza',
              description: '',
              price: 649,
              categoryId: 'cat_pizza',
              image: '',
              isVeg: true,
              isBestseller: true,
              isSpicy: false,
              rating: 4.9,
              reviewCount: 892,
              prepTime: '20 min',
              calories: 820,
              tags: [],
            ),
            quantity: 1,
          ),
          CartItem(
            menuItem: const MenuItem(
              id: 'demo_4',
              name: 'Ember Smash Burger',
              description: '',
              price: 449,
              categoryId: 'cat_burgers',
              image: '',
              isVeg: false,
              isBestseller: true,
              isSpicy: false,
              rating: 4.8,
              reviewCount: 1102,
              prepTime: '15 min',
              calories: 780,
              tags: [],
            ),
            quantity: 1,
          ),
        ],
        subtotal: 1098,
        tax: 54.9,
        deliveryFee: 0,
        total: 1152.9,
        address: '7, Indiranagar 12th Main, Bengaluru',
        paymentMethod: PaymentMethod.cashOnDelivery,
        status: OrderStatus.preparing,
        createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
        customerName: 'Rahul M.',
      ),
    );
  }

  @override
  void dispose() {
    _autoProgressTimer?.cancel();
    super.dispose();
  }
}
