import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/menu_item.dart';

class MenuData {
  static Restaurant? _restaurant;
  static List<MenuCategory> _categories = [];
  static List<MenuItem> _menuItems = [];
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final jsonString = await rootBundle.loadString('assets/data/menu.json');
    final data = json.decode(jsonString) as Map<String, dynamic>;

    _restaurant = Restaurant.fromJson(data['restaurant'] as Map<String, dynamic>);
    _categories = (data['categories'] as List)
        .map((c) => MenuCategory.fromJson(c as Map<String, dynamic>))
        .toList();
    _menuItems = (data['menuItems'] as List)
        .map((m) => MenuItem.fromJson(m as Map<String, dynamic>))
        .toList();
    _loaded = true;
  }

  static Restaurant get restaurant => _restaurant!;
  static List<MenuCategory> get categories => _categories;
  static List<MenuItem> get menuItems => _menuItems;

  static List<MenuItem> getByCategory(String categoryId) {
    if (categoryId == 'cat_all') return _menuItems;
    return _menuItems.where((item) => item.categoryId == categoryId).toList();
  }

  static List<MenuItem> getBestsellers() {
    return _menuItems.where((item) => item.isBestseller).toList();
  }

  static List<MenuItem> search(String query) {
    final q = query.toLowerCase();
    return _menuItems
        .where((item) =>
            item.name.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q))
        .toList();
  }
}
