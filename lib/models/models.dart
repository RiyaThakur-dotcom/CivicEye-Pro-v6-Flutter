import 'package:flutter/material.dart';

class UserModel {
  final String id;
  final String name;
  final String mobile;
  final String role;
  final String ward;
  final String dept;

  UserModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.role,
    this.ward = 'Ward 1',
    this.dept = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        mobile: j['mobile'] ?? '',
        role: j['role'] ?? 'citizen',
        ward: j['ward'] ?? 'Ward 1',
        dept: j['dept'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mobile': mobile,
        'role': role,
        'ward': ward,
        'dept': dept,
      };

  bool get isOfficer => role == 'officer' || role == 'admin';
  bool get isAdmin => role == 'admin';
}

class ComplaintModel {
  final String id;
  final String name;
  final String mobile;
  final String address;
  final String issue;
  final String dept;
  final String level;
  final double score;
  String status;
  final bool corrupt;
  final Map<String, dynamic> ai;
  final String createdAt;

  ComplaintModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.address,
    required this.issue,
    required this.dept,
    required this.level,
    required this.score,
    required this.status,
    required this.corrupt,
    required this.ai,
    required this.createdAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> j) => ComplaintModel(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        mobile: j['mobile'] ?? '',
        address: j['address'] ?? '',
        issue: j['issue'] ?? '',
        dept: j['dept'] ?? 'Admin',
        level: j['level'] ?? 'Low',
        score: (j['score'] ?? 50).toDouble(),
        status: j['status'] ?? 'Pending',
        corrupt: j['corrupt'] ?? false,
        ai: j['ai'] ?? {},
        createdAt: j['created_at'] ?? '',
      );

  Color get levelColor {
    switch (level) {
      case 'Critical': return const Color(0xFFEF4444);
      case 'High': return const Color(0xFFF59E0B);
      case 'Medium': return const Color(0xFF06B6D4);
      default: return const Color(0xFF10B981);
    }
  }

  String get timeAgo {
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      return '${diff.inMinutes}m ago';
    } catch (_) {
      return '';
    }
  }
}

class BlockModel {
  final int index;
  final String complaintId;
  final String action;
  final String prevHash;
  final String hash;
  final String createdAt;

  BlockModel({
    required this.index,
    required this.complaintId,
    required this.action,
    required this.prevHash,
    required this.hash,
    required this.createdAt,
  });

  factory BlockModel.fromJson(Map<String, dynamic> j) => BlockModel(
        index: j['index'] ?? 0,
        complaintId: j['complaint_id'] ?? '',
        action: j['action'] ?? '',
        prevHash: j['prev_hash'] ?? '',
        hash: j['hash'] ?? '',
        createdAt: j['created_at'] ?? '',
      );
}
