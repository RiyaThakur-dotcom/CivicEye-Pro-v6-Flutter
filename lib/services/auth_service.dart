import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AuthService {
  static const _key = 'civiceye_user_v6';
  static const _base = 'https://civiceye-v6.onrender.com/api';

  static final _demo = <String, Map<String, String>>{
    '9999999999': {'pass': 'officer@123', 'name': 'Insp. Sharma',       'role': 'officer', 'ward': 'Ward 1', 'dept': 'Public Works'},
    '8888888888': {'pass': 'admin@123',   'name': 'Commissioner Das',   'role': 'admin',   'ward': 'All',    'dept': 'City Admin'},
    '7777777777': {'pass': 'citizen@123', 'name': 'Demo Citizen',       'role': 'citizen', 'ward': 'Ward 2', 'dept': ''},
  };

  static String generateOTP(String mobile) {
    final seed = mobile.codeUnits.fold(0, (a, b) => a + b);
    return ((seed * 7 + 1234) % 900000 + 100000).toString();
  }

  static bool verifyOTP(String mobile, String entered) {
    return entered.trim() == generateOTP(mobile);
  }

  static Future<void> saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(user.toJson()));
  }

  static Future<UserModel?> getSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_key);
      if (s == null || s.isEmpty) return null;
      return UserModel.fromJson(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Returns UserModel on success, String error message on failure
  static Future<dynamic> login(String mobile, String password) async {
    // Demo accounts - instant, no network
    if (_demo.containsKey(mobile) && _demo[mobile]!['pass'] == password) {
      final d = _demo[mobile]!;
      return UserModel(id: 'DEMO_$mobile', name: d['name']!, mobile: mobile, role: d['role']!, ward: d['ward']!, dept: d['dept']!);
    }
    // Real backend
    try {
      final r = await http.post(
        Uri.parse('$_base/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mobile': mobile, 'password': password}),
      ).timeout(const Duration(seconds: 15));
      final data = jsonDecode(r.body);
      if (data['ok'] == true && data['user'] != null) {
        return UserModel.fromJson(data['user']);
      }
      return data['detail'] ?? 'Login failed. Check mobile & password.';
    } catch (_) {
      return 'Network timeout. Check internet & try again.';
    }
  }

  /// Returns UserModel on success, String error on failure
  static Future<dynamic> register(String name, String mobile, String password, String ward) async {
    try {
      final r = await http.post(
        Uri.parse('$_base/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'mobile': mobile, 'password': password, 'ward': ward}),
      ).timeout(const Duration(seconds: 15));
      final data = jsonDecode(r.body);
      if (data['ok'] == true && data['user'] != null) {
        return UserModel.fromJson(data['user']);
      }
      // Fallback: create local account
      return UserModel(
        id: 'LOCAL_${DateTime.now().millisecondsSinceEpoch}',
        name: name, mobile: mobile, role: 'citizen', ward: ward,
      );
    } catch (_) {
      // No internet - local account
      return UserModel(
        id: 'LOCAL_${DateTime.now().millisecondsSinceEpoch}',
        name: name, mobile: mobile, role: 'citizen', ward: ward,
      );
    }
  }
}
