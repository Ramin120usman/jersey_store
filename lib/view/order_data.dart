import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/Shared_data.dart';

class OrderData {
  static const String boxName = "ordersBox";

  static Future<void> addOrder(Map<String, dynamic> order) async {
    final box = Hive.box(boxName);

    final orderWithId = Map<String, dynamic>.from(order);

    orderWithId['orderId'] =
        orderWithId['orderId'] ?? "RM${DateTime.now().millisecondsSinceEpoch}";

    orderWithId['date'] =
        orderWithId['date'] ?? DateTime.now().toIso8601String();

    orderWithId['status'] = orderWithId['status'] ?? "Order Placed";

    await box.add(orderWithId);

    final name  = orderWithId["customerName"]?.toString() ?? "Customer";
    final email = orderWithId["email"]?.toString() ?? ""; 
    final phone = orderWithId["phone"]?.toString() ?? "";
    final total = (num.tryParse(orderWithId["total"]?.toString() ?? "0") ?? 0).toDouble();

    if (email.isNotEmpty) {
      await SharedDataService.upsertCustomer(
        name: name,
        email: email,
        phone: phone,
        extraSpend: total,
      );
    }
  }

  static Future<List<Map<String, dynamic>>> getAllOrders() async {
    final box = Hive.box(boxName);

    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
        .reversed
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getUserOrders(String email) async {
    if (email.isEmpty) return [];

    final allOrders = await getAllOrders();

    return allOrders.where((order) {
      final orderEmail = (order['email'] ?? '').toString().trim().toLowerCase();
      return orderEmail == email.trim().toLowerCase();
    }).toList();
  }

  static Future<void> updateOrderStatus(
    String orderId,
    String newStatus,
  ) async {
    final box = Hive.box(boxName);

    for (int i = 0; i < box.length; i++) {
      final order = Map<String, dynamic>.from(box.getAt(i) ?? {});

      if (order["orderId"] == orderId) {
        order["status"] = newStatus;
        await box.putAt(i, order);
        return;
      }
    }
  }

  static Future<void> cancelOrder(String orderId) async {
    final box = Hive.box(boxName);

    for (int i = 0; i < box.length; i++) {
      final order = Map<String, dynamic>.from(box.getAt(i) ?? {});

      if (order["orderId"] == orderId) {
        order["status"] = "Cancelled";
        await box.putAt(i, order);
        return;
      }
    }
  }

  static Future<void> clearAllOrders() async {
    final box = Hive.box(boxName);
    await box.clear();
  }

  static Future<int> getTotalOrders() async {
    final box = Hive.box(boxName);
    return box.length;
  }

  static Future<double> getTotalRevenue() async {
    final orders = await getAllOrders();
    return orders.fold<double>(0.0, (sum, order) {
      return sum +
          (num.tryParse(order["total"]?.toString() ?? "0") ?? 0).toDouble();
    });
  }

  static Future<int> getTotalProductsSold() async {
    final orders = await getAllOrders();
    int count = 0;
    for (final order in orders) {
      final items = order["items"];
      if (items is List) {
        for (final item in items) {
          final m = Map<String, dynamic>.from(item);
          count += (m["quantity"] as num?)?.toInt() ?? 1;
        }
      }
    }
    return count;
  }
}