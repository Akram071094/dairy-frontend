import 'package:uuid/uuid.dart';

class RoleModel {
  final String id;
  final String roleCode;
  final String roleName;
  final String description;
  final bool isSystem;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RoleModel({
    required this.id,
    this.roleCode = '',
    required this.roleName,
    this.description = '',
    this.isSystem = false,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  String get name => roleName;
  String get displayLabel => roleName.isNotEmpty ? roleName : roleCode;

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: json['id']?.toString() ?? const Uuid().v4(),
      roleCode: json['role_code'] ?? json['business_code'] ?? '',
      roleName: json['role_name'] ?? json['name'] ?? '',
      description: json['description'] ?? '',
      isSystem: json['is_system'] ?? false,
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'role_code': roleCode,
    'role_name': roleName,
    'description': description,
  };
}

class RoleAssignmentRequest {
  final String roleId;

  RoleAssignmentRequest({required this.roleId});

  Map<String, dynamic> toJson() => {
    'role_id': roleId,
  };
}
