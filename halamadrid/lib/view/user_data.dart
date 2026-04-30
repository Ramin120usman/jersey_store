import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

class UserData {
  static const String boxName = "userBox";

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  static Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    String phone = "",
  }) async {
    var box = await Hive.openBox(boxName);
    await box.put("name", name);
    await box.put("email", email.toLowerCase());
    await box.put("password", _hashPassword(password)); 
    await box.put("phone", phone);
    await box.put("isLoggedIn", true);
    await box.put("joinedDate", DateTime.now().toIso8601String());
  }

  static Future<LoginResult> validateLogin({
    required String email,
    required String password,
  }) async {
    var box = await Hive.openBox(boxName);

    final storedEmail = box.get("email", defaultValue: "").toString();
    final storedPassword = box.get("password", defaultValue: "").toString();

    if (storedEmail.isEmpty) {
      return LoginResult.noAccount;
    }

    if (storedEmail != email.toLowerCase().trim()) {
      return LoginResult.wrongCredentials;
    }

    if (storedPassword != _hashPassword(password)) {
      return LoginResult.wrongPassword;
    }

    await box.put("isLoggedIn", true);
    return LoginResult.success;
  }

  static Future<bool> accountExists() async {
    var box = await Hive.openBox(boxName);
    return box.get("email", defaultValue: "").toString().isNotEmpty;
  }

  static Future<bool> isLoggedIn() async {
    var box = await Hive.openBox(boxName);
    return box.get("isLoggedIn", defaultValue: false);
  }

  static Future<Map<String, String>> getAllData() async {
    var box = await Hive.openBox(boxName);
    return {
      "name": box.get("name", defaultValue: "User").toString(),
      "email": box.get("email", defaultValue: "").toString(),
      "phone": box.get("phone", defaultValue: "").toString(),
      "joinedDate": box.get("joinedDate", defaultValue: "").toString(),
    };
  }

  static Future<void> update(String key, String value) async {
    var box = await Hive.openBox(boxName);
    if (key == "password") return;
    await box.put(key, value);
  }

  static Future<void> updatePassword(String newPassword) async {
    var box = await Hive.openBox(boxName);
    await box.put("password", _hashPassword(newPassword));
  }

  static Future<void> logout() async {
    var box = await Hive.openBox(boxName);
    await box.put("isLoggedIn", false);
  }

  static Future<void> clearAll() async {
    var box = await Hive.openBox(boxName);
    await box.clear();
  }
}

enum LoginResult {
  success,
  noAccount,       
  wrongCredentials, 
  wrongPassword,   
}