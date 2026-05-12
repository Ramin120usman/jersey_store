import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomeController {
  final TextEditingController searchController = TextEditingController();

  String selectedSort = "Latest";     
  String selectedColor = "";          
  RangeValues priceRange = const RangeValues(0, 6000);
  String selectedCategory = "All";

  List<Map<String, dynamic>> get allItems {
    final box = Hive.box('productsBox');

    return box.values
        .map((e) {
          final product = Map<String, dynamic>.from(e);

          // Default image fallback
          if (product["image"] == null || product["image"].toString().isEmpty) {
            product["image"] = product["images"]?[0] ?? "assets/images/jersey.webp";
          }

          return product;
        })
        .where((p) => (p['status'] ?? 'Active') == 'Active')
        .toList();
  }

  List<Map<String, dynamic>> getFilteredItems() {
    List<Map<String, dynamic>> items = allItems;

    // Search Filter
    if (searchController.text.isNotEmpty) {
      final query = searchController.text.toLowerCase();
      items = items.where((item) =>
          (item["title"] ?? "").toString().toLowerCase().contains(query)).toList();
    }

    // Price Filter
    items = items.where((item) {
      final price = item["price"] is num
          ? item["price"] as num
          : num.tryParse(item["price"].toString()) ?? 0;
      return price >= priceRange.start && price <= priceRange.end;
    }).toList();

    // ==================== COLOR FILTER (Flexible) ====================
    if (selectedColor.isNotEmpty) {
      items = items.where((item) {
        String categoryValue = "";

        // Try all possible field names that might contain category info
        if (item.containsKey("category")) {
          categoryValue = item["category"].toString();
        } else if (item.containsKey("type")) {
          categoryValue = item["type"].toString();
        } else if (item.containsKey("kitType")) {
          categoryValue = item["kitType"].toString();
        } else if (item.containsKey("jerseyType")) {
          categoryValue = item["jerseyType"].toString();
        } else if (item.containsKey("homeAway")) {
          categoryValue = item["homeAway"].toString();
        } else if (item.containsKey("kit")) {
          categoryValue = item["kit"].toString();
        }

        final cat = categoryValue.toLowerCase().trim();

        if (selectedColor == "White") return cat == "home" || cat == "h";
        if (selectedColor == "Black") return cat == "away" || cat == "a";
        if (selectedColor == "Blue")  return cat == "third" || cat == "t";

        return false;
      }).toList();
    }

    // Release Filter (Latest / Old)
    if (selectedSort == "Old") {
      items = items.where((item) {
        final title = (item["title"] ?? "").toString().toLowerCase();
        return title.contains("classic") ||
               title.contains("old") ||
               title.contains("vintage") ||
               title.contains("retro") ||
               title.contains("tradition") ||
               item["isClassic"] == true;
      }).toList();
    } 
    else if (selectedSort == "Latest") {
      items = items.reversed.toList();   // Most recent first
    }

    return items;
  }

  void dispose() {
    searchController.dispose();
  }
}