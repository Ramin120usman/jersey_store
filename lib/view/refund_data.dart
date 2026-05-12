import 'package:hive_flutter/hive_flutter.dart';

class RefundData {
  static const String boxName = "refundsBox";


  static Future<void> submitRequest({
    required String orderId,
    required String customerName,
    required String email,
    required String reason,
    required String description,
    required String amount,
  }) async {
    final box = await Hive.openBox(boxName);
    await box.add({
      "id"           : "REF_${DateTime.now().millisecondsSinceEpoch}",
      "orderId"      : orderId,
      "customerName" : customerName,
      "email"        : email,
      "reason"       : reason,
      "description"  : description,
      "amount"       : amount,
      "date"         : DateTime.now().toIso8601String(),
      "status"       : "Pending",
    });
  }


  static Future<List<Map<String, dynamic>>> getAllRequests() async {
    final box = await Hive.openBox(boxName);
    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
        .reversed
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getRequestsForUser(
      String email) async {
    final all = await getAllRequests();
    return all
        .where((r) =>
            r["email"]?.toString().toLowerCase() == email.toLowerCase())
        .toList();
  }

  static Future<int> getPendingCount() async {
    final all = await getAllRequests();
    return all.where((r) => r["status"] == "Pending").length;
  }


  static Future<void> updateStatus(String refundId, String newStatus) async {
    final box = await Hive.openBox(boxName);
    for (int i = 0; i < box.length; i++) {
      final r = Map<String, dynamic>.from(box.getAt(i) ?? {});
      if (r["id"] == refundId) {
        r["status"]     = newStatus;
        r["resolvedAt"] = DateTime.now().toIso8601String();
        await box.putAt(i, r);
        return;
      }
    }
  }
}