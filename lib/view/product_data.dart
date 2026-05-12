import 'package:halamadrid/view/Shared_data.dart';

class ProductData {
  static Future<List<Map<String, dynamic>>> getActiveProducts() async {
    final all = await SharedDataService.getAllProducts();
    return all.where((p) => (p["status"] ?? "Active") == "Active").toList();
  }

  static Future<List<Map<String, dynamic>>> getAllProducts() async {
    return SharedDataService.getAllProducts();
  }
}