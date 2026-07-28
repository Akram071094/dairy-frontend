import 'package:uuid/uuid.dart';

class UserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String displayName;
  final String? phone;
  final String? profileImage;
  final String status;
  final String businessCode;
  final String? employeeId;
  final String timezone;
  final String language;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.displayName = '',
    this.phone,
    this.profileImage,
    this.status = 'active',
    this.businessCode = '',
    this.employeeId,
    this.timezone = 'UTC',
    this.language = 'en',
    this.lastLoginAt,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => displayName.isNotEmpty ? displayName : '$firstName $lastName'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? const Uuid().v4(),
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      displayName: json['display_name'] ?? '',
      phone: json['phone'],
      profileImage: json['profile_image'],
      status: json['status'] ?? 'active',
      businessCode: json['business_code'] ?? '',
      employeeId: json['employee_id'],
      timezone: json['timezone'] ?? 'UTC',
      language: json['language'] ?? 'en',
      lastLoginAt: json['last_login_at'] != null ? DateTime.parse(json['last_login_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'display_name': displayName,
    'phone': phone,
    'profile_image': profileImage,
    'status': status,
    'business_code': businessCode,
    'employee_id': employeeId,
    'timezone': timezone,
    'language': language,
  };
}

class LoginRequest {
  final String email;
  final String password;
  final String organizationCode;

  LoginRequest({
    required this.email,
    required this.password,
    this.organizationCode = '',
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    if (organizationCode.isNotEmpty) 'organization_code': organizationCode,
  };
}

class SignupRequest {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String businessCode;
  final String organizationCode;

  SignupRequest({
    required this.email,
    required this.password,
    required this.firstName,
    this.lastName = '',
    this.businessCode = '',
    this.organizationCode = '',
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'first_name': firstName,
    'last_name': lastName,
    if (businessCode.isNotEmpty) 'business_code': businessCode,
    if (organizationCode.isNotEmpty) 'organization_code': organizationCode,
  };
}

class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserModel user;
  final OrganizationBrief? organization;

  LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
    this.organization,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      tokenType: json['token_type'] ?? 'bearer',
      expiresIn: json['expires_in'] ?? 3600,
      user: UserModel.fromJson(json['user'] ?? {}),
      organization: json['organization'] != null
          ? OrganizationBrief.fromJson(json['organization'])
          : null,
    );
  }
}

class SignupResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserModel user;
  final OrganizationBrief? organization;

  SignupResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
    this.organization,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      tokenType: json['token_type'] ?? 'bearer',
      expiresIn: json['expires_in'] ?? 3600,
      user: UserModel.fromJson(json['user'] ?? {}),
      organization: json['organization'] != null
          ? OrganizationBrief.fromJson(json['organization'])
          : null,
    );
  }

  String? get orgCode => organization?.businessCode;
}

class OrganizationBrief {
  final String id;
  final String businessCode;
  final String displayName;
  final String status;

  OrganizationBrief({
    required this.id,
    required this.businessCode,
    required this.displayName,
    required this.status,
  });

  factory OrganizationBrief.fromJson(Map<String, dynamic> json) {
    return OrganizationBrief(
      id: json['id']?.toString() ?? '',
      businessCode: json['business_code'] ?? '',
      displayName: json['display_name'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
