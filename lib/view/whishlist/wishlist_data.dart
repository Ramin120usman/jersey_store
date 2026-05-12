import 'package:hive_flutter/hive_flutter.dart';

class WishlistData {
  static const String boxName = "wishlistBox";

  static bool isInWishlistSync(Map<String, dynamic> item) {
    final box = Hive.box(boxName);
    return box.values.any(
      (e) => Map<String, dynamic>.from(e)["title"] == item["title"],
    );
  }

  static Future<bool> isInWishlist(Map<String, dynamic> item) async {
    final box = await Hive.openBox(boxName);
    return box.values.any(
      (e) => Map<String, dynamic>.from(e)["title"] == item["title"],
    );
  }

  static Future<void> addToWishlist(Map<String, dynamic> item) async {
    final box = await Hive.openBox(boxName);
    final exists = box.values.any(
      (e) => Map<String, dynamic>.from(e)["title"] == item["title"],
    );
    if (!exists) await box.add(item);
  }

  static Future<void> removeFromWishlist(Map<String, dynamic> item) async {
    final box = await Hive.openBox(boxName);
    for (int i = 0; i < box.length; i++) {
      final e = Map<String, dynamic>.from(box.getAt(i) ?? {});
      if (e["title"] == item["title"]) {
        await box.deleteAt(i);
        return;
      }
    }
  }

  static Future<void> removeAtIndex(int index) async {
    final box = await Hive.openBox(boxName);
    if (index >= 0 && index < box.length) await box.deleteAt(index);
  }

  static List<Map<String, dynamic>> getItemsSync() {
    final box = Hive.box(boxName);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> getItems() async {
    final box = await Hive.openBox(boxName);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}