import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AdminData {
  static final AdminData _instance = AdminData._internal();
  factory AdminData() => _instance;
  AdminData._internal();

  static List<Map<String, dynamic>> orders = [];

  static List<Map<String, dynamic>> customers = [];

  static List<Map<String, dynamic>> products = [];

  static Future<void> addOrder(Map<String, dynamic> order) async {
    orders.insert(0, order); 
    await _saveOrders();
  }

  static Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(orders);
    await prefs.setString('admin_orders', encoded);
  }

  static Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('admin_orders');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      orders = decoded.cast<Map<String, dynamic>>();
    }
  }

  static Future<void> clearAll() async {
    orders.clear();
    customers.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_orders');
  }
}