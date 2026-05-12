import 'package:hive_flutter/hive_flutter.dart';

class SharedDataService {
  static const String usersBox     = "usersBox";
  static const String productsBox  = "productsBox";
  static const String customersBox = "customersBox";


  static Future<void> registerUser({
    required String name,
    required String email,
    required String passwordHash,
    String phone = "",
  }) async {
    final box = await Hive.openBox(usersBox);
    final key = email.toLowerCase().trim();
    await box.put(key, {
      "name"        : name,
      "email"       : key,
      "passwordHash": passwordHash,
      "phone"       : phone,
      "joinedDate"  : DateTime.now().toIso8601String(),
      "blocked"     : false,
    });
    await upsertCustomer(name: name, email: key, phone: phone);
  }

  static Future<Map<String, dynamic>?> getUser(String email) async {
    final box = await Hive.openBox(usersBox);
    final raw = box.get(email.toLowerCase().trim());
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw);
  }

  static Future<bool> userExists(String email) async {
    final box = await Hive.openBox(usersBox);
    return box.containsKey(email.toLowerCase().trim());
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final box = await Hive.openBox(usersBox);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }


  static Future<void> upsertCustomer({
    required String name,
    required String email,
    String phone = "",
    double extraSpend = 0,
  }) async {
    final box = await Hive.openBox(customersBox);
    final key = email.toLowerCase().trim();
    final existing = box.get(key);

    if (existing == null) {
      await box.put(key, {
        "name"      : name,
        "email"     : key,
        "phone"     : phone,
        "orders"    : extraSpend > 0 ? 1 : 0,
        "totalSpent": extraSpend,
        "joinedDate": DateTime.now().toIso8601String(),
        "status"    : "Active",
        "blocked"   : false,
      });
    } else {
      final updated = Map<String, dynamic>.from(existing);

      if (extraSpend > 0) {
        updated["orders"]     = (updated["orders"] ?? 0) + 1;
        updated["totalSpent"] =
            ((updated["totalSpent"] ?? 0.0) as num) + extraSpend;

        if (updated["blocked"] != true) {
          updated["status"] =
              (updated["totalSpent"] as num) > 20000 ? "VIP" : "Active";
        }
      }

      updated["name"] = name;
      if (phone.isNotEmpty) updated["phone"] = phone;

      await box.put(key, updated);
    }
  }

  static Future<List<Map<String, dynamic>>> getAllCustomers() async {
    final box = await Hive.openBox(customersBox);

    final Map<String, Map<String, dynamic>> seen = {};
    for (final raw in box.values) {
      final c     = Map<String, dynamic>.from(raw);
      final email = c["email"]?.toString().toLowerCase().trim() ?? "";
      if (email.isEmpty) continue;

      if (!seen.containsKey(email)) {
        seen[email] = c;
      } else {
        final existingOrders = (seen[email]!["orders"] as num?)?.toInt() ?? 0;
        final thisOrders     = (c["orders"] as num?)?.toInt() ?? 0;
        if (thisOrders > existingOrders) {
          seen[email] = c;
        }
      }
    }

    return seen.values.toList();
  }

  static Future<void> deduplicateCustomers() async {
    final box = await Hive.openBox(customersBox);

    final Map<String, Map<String, dynamic>> best = {};
    for (final raw in box.values) {
      final c     = Map<String, dynamic>.from(raw);
      final email = c["email"]?.toString().toLowerCase().trim() ?? "";
      if (email.isEmpty) continue;
      if (!best.containsKey(email)) {
        best[email] = c;
      } else {
        final existingOrders = (best[email]!["orders"] as num?)?.toInt() ?? 0;
        final thisOrders     = (c["orders"] as num?)?.toInt() ?? 0;
        if (thisOrders > existingOrders) best[email] = c;
      }
    }

    await box.clear();
    for (final entry in best.entries) {
      await box.put(entry.key, entry.value);
    }
  }


  static Future<void> blockUser(String email) async {
    final key = email.toLowerCase().trim();

    final usBox = await Hive.openBox(usersBox);
    final user = usBox.get(key);
    if (user != null) {
      final u = Map<String, dynamic>.from(user);
      u["blocked"] = true;
      await usBox.put(key, u);
    }

    final cusBox = await Hive.openBox(customersBox);
    final customer = cusBox.get(key);
    if (customer != null) {
      final c = Map<String, dynamic>.from(customer);
      c["blocked"] = true;
      c["status"]  = "Blocked";
      await cusBox.put(key, c);
    }
  }

  static Future<void> unblockUser(String email) async {
    final key = email.toLowerCase().trim();

    final usBox = await Hive.openBox(usersBox);
    final user = usBox.get(key);
    if (user != null) {
      final u = Map<String, dynamic>.from(user);
      u["blocked"] = false;
      await usBox.put(key, u);
    }

    final cusBox = await Hive.openBox(customersBox);
    final customer = cusBox.get(key);
    if (customer != null) {
      final c = Map<String, dynamic>.from(customer);
      c["blocked"] = false;
      final spent  = (c["totalSpent"] as num?)?.toDouble() ?? 0;
      c["status"]  = spent > 20000 ? "VIP" : "Active";
      await cusBox.put(key, c);
    }
  }

  static Future<bool> isUserBlocked(String email) async {
    final box  = await Hive.openBox(usersBox);
    final user = box.get(email.toLowerCase().trim());
    if (user == null) return false;
    return Map<String, dynamic>.from(user)["blocked"] == true;
  }


  static Future<void> seedProductsIfEmpty() async {
  final box = await Hive.openBox(productsBox);

  if (box.isNotEmpty) return;

  final defaults = [
    {
      "id": "p1",
      "title": "Real Madrid Home Jersey 2024",
      "price": "2500",
      "oldPrice": "3000",
      "desc":
          "Official Real Madrid home jersey with moisture-wicking fabric.",
      "image": "assets/images/jersey.webp",
      "stock": 45,
      "status": "Active",
    },
    {
      "id": "p2",
      "title": "Real Madrid Away Jersey 2024",
      "price": "2300",
      "oldPrice": "2800",
      "desc":
          "Sleek away kit for Real Madrid fans with breathable material.",
      "image": "assets/images/away.webp",
      "stock": 32,
      "status": "Active",
    },
    {
      "id": "p3",
      "title": "Real Madrid Third Jersey 2024",
      "price": "2200",
      "oldPrice": "2600",
      "desc":
          "Third-kit jersey with authentic club crest and premium fabric.",
      "image": "assets/images/third.webp",
      "stock": 28,
      "status": "Active",
    },
    {
      "id": "p4",
      "title": "Real Madrid Classic White",
      "price": "3000",
      "oldPrice": "3500",
      "desc":
          "Classic all-white Real Madrid jersey, a timeless collector's piece.",
      "image": "assets/images/classic.webp",
      "stock": 15,
      "status": "Active",
    },
  ];

  for (final p in defaults) {
    await box.put(p["id"], p);
  }
}

  static Future<void> resetProductsToDefaults() async {
    final box = await Hive.openBox(productsBox);
    await box.clear();
    await seedProductsIfEmpty();
  }

  static Future<List<Map<String, dynamic>>> getAllProducts() async {
    await seedProductsIfEmpty();
    final box = await Hive.openBox(productsBox);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> getActiveProducts() async {
    final all = await getAllProducts();
    return all.where((p) => (p["status"] ?? "Active") == "Active").toList();
  }

  static Future<void> addProduct(Map<String, dynamic> product) async {
    final box = await Hive.openBox(productsBox);
    final id  = "p_${DateTime.now().millisecondsSinceEpoch}";
    product["id"]     = id;
    product["status"] = product["status"] ?? "Active";
    await box.put(id, product);
  }

  static Future<void> updateProduct(String id, Map<String, dynamic> updated) async {
    final box = await Hive.openBox(productsBox);
    await box.put(id, updated);
  }

  static Future<void> deleteProduct(String id) async {
    final box = await Hive.openBox(productsBox);
    await box.delete(id);
  }


  static Future<Map<int, double>> getRevenueByDay(int year, int month) async {
    final box = await Hive.openBox("ordersBox");
    final Map<int, double> result = {};
    for (final raw in box.values) {
      final order   = Map<String, dynamic>.from(raw);
      final dateStr = order["date"]?.toString() ?? "";
      if (dateStr.isEmpty) continue;
      try {
        final date = DateTime.parse(
            dateStr.length == 16 ? "$dateStr:00" : dateStr);
        if (date.year == year && date.month == month) {
          final amount =
              (num.tryParse(order["total"]?.toString() ?? "0") ?? 0).toDouble();
          result[date.day] = (result[date.day] ?? 0) + amount;
        }
      } catch (_) {}
    }
    return result;
  }

  static Future<Map<int, double>> getRevenueByMonth(int year) async {
    final box = await Hive.openBox("ordersBox");
    final Map<int, double> result = {};
    for (final raw in box.values) {
      final order   = Map<String, dynamic>.from(raw);
      final dateStr = order["date"]?.toString() ?? "";
      if (dateStr.isEmpty) continue;
      try {
        final date = DateTime.parse(
            dateStr.length == 16 ? "$dateStr:00" : dateStr);
        if (date.year == year) {
          final amount =
              (num.tryParse(order["total"]?.toString() ?? "0") ?? 0).toDouble();
          result[date.month] = (result[date.month] ?? 0) + amount;
        }
      } catch (_) {}
    }
    return result;
  }

  static Future<double> getRevenueForDate(int year, int month, int day) async {
    final byDay = await getRevenueByDay(year, month);
    return byDay[day] ?? 0;
  }

  static Future<Map<String, int>> getTrendingProducts(int year, int month) async {
    final box = await Hive.openBox("ordersBox");
    final Map<String, int> counts = {};
    for (final raw in box.values) {
      final order   = Map<String, dynamic>.from(raw);
      final dateStr = order["date"]?.toString() ?? "";
      if (dateStr.isEmpty) continue;
      try {
        final date = DateTime.parse(
            dateStr.length == 16 ? "$dateStr:00" : dateStr);
        if (date.year == year && date.month == month) {
          final items = order["items"];
          if (items is List) {
            for (final item in items) {
              final m     = Map<String, dynamic>.from(item);
              final title = m["title"]?.toString() ?? "Unknown";
              final qty   = (m["quantity"] as num?)?.toInt() ?? 1;
              counts[title] = (counts[title] ?? 0) + qty;
            }
          }
        }
      } catch (_) {}
    }
    return counts;
  }

  static Future<Map<String, int>> getTrendingProductsForYear(int year) async {
    final box = await Hive.openBox("ordersBox");
    final Map<String, int> counts = {};
    for (final raw in box.values) {
      final order   = Map<String, dynamic>.from(raw);
      final dateStr = order["date"]?.toString() ?? "";
      if (dateStr.isEmpty) continue;
      try {
        final date = DateTime.parse(
            dateStr.length == 16 ? "$dateStr:00" : dateStr);
        if (date.year == year) {
          final items = order["items"];
          if (items is List) {
            for (final item in items) {
              final m     = Map<String, dynamic>.from(item);
              final title = m["title"]?.toString() ?? "Unknown";
              final qty   = (m["quantity"] as num?)?.toInt() ?? 1;
              counts[title] = (counts[title] ?? 0) + qty;
            }
          }
        }
      } catch (_) {}
    }
    return counts;
  }
}