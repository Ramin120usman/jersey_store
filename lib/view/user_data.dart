// import 'package:crypto/crypto.dart';
// import 'package:halamadrid/view/Shared_data.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'dart:convert';

// class UserData {
//   static const String sessionBox = "sessionBox";

//   static String _hashPassword(String password) {
//     final bytes = utf8.encode(password);
//     return sha256.convert(bytes).toString();
//   }


//   static Future<RegisterResult> registerUser({
//     required String name,
//     required String email,
//     required String password,
//     String phone = "",
//   }) async {
//     final normalised = email.toLowerCase().trim();
//     final exists = await SharedDataService.userExists(normalised);
//     if (exists) return RegisterResult.alreadyExists;

//     await SharedDataService.registerUser(
//       name: name,
//       email: normalised,
//       passwordHash: _hashPassword(password),
//       phone: phone,
//     );

//     final session = await Hive.openBox(sessionBox);
//     await session.put("currentEmail", normalised);
//     return RegisterResult.success;
//   }


//   static Future<LoginResult> validateLogin({
//     required String email,
//     required String password,
//   }) async {
//     final normalised = email.toLowerCase().trim();
//     final user = await SharedDataService.getUser(normalised);

//     if (user == null) return LoginResult.noAccount;

//     if (user["blocked"] == true) return LoginResult.blocked;

//     if (user["passwordHash"] != _hashPassword(password)) {
//       return LoginResult.wrongPassword;
//     }

//     final session = await Hive.openBox(sessionBox);
//     await session.put("currentEmail", normalised);
//     return LoginResult.success;
//   }


//   static Future<bool> isLoggedIn() async {
//     final session = await Hive.openBox(sessionBox);
//     final email = session.get("currentEmail", defaultValue: "").toString();
//     return email.isNotEmpty;
//   }

//   static Future<String?> currentEmail() async {
//     final session = await Hive.openBox(sessionBox);
//     final email = session.get("currentEmail", defaultValue: "").toString();
//     return email.isEmpty ? null : email;
//   }

//   static Future<Map<String, String>> getAllData() async {
//     final email = await currentEmail();
//     if (email == null) return {"name": "User", "email": "", "phone": "", "joinedDate": ""};
//     final user = await SharedDataService.getUser(email);
//     if (user == null) return {"name": "User", "email": email, "phone": "", "joinedDate": ""};
//     return {
//       "name": user["name"]?.toString() ?? "User",
//       "email": user["email"]?.toString() ?? email,
//       "phone": user["phone"]?.toString() ?? "",
//       "joinedDate": user["joinedDate"]?.toString() ?? "",
//     };
//   }

//   static Future<bool> accountExists() async {
//     final email = await currentEmail();
//     if (email == null) return false;
//     return SharedDataService.userExists(email);
//   }

//   static Future<void> update(String key, String value) async {
//     if (key == "password" || key == "passwordHash") return;
//     final email = await currentEmail();
//     if (email == null) return;
//     final user = await SharedDataService.getUser(email);
//     if (user == null) return;
//     user[key] = value;
//     final box = await Hive.openBox(SharedDataService.usersBox);
//     await box.put(email, user);
//   }

//   static Future<void> updatePassword(String newPassword) async {
//     final email = await currentEmail();
//     if (email == null) return;
//     final user = await SharedDataService.getUser(email);
//     if (user == null) return;
//     user["passwordHash"] = _hashPassword(newPassword);
//     final box = await Hive.openBox(SharedDataService.usersBox);
//     await box.put(email, user);
//   }

//   static Future<void> logout() async {
//     final session = await Hive.openBox(sessionBox);
//     await session.delete("currentEmail");
//   }

//   static Future<void> clearAll() async {
//     final session = await Hive.openBox(sessionBox);
//     await session.clear();
//   }
// }

// enum LoginResult { success, noAccount, wrongCredentials, wrongPassword, blocked }
// enum RegisterResult { success, alreadyExists }


import 'package:crypto/crypto.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

