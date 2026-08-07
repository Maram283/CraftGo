import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles all session persistence: user data, roles, and login state.
class SessionService {
  static const _keyUserId = 'session_user_id';
  static const _keyUserName = 'session_user_name';
  static const _keyUserEmail = 'session_user_email';
  static const _keyUserCity = 'session_user_city';
  static const _keyToken = 'auth_token';
  static const _keyRoles = 'session_user_roles'; // NEW: store as JSON

  // ── Save full session after login/signup ──────────────────────────────────
  static Future<void> saveSession({
    required String userId,
    required String name,
    required String email,
    required List<String>
        roles, // changed from String role to List<String> roles
    String city = '',
    String token = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserCity, city);
    if (token.isNotEmpty) await prefs.setString(_keyToken, token);
    // Store roles as JSON array string
    await prefs.setString(_keyRoles, jsonEncode(roles));

    // Debug: verify token was saved
    print(' Token saved: $token');
    print(' Roles saved: $roles');
  }

  // ── Read session ──────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rolesJson = prefs.getString(_keyRoles) ?? '[]';
    final roles = List<String>.from(jsonDecode(rolesJson));
    final token = prefs.getString(_keyToken);

    // Debug: print retrieved values
    print(' Token from storage: $token');
    print(' Roles from storage: $roles');

    return {
      'userId': prefs.getString(_keyUserId),
      'name': prefs.getString(_keyUserName),
      'email': prefs.getString(_keyUserEmail),
      'city': prefs.getString(_keyUserCity),
      'token': token,
      'roles': roles,
    };
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    return token != null && token.isNotEmpty;
  }

  static Future<List<String>> getRoles() async {
    final session = await getSession();
    return session['roles'] ?? [];
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    print(' getToken() returning: $token'); // Debug
    return token;
  }

  static Future<String?> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  // ── Clear session on logout ───────────────────────────────────────────────
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserCity);
    await prefs.remove(_keyToken);
    await prefs.remove(_keyRoles);
    print(' Session cleared');
  }
}
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';

// class SessionService {
//   static const _keyUserId = 'session_user_id';
//   static const _keyUserName = 'session_user_name';
//   static const _keyUserEmail = 'session_user_email';
//   static const _keyUserCity = 'session_user_city';
//   static const _keyToken = 'auth_token';
//   static const _keyRoles = 'session_user_roles'; // new

//   static Future<void> saveSession({
//     required String userId,
//     required String name,
//     required String email,
//     required List<String> roles,
//     String city = '',
//     String token = '',
//   }) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_keyUserId, userId);
//     await prefs.setString(_keyUserName, name);
//     await prefs.setString(_keyUserEmail, email);
//     await prefs.setString(_keyUserCity, city);
//     if (token.isNotEmpty) await prefs.setString(_keyToken, token);
//     // Store roles as JSON array string
//     await prefs.setString(_keyRoles, jsonEncode(roles));
//   }

//   static Future<Map<String, dynamic>> getSession() async {
//     final prefs = await SharedPreferences.getInstance();
//     final rolesJson = prefs.getString(_keyRoles) ?? '[]';
//     final roles = List<String>.from(jsonDecode(rolesJson));
//     return {
//       'userId': prefs.getString(_keyUserId),
//       'name': prefs.getString(_keyUserName),
//       'email': prefs.getString(_keyUserEmail),
//       'city': prefs.getString(_keyUserCity),
//       'token': prefs.getString(_keyToken),
//       'roles': roles,
//     };
//   }

//   static Future<bool> isLoggedIn() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString(_keyToken);
//     return token != null && token.isNotEmpty;
//   }

//   static Future<List<String>> getRoles() async {
//     final session = await getSession();
//     return session['roles'] ?? [];
//   }

//   static Future<String?> getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_keyToken);
//   }

//   static Future<String?> getName() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_keyUserName);
//   }

//   static Future<void> clearSession() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_keyUserId);
//     await prefs.remove(_keyUserName);
//     await prefs.remove(_keyUserEmail);
//     await prefs.remove(_keyUserCity);
//     await prefs.remove(_keyToken);
//     await prefs.remove(_keyRoles);
//   }
// }
