import 'wishlist_data.dart';

class WishlistViewModel {
  List<Map<String, dynamic>> get items => WishlistData.items;

  void addItem(Map<String, dynamic> item) {
    WishlistData.items.add(item);
  }

  void removeItem(int index) {
    WishlistData.items.removeAt(index);
  }

  bool isInWishlist(Map<String, dynamic> item) {
    return WishlistData.items.any((e) => e["title"] == item["title"]);
  }

  bool get isEmpty => WishlistData.items.isEmpty;
}