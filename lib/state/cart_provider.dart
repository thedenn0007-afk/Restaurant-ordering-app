import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalItems => _items.values.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int getQuantity(String menuItemId) => _items[menuItemId]?.quantity ?? 0;

  bool hasItem(String menuItemId) => _items.containsKey(menuItemId);

  double get subtotal =>
      _items.values.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.05; // 5% GST

  double get deliveryFee => subtotal > 500 ? 0 : 49;

  double get total => subtotal + tax + deliveryFee;

  void addItem(MenuItem menuItem) {
    if (_items.containsKey(menuItem.id)) {
      _items[menuItem.id]!.quantity++;
    } else {
      _items[menuItem.id] = CartItem(menuItem: menuItem);
    }
    notifyListeners();
  }

  void removeItem(MenuItem menuItem) {
    if (!_items.containsKey(menuItem.id)) return;
    if (_items[menuItem.id]!.quantity > 1) {
      _items[menuItem.id]!.quantity--;
    } else {
      _items.remove(menuItem.id);
    }
    notifyListeners();
  }

  void removeAll(String menuItemId) {
    _items.remove(menuItemId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
