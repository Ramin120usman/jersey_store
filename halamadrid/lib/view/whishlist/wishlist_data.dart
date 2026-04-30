class WishlistData {
  static List<Map<String, dynamic>> items = [];

  static Future<bool> isInWishlist(Map<String, dynamic> item) async {
    return items.any((e) => e["title"] == item["title"]);
  }

  static Future<void> addToWishlist(Map<String, dynamic> item) async {
    if (!items.any((e) => e["title"] == item["title"])) {
      items.add(item);
    }
  }

  static Future<void> removeFromWishlist(Map<String, dynamic> item) async {
    items.removeWhere((e) => e["title"] == item["title"]);
  }
}