import 'package:uuid/uuid.dart';

class StaffModel {
  final String id;
  final String businessCode;
  final String email;
  final String firstName;
  final String lastName;
  final String displayName;
  final String? phone;
  final String? avatarUrl;
  final String status;
  final String? employeeId;
  final String timezone;
  final String language;
  final String? profileImage;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StaffModel({
    required this.id,
    this.businessCode = '',
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.displayName = '',
    this.phone,
    this.avatarUrl,
    this.status = 'active',
    this.employeeId,
    this.timezone = 'UTC',
    this.language = 'en',
    this.profileImage,
    this.lastLoginAt,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => displayName.isNotEmpty
      ? displayName
      : '$firstName $lastName'.trim();

  String get initials {
    if (displayName.isNotEmpty) {
      final parts = displayName.split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return displayName[0].toUpperCase();
    }
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.isNotEmpty ? '$f$l'.toUpperCase() : email[0].toUpperCase();
  }

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id']?.toString() ?? const Uuid().v4(),
      businessCode: json['business_code'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      displayName: json['display_name'] ?? '',
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      status: json['status'] ?? 'active',
      employeeId: json['employee_id'],
      timezone: json['timezone'] ?? 'UTC',
      language: json['language'] ?? 'en',
      profileImage: json['profile_image'],
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'business_code': businessCode,
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'display_name': displayName,
    'phone': phone,
    'avatar_url': avatarUrl,
    'status': status,
    'employee_id': employeeId,
    'timezone': timezone,
    'language': language,
    'profile_image': profileImage,
  };
}
