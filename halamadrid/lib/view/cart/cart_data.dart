import 'package:hive_flutter/hive_flutter.dart';

class CartData {
  static const String boxName = "cartBox";

  static Future<void> addToCart(Map<String, dynamic> item) async {
    var box = await Hive.openBox(boxName);

    final itemWithQty = Map<String, dynamic>.from(item);
    if (!itemWithQty.containsKey('quantity') || itemWithQty['quantity'] == null) {
      itemWithQty['quantity'] = 1;
    }

    await box.add(itemWithQty);
  }

  static Future<List<Map<String, dynamic>>> getCartItems() async {
    var box = await Hive.openBox(boxName);
    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> updateQuantity(int index, int newQuantity) async {
    var box = await Hive.openBox(boxName);
    
    if (index < 0 || index >= box.length) return;

    final item = Map<String, dynamic>.from(box.getAt(index) ?? {});
    item['quantity'] = newQuantity;

    await box.putAt(index, item);
  }

  static Future<void> removeFromCart(int index) async {
    var box = await Hive.openBox(boxName);
    if (index >= 0 && index < box.length) {
      await box.deleteAt(index);
    }
  }

  static Future<void> clearCart() async {
    var box = await Hive.openBox(boxName);
    await box.clear();
  }

  static Future<int> getCartCount() async {
    var box = await Hive.openBox(boxName);
    return box.length;
  }
}