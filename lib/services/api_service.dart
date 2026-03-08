import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  static const String base = 'https://civiceye-v6.onrender.com/api';
  static const Duration timeout = Duration(seconds: 20);

  static Future<Map<String, dynamic>> get(String path) async {
    try {
      final r = await http.get(Uri.parse('$base$path')).timeout(timeout);
      return jsonDecode(r.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    try {
      final r = await http.post(
        Uri.parse('$base$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(timeout);
      return jsonDecode(r.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) async {
    try {
      final r = await http.patch(
        Uri.parse('$base$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(timeout);
      return jsonDecode(r.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // Auth
  static Future<Map<String, dynamic>> login(String mobile, String password) async {
    return post('/auth/login', {'mobile': mobile, 'password': password});
  }

  static Future<Map<String, dynamic>> register(String name, String mobile, String password, String ward) async {
    return post('/auth/register', {'name': name, 'mobile': mobile, 'password': password, 'ward': ward});
  }

  // Complaints
  static Future<List<ComplaintModel>> getComplaints() async {
    try {
      final r = await http.get(Uri.parse('$base/complaints')).timeout(timeout);
      final List data = jsonDecode(r.body);
      return data.map((e) => ComplaintModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> fileComplaint({
    required String name,
    required String mobile,
    required String address,
    required String issue,
  }) async {
    return post('/complaints', {
      'name': name,
      'mobile': mobile,
      'address': address,
      'issue': issue,
    });
  }

  static Future<bool> updateStatus(String id, String status) async {
    final r = await patch('/complaints/$id', {'status': status});
    return r['ok'] == true;
  }

  // Blockchain
  static Future<List<BlockModel>> getChain() async {
    try {
      final r = await http.get(Uri.parse('$base/blockchain')).timeout(timeout);
      final List data = jsonDecode(r.body);
      return data.map((e) => BlockModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  // Analytics
  static Future<Map<String, dynamic>> getAnalytics() async {
    return get('/analytics');
  }

  // Health
  static Future<bool> checkHealth() async {
    try {
      final r = await http.get(Uri.parse('$base/health')).timeout(const Duration(seconds: 10));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
