import 'package:flutter/material.dart';

class PackingItem {
  PackingItem({required this.id, required this.name, this.isChecked = false});

  final String id;
  final String name;
  bool isChecked;
}

class PackingCategory {
  PackingCategory({
    required this.id,
    required this.name,
    required this.icon,
    List<PackingItem> items = const [],
  }) : items = List.of(items);

  final String id;
  final String name;
  final IconData icon;
  final List<PackingItem> items;

  int get packedCount => items.where((item) => item.isChecked).length;

  double get progress => items.isEmpty ? 0 : packedCount / items.length;
}

class PackingData extends ChangeNotifier {
  final List<PackingCategory> _categories = [];
  int _nextId = 0;

  PackingData() {
    _seedCategory('Documents', Icons.badge, [
      'Passport / ID card',
      'Boarding pass',
      'Travel insurance',
      'Hotel booking',
      'Cash & cards',
    ]);
    _seedCategory('Clothing', Icons.checkroom, [
      'T-shirts',
      'Underwear & socks',
      'Pants / shorts',
      'Jacket or hoodie',
      'Comfortable shoes',
      'Sleepwear',
    ]);
    _seedCategory('Toiletries', Icons.soap, [
      'Toothbrush & toothpaste',
      'Deodorant',
      'Shampoo & conditioner',
      'Sunscreen',
      'Medications',
    ]);
    _seedCategory('Electronics', Icons.power, [
      'Phone charger',
      'Power bank',
      'Headphones',
      'Travel adapter',
      'Camera',
    ]);
  }

  List<PackingCategory> get categories => List.unmodifiable(_categories);

  int get totalItems =>
      _categories.fold(0, (sum, category) => sum + category.items.length);

  int get totalPacked =>
      _categories.fold(0, (sum, category) => sum + category.packedCount);

  double get overallProgress => totalItems == 0 ? 0 : totalPacked / totalItems;

  PackingCategory? categoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  void addCategory(String name, IconData icon) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _categories.add(
      PackingCategory(id: _newId('cat'), name: trimmed, icon: icon),
    );
    notifyListeners();
  }

  void removeCategory(String categoryId) {
    _categories.removeWhere((category) => category.id == categoryId);
    notifyListeners();
  }

  void addItem(String categoryId, String name) {
    final category = categoryById(categoryId);
    final trimmed = name.trim();
    if (category == null || trimmed.isEmpty) return;
    category.items.add(PackingItem(id: _newId('item'), name: trimmed));
    notifyListeners();
  }

  void removeItem(String categoryId, String itemId) {
    final category = categoryById(categoryId);
    if (category == null) return;
    category.items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void toggleItem(String categoryId, String itemId) {
    final category = categoryById(categoryId);
    if (category == null) return;
    for (final item in category.items) {
      if (item.id == itemId) {
        item.isChecked = !item.isChecked;
        break;
      }
    }
    notifyListeners();
  }

  void _seedCategory(String name, IconData icon, List<String> itemNames) {
    _categories.add(
      PackingCategory(
        id: _newId('cat'),
        name: name,
        icon: icon,
        items: [
          for (final itemName in itemNames)
            PackingItem(id: _newId('item'), name: itemName),
        ],
      ),
    );
  }

  String _newId(String prefix) => '$prefix-${_nextId++}';
}
