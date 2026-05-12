
import 'wishlist_data.dart';

class WishlistViewModel {
  List<Map<String, dynamic>> get items => WishlistData.getItemsSync();

  Future<void> addItem(Map<String, dynamic> item) async {
    await WishlistData.addToWishlist(item);
  }

  Future<void> removeItem(int index) async {
    await WishlistData.removeAtIndex(index);
  }

  Future<void> removeByItem(Map<String, dynamic> item) async {
    await WishlistData.removeFromWishlist(item);
  }

  bool isInWishlist(Map<String, dynamic> item) {
    return WishlistData.isInWishlistSync(item);
  }

  bool get isEmpty => WishlistData.getItemsSync().isEmpty;
}