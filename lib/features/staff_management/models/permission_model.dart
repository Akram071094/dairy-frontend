import 'package:uuid/uuid.dart';

class PermissionModel {
  final String id;
  final String businessCode;
  final String name;
  final String description;
  final String module;
  final String action;
  final String status;
  final DateTime? createdAt;

  PermissionModel({
    required this.id,
    required this.businessCode,
    required this.name,
    this.description = '',
    this.module = '',
    this.action = '',
    this.status = 'active',
    this.createdAt,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: json['id']?.toString() ?? const Uuid().v4(),
      businessCode: json['business_code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      module: json['module'] ?? '',
      action: json['action'] ?? '',
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }
}