class UserData {
  static const String sessionBox = "sessionBox";

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  static Future<RegisterResult> registerUser({
    required String name,
    required String email,
    required String password,
    String phone = "",
  }) async {
    final normalised = email.toLowerCase().trim();
    final exists = await SharedDataService.userExists(normalised);
    if (exists) return RegisterResult.alreadyExists;

    await SharedDataService.registerUser(
      name: name,
      email: normalised,
      passwordHash: _hashPassword(password),
      phone: phone,
    );

    final session = await Hive.openBox(sessionBox);
    await session.put("currentEmail", normalised);
    return RegisterResult.success;
  }

  static Future<LoginResult> validateLogin({
    required String email,
    required String password,
  }) async {
    final normalised = email.toLowerCase().trim();
    final user = await SharedDataService.getUser(normalised);

    if (user == null) return LoginResult.noAccount;

    if (user["blocked"] == true) return LoginResult.blocked;

    if (user["passwordHash"] != _hashPassword(password)) {
      return LoginResult.wrongPassword;
    }

    final session = await Hive.openBox(sessionBox);
    await session.put("currentEmail", normalised);
    return LoginResult.success;
  }

  static Future<bool> isLoggedIn() async {
    final session = await Hive.openBox(sessionBox);
    final email = session.get("currentEmail", defaultValue: "").toString();
    return email.isNotEmpty;
  }

  static Future<String?> currentEmail() async {
    final session = await Hive.openBox(sessionBox);
    final email = session.get("currentEmail", defaultValue: "").toString();
    return email.isEmpty ? null : email;
  }

  static Future<Map<String, String>> getAllData() async {
    final email = await currentEmail();
    if (email == null) return {"name": "User", "email": "", "phone": "", "joinedDate": "", "avatarUrl": ""};
    final user = await SharedDataService.getUser(email);
    if (user == null) return {"name": "User", "email": email, "phone": "", "joinedDate": "", "avatarUrl": ""};
    return {
      "name": user["name"]?.toString() ?? "User",
      "email": user["email"]?.toString() ?? email,
      "phone": user["phone"]?.toString() ?? "",
      "joinedDate": user["joinedDate"]?.toString() ?? "",
      "avatarUrl": user["avatarUrl"]?.toString() ?? "",
    };
  }

  static Future<bool> accountExists() async {
    final email = await currentEmail();
    if (email == null) return false;
    return SharedDataService.userExists(email);
  }

  static Future<void> update(String key, String value) async {
    if (key == "password" || key == "passwordHash") return;
    final email = await currentEmail();
    if (email == null) return;
    final user = await SharedDataService.getUser(email);
    if (user == null) return;
    user[key] = value;
    final box = await Hive.openBox(SharedDataService.usersBox);
    await box.put(email, user);
  }

  // ── Avatar ──────────────────────────────────────────────────────────────────

  static Future<void> saveAvatarUrl(String url) async {
    await update("avatarUrl", url);
  }

  static Future<String?> getAvatarUrl() async {
    final email = await currentEmail();
    if (email == null) return null;
    final user = await SharedDataService.getUser(email);
    if (user == null) return null;
    final url = user["avatarUrl"]?.toString() ?? "";
    return url.isEmpty ? null : url;
  }

  // ────────────────────────────────────────────────────────────────────────────

  static Future<void> updatePassword(String newPassword) async {
    final email = await currentEmail();
    if (email == null) return;
    final user = await SharedDataService.getUser(email);
    if (user == null) return;
    user["passwordHash"] = _hashPassword(newPassword);
    final box = await Hive.openBox(SharedDataService.usersBox);
    await box.put(email, user);
  }

  static Future<void> logout() async {
    final session = await Hive.openBox(sessionBox);
    await session.delete("currentEmail");
  }

  static Future<void> clearAll() async {
    final session = await Hive.openBox(sessionBox);
    await session.clear();
  }
}

enum LoginResult { success, noAccount, wrongCredentials, wrongPassword, blocked }
enum RegisterResult { success, alreadyExists }