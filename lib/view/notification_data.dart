import 'package:hive_flutter/hive_flutter.dart';

class NotificationData {
  static const String boxName = "notificationsBox";


  static Future<void> addNotification({
    required String type,         
    required String title,
    required String body,
    required String orderId,
    required String customerName,
  }) async {
    final box = await Hive.openBox(boxName);
    await box.add({
      "id"           : "notif_${DateTime.now().millisecondsSinceEpoch}",
      "type"         : type,
      "title"        : title,
      "body"         : body,
      "orderId"      : orderId,
      "customerName" : customerName,
      "timestamp"    : DateTime.now().toIso8601String(),
      "isRead"       : false,
    });
  }


  static Future<List<Map<String, dynamic>>> getAllNotifications() async {
    final box = await Hive.openBox(boxName);
    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
        .reversed
        .toList(); 
  }

  static Future<int> getUnreadCount() async {
    final box = await Hive.openBox(boxName);
    return box.values
        .where((e) => Map<String, dynamic>.from(e)["isRead"] == false)
        .length;
  }


  static Future<void> markAllRead() async {
    final box = await Hive.openBox(boxName);
    for (int i = 0; i < box.length; i++) {
      final n = Map<String, dynamic>.from(box.getAt(i) ?? {});
      if (n["isRead"] == false) {
        n["isRead"] = true;
        await box.putAt(i, n);
      }
    }
  }

  static Future<void> markRead(String notifId) async {
    final box = await Hive.openBox(boxName);
    for (int i = 0; i < box.length; i++) {
      final n = Map<String, dynamic>.from(box.getAt(i) ?? {});
      if (n["id"] == notifId) {
        n["isRead"] = true;
        await box.putAt(i, n);
        return;
      }
    }
  }


  static Future<void> clearAll() async {
    final box = await Hive.openBox(boxName);
    await box.clear();
  }
}