

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CartData {
  static const String boxName = "cartBox";

  static final ValueNotifier<List<Map<String, dynamic>>> cartNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static Future<void> init() async {
    await Hive.openBox(boxName);
  }

  static Future<void> refreshCartNotifier() async {
    final items = await getCartItems();
    cartNotifier.value = items;
  }

  static Future<void> addToCart(Map<String, dynamic> item) async {
    var box = Hive.box(boxName);

    final itemWithQty = Map<String, dynamic>.from(item);

    if (!itemWithQty.containsKey('quantity') || itemWithQty['quantity'] == null) {
      itemWithQty['quantity'] = 1;
    }

    final existingIndex = _findExistingItemIndex(box, itemWithQty);

    if (existingIndex != -1) {
      final existingItem = Map<String, dynamic>.from(box.getAt(existingIndex) ?? {});
      existingItem['quantity'] = (existingItem['quantity'] ?? 1) + 1;
      await box.putAt(existingIndex, existingItem);
    } else {
      await box.add(itemWithQty);
    }

    await refreshCartNotifier();
  }

  static int _findExistingItemIndex(Box box, Map<String, dynamic> newItem) {
    for (int i = 0; i < box.length; i++) {
      final existing = box.getAt(i);
      if (existing != null &&
          existing['id'] == newItem['id'] &&
          existing['size'] == newItem['size']) {
        return i;
      }
    }
    return -1;
  }

  static Future<List<Map<String, dynamic>>> getCartItems() async {
    var box = Hive.box(boxName);
    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> updateQuantity(int index, int newQuantity) async {
    var box = Hive.box(boxName);

    if (index < 0 || index >= box.length) return;

    final item = Map<String, dynamic>.from(box.getAt(index) ?? {});
    item['quantity'] = newQuantity;

    await box.putAt(index, item);
    await refreshCartNotifier();
  }

  static Future<void> removeFromCart(int index) async {
    var box = Hive.box(boxName);
    if (index >= 0 && index < box.length) {
      await box.deleteAt(index);
      await refreshCartNotifier();
    }
  }

  static Future<void> clearCart() async {
    var box = Hive.box(boxName);
    await box.clear();
    await refreshCartNotifier();
  }

  static Future<int> getCartCount() async {
    var box = Hive.box(boxName);
    return box.length;
  }
}