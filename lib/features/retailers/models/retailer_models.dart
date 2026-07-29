// =============================================================================
// Helpers
// =============================================================================

double _toDouble(dynamic v, [double fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

// =============================================================================
// Enums (aligned with dairy-platform enums)
// =============================================================================

enum RetailerStatus { draft, active, inactive, suspended, archived }

extension RetailerStatusExtension on RetailerStatus {
  String get value {
    switch (this) {
      case RetailerStatus.draft: return 'draft';
      case RetailerStatus.active: return 'active';
      case RetailerStatus.inactive: return 'inactive';
      case RetailerStatus.suspended: return 'suspended';
      case RetailerStatus.archived: return 'archived';
    }
  }
  static RetailerStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'DRAFT': return RetailerStatus.draft;
      case 'ACTIVE': return RetailerStatus.active;
      case 'INACTIVE': return RetailerStatus.inactive;
      case 'SUSPENDED': return RetailerStatus.suspended;
      case 'ARCHIVED': return RetailerStatus.archived;
      default: return RetailerStatus.draft;
    }
  }
}

enum ContactRole { owner, manager, cashier, purchaseManager, other }

extension ContactRoleExtension on ContactRole {
  String get value {
    switch (this) {
      case ContactRole.owner: return 'owner';
      case ContactRole.manager: return 'manager';
      case ContactRole.cashier: return 'cashier';
      case ContactRole.purchaseManager: return 'purchase_manager';
      case ContactRole.other: return 'other';
    }
  }
  static ContactRole fromString(String value) {
    switch (value.toUpperCase()) {
      case 'OWNER': return ContactRole.owner;
      case 'MANAGER': return ContactRole.manager;
      case 'CASHIER': return ContactRole.cashier;
      case 'PURCHASE_MANAGER': return ContactRole.purchaseManager;
      default: return ContactRole.other;
    }
  }
}

enum AddressType { billing, delivery, branch }

extension AddressTypeExtension on AddressType {
  String get value {
    switch (this) {
      case AddressType.billing: return 'billing';
      case AddressType.delivery: return 'delivery';
      case AddressType.branch: return 'branch';
    }
  }
  static AddressType fromString(String value) {
    switch (value.toUpperCase()) {
      case 'BILLING': return AddressType.billing;
      case 'DELIVERY': return AddressType.delivery;
      case 'BRANCH': return AddressType.branch;
      default: return AddressType.delivery;
    }
  }
}

enum DeliverySession { morning, evening, both }

extension DeliverySessionExtension on DeliverySession {
  String get value {
    switch (this) {
      case DeliverySession.morning: return 'morning';
      case DeliverySession.evening: return 'evening';
      case DeliverySession.both: return 'both';
    }
  }
  static DeliverySession fromString(String value) {
    switch (value.toUpperCase()) {
      case 'MORNING': return DeliverySession.morning;
      case 'EVENING': return DeliverySession.evening;
      case 'BOTH': return DeliverySession.both;
      default: return DeliverySession.morning;
    }
  }
}

enum PaymentMethod { cash, upi, bankTransfer, cheque, mixed }

extension PaymentMethodExtension on PaymentMethod {
  String get value {
    switch (this) {
      case PaymentMethod.cash: return 'cash';
      case PaymentMethod.upi: return 'upi';
      case PaymentMethod.bankTransfer: return 'bank_transfer';
      case PaymentMethod.cheque: return 'cheque';
      case PaymentMethod.mixed: return 'mixed';
    }
  }
  static PaymentMethod fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CASH': return PaymentMethod.cash;
      case 'UPI': return PaymentMethod.upi;
      case 'BANK_TRANSFER': return PaymentMethod.bankTransfer;
      case 'CHEQUE': return PaymentMethod.cheque;
      case 'MIXED': return PaymentMethod.mixed;
      default: return PaymentMethod.cash;
    }
  }
}

enum CollectionPriority { high, medium, low }

extension CollectionPriorityExtension on CollectionPriority {
  String get value {
    switch (this) {
      case CollectionPriority.high: return 'high';
      case CollectionPriority.medium: return 'medium';
      case CollectionPriority.low: return 'low';
    }
  }
  static CollectionPriority fromString(String value) {
    switch (value.toUpperCase()) {
      case 'HIGH': return CollectionPriority.high;
      case 'MEDIUM': return CollectionPriority.medium;
      case 'LOW': return CollectionPriority.low;
      default: return CollectionPriority.medium;
    }
  }
}

enum RiskCategory { low, medium, high, critical }

extension RiskCategoryExtension on RiskCategory {
  String get value {
    switch (this) {
      case RiskCategory.low: return 'low';
      case RiskCategory.medium: return 'medium';
      case RiskCategory.high: return 'high';
      case RiskCategory.critical: return 'critical';
    }
  }
  static RiskCategory fromString(String value) {
    switch (value.toUpperCase()) {
      case 'LOW': return RiskCategory.low;
      case 'MEDIUM': return RiskCategory.medium;
      case 'HIGH': return RiskCategory.high;
      case 'CRITICAL': return RiskCategory.critical;
      default: return RiskCategory.medium;
    }
  }
}

// =============================================================================
// Business Category
// =============================================================================

class BusinessCategory {
  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;

  BusinessCategory({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
  });

  factory BusinessCategory.fromJson(Map<String, dynamic> json) {
    return BusinessCategory(
      id: json['id']?.toString() ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      isActive: json['is_active'] ?? true,
    );
  }
}

// =============================================================================
// Retailer (list item & detail)
// =============================================================================

class Retailer {
  final String id;
  final String? businessCode;
  final String? organizationId;
  final String displayName;
  final String? legalName;
  final String? businessCategoryId;
  final String? areaId;
  final RetailerStatus status;
  final String? createdBy;
  final String? updatedBy;
  final int version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Retailer({
    required this.id,
    this.businessCode,
    this.organizationId,
    required this.displayName,
    this.legalName,
    this.businessCategoryId,
    this.areaId,
    this.status = RetailerStatus.draft,
    this.createdBy,
    this.updatedBy,
    this.version = 1,
    this.createdAt,
    this.updatedAt,
  });

  factory Retailer.fromJson(Map<String, dynamic> json) {
    return Retailer(
      id: json['id']?.toString() ?? '',
      businessCode: json['business_code'],
      organizationId: json['organization_id']?.toString(),
      displayName: json['display_name'] ?? '',
      legalName: json['legal_name'],
      businessCategoryId: json['business_category_id']?.toString(),
      areaId: json['area_id']?.toString(),
      status: json['status'] != null
          ? RetailerStatusExtension.fromString(json['status'])
          : RetailerStatus.draft,
      createdBy: json['created_by']?.toString(),
      updatedBy: json['updated_by']?.toString(),
      version: json['version'] ?? 1,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class RetailerCreateRequest {
  final String displayName;
  final String? legalName;
  final String businessCategoryId;
  final String? areaId;

  RetailerCreateRequest({
    required this.displayName,
    this.legalName,
    required this.businessCategoryId,
    this.areaId,
  });

  Map<String, dynamic> toJson() => {
    'display_name': displayName,
    if (legalName != null) 'legal_name': legalName,
    'business_category_id': businessCategoryId,
    if (areaId != null) 'area_id': areaId,
  };
}


class RetailerUpdateRequest {
  final String? displayName;
  final String? legalName;
  final String? businessCategoryId;
  final String? areaId;

  RetailerUpdateRequest({
    this.displayName,
    this.legalName,
    this.businessCategoryId,
    this.areaId,
  });

  Map<String, dynamic> toJson() => {
    if (displayName != null) 'display_name': displayName,
    if (legalName != null) 'legal_name': legalName,
    if (businessCategoryId != null) 'business_category_id': businessCategoryId,
    if (areaId != null) 'area_id': areaId,
  };
}

// =============================================================================
// Contact
// =============================================================================

class RetailerContact {
  final String id;
  final String? retailerId;
  final String name;
  final ContactRole role;
  final String mobile;
  final String? email;
  final bool isPrimary;
  final String? whatsappNumber;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RetailerContact({
    required this.id,
    this.retailerId,
    required this.name,
    this.role = ContactRole.other,
    required this.mobile,
    this.email,
    this.isPrimary = false,
    this.whatsappNumber,
    this.status = 'ACTIVE',
    this.createdAt,
    this.updatedAt,
  });

  factory RetailerContact.fromJson(Map<String, dynamic> json) {
    return RetailerContact(
      id: json['id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString(),
      name: json['name'] ?? '',
      role: json['role'] != null
          ? ContactRoleExtension.fromString(json['role'])
          : ContactRole.other,
      mobile: json['mobile'] ?? '',
      email: json['email'],
      isPrimary: json['is_primary'] ?? false,
      whatsappNumber: json['whatsapp_number'],
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class RetailerContactRequest {
  final String name;
  final ContactRole role;
  final String mobile;
  final String? email;
  final String? whatsappNumber;
  final bool isPrimary;

  RetailerContactRequest({
    required this.name,
    this.role = ContactRole.other,
    required this.mobile,
    this.email,
    this.whatsappNumber,
    this.isPrimary = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'role': role.value,
    'mobile': mobile,
    if (email != null) 'email': email,
    if (whatsappNumber != null) 'whatsapp_number': whatsappNumber,
    'is_primary': isPrimary,
  };
}

// =============================================================================
// Address
// =============================================================================

class RetailerAddress {
  final String id;
  final String? retailerId;
  final AddressType addressType;
  final String country;
  final String state;
  final String district;
  final String city;
  final String area;
  final String? street;
  final String? landmark;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RetailerAddress({
    required this.id,
    this.retailerId,
    this.addressType = AddressType.delivery,
    this.country = '',
    this.state = '',
    this.district = '',
    this.city = '',
    this.area = '',
    this.street,
    this.landmark,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.isDefault = false,
    this.status = 'ACTIVE',
    this.createdAt,
    this.updatedAt,
  });

  factory RetailerAddress.fromJson(Map<String, dynamic> json) {
    return RetailerAddress(
      id: json['id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString(),
      addressType: json['address_type'] != null
          ? AddressTypeExtension.fromString(json['address_type'])
          : AddressType.delivery,
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      district: json['district'] ?? '',
      city: json['city'] ?? '',
      area: json['area'] ?? '',
      street: json['street'],
      landmark: json['landmark'],
      postalCode: json['postal_code'],
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      isDefault: json['is_default'] ?? false,
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class RetailerAddressRequest {
  final AddressType addressType;
  final String country;
  final String state;
  final String district;
  final String city;
  final String area;
  final String? street;
  final String? landmark;
  final String? postalCode;
  final bool isDefault;

  RetailerAddressRequest({
    this.addressType = AddressType.delivery,
    this.country = '',
    this.state = '',
    this.district = '',
    this.city = '',
    this.area = '',
    this.street,
    this.landmark,
    this.postalCode,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'address_type': addressType.value,
    'country': country,
    'state': state,
    'district': district,
    'city': city,
    'area': area,
    if (street != null) 'street': street,
    if (landmark != null) 'landmark': landmark,
    if (postalCode != null) 'postal_code': postalCode,
    'is_default': isDefault,
  };
}

// =============================================================================
// Delivery Preferences
// =============================================================================

class DeliveryPreferences {
  final String? id;
  final String? retailerId;
  final DeliverySession deliverySession;
  final String? preferredTimeWindow;
  final String? specialInstructions;
  final String? vehicleRestrictions;
  final String? holidayPreferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DeliveryPreferences({
    this.id,
    this.retailerId,
    this.deliverySession = DeliverySession.morning,
    this.preferredTimeWindow,
    this.specialInstructions,
    this.vehicleRestrictions,
    this.holidayPreferences,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryPreferences.fromJson(Map<String, dynamic> json) {
    return DeliveryPreferences(
      id: json['id']?.toString(),
      retailerId: json['retailer_id']?.toString(),
      deliverySession: json['delivery_session'] != null
          ? DeliverySessionExtension.fromString(json['delivery_session'])
          : DeliverySession.morning,
      preferredTimeWindow: json['preferred_time_window'],
      specialInstructions: json['special_instructions'],
      vehicleRestrictions: json['vehicle_restrictions'],
      holidayPreferences: json['holiday_preferences'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class DeliveryPreferencesRequest {
  final DeliverySession? deliverySession;
  final String? preferredTimeWindow;
  final String? specialInstructions;
  final String? vehicleRestrictions;
  final String? holidayPreferences;

  DeliveryPreferencesRequest({
    this.deliverySession,
    this.preferredTimeWindow,
    this.specialInstructions,
    this.vehicleRestrictions,
    this.holidayPreferences,
  });

  Map<String, dynamic> toJson() => {
    if (deliverySession != null) 'delivery_session': deliverySession!.value,
    if (preferredTimeWindow != null) 'preferred_time_window': preferredTimeWindow,
    if (specialInstructions != null) 'special_instructions': specialInstructions,
    if (vehicleRestrictions != null) 'vehicle_restrictions': vehicleRestrictions,
    if (holidayPreferences != null) 'holiday_preferences': holidayPreferences,
  };
}

// =============================================================================
// Collection Preferences
// =============================================================================

class CollectionPreferences {
  final String? id;
  final String? retailerId;
  final PaymentMethod preferredPaymentMethod;
  final String? preferredCollectionDay;
  final String? preferredCollectionTime;
  final CollectionPriority collectionPriority;
  final String? specialInstructions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CollectionPreferences({
    this.id,
    this.retailerId,
    this.preferredPaymentMethod = PaymentMethod.cash,
    this.preferredCollectionDay,
    this.preferredCollectionTime,
    this.collectionPriority = CollectionPriority.medium,
    this.specialInstructions,
    this.createdAt,
    this.updatedAt,
  });

  factory CollectionPreferences.fromJson(Map<String, dynamic> json) {
    return CollectionPreferences(
      id: json['id']?.toString(),
      retailerId: json['retailer_id']?.toString(),
      preferredPaymentMethod: json['preferred_payment_method'] != null
          ? PaymentMethodExtension.fromString(json['preferred_payment_method'])
          : PaymentMethod.cash,
      preferredCollectionDay: json['preferred_collection_day'],
      preferredCollectionTime: json['preferred_collection_time'],
      collectionPriority: json['collection_priority'] != null
          ? CollectionPriorityExtension.fromString(json['collection_priority'])
          : CollectionPriority.medium,
      specialInstructions: json['special_instructions'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class CollectionPreferencesRequest {
  final PaymentMethod? preferredPaymentMethod;
  final String? preferredCollectionDay;
  final String? preferredCollectionTime;
  final CollectionPriority? collectionPriority;
  final String? specialInstructions;

  CollectionPreferencesRequest({
    this.preferredPaymentMethod,
    this.preferredCollectionDay,
    this.preferredCollectionTime,
    this.collectionPriority,
    this.specialInstructions,
  });

  Map<String, dynamic> toJson() => {
    if (preferredPaymentMethod != null) 'preferred_payment_method': preferredPaymentMethod!.value,
    if (preferredCollectionDay != null) 'preferred_collection_day': preferredCollectionDay,
    if (preferredCollectionTime != null) 'preferred_collection_time': preferredCollectionTime,
    if (collectionPriority != null) 'collection_priority': collectionPriority!.value,
    if (specialInstructions != null) 'special_instructions': specialInstructions,
  };
}

// =============================================================================
// Credit Profile
// =============================================================================

class CreditProfile {
  final String? id;
  final String? retailerId;
  final bool creditEnabled;
  final double? creditLimit;
  final int? creditDays;
  final double? maximumOutstanding;
  final double currentOutstanding;
  final CollectionPriority collectionPriority;
  final RiskCategory riskCategory;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CreditProfile({
    this.id,
    this.retailerId,
    this.creditEnabled = false,
    this.creditLimit,
    this.creditDays,
    this.maximumOutstanding,
    this.currentOutstanding = 0,
    this.collectionPriority = CollectionPriority.medium,
    this.riskCategory = RiskCategory.medium,
    this.createdAt,
    this.updatedAt,
  });

  factory CreditProfile.fromJson(Map<String, dynamic> json) {
    return CreditProfile(
      id: json['id']?.toString(),
      retailerId: json['retailer_id']?.toString(),
      creditEnabled: json['credit_enabled'] ?? false,
      creditLimit: _toDouble(json['credit_limit']),
      creditDays: json['credit_days']?.toInt(),
      maximumOutstanding: _toDouble(json['maximum_outstanding']),
      currentOutstanding: _toDouble(json['current_outstanding']),
      collectionPriority: json['collection_priority'] != null
          ? CollectionPriorityExtension.fromString(json['collection_priority'])
          : CollectionPriority.medium,
      riskCategory: json['risk_category'] != null
          ? RiskCategoryExtension.fromString(json['risk_category'])
          : RiskCategory.medium,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class CreditProfileRequest {
  final bool? creditEnabled;
  final double? creditLimit;
  final int? creditDays;
  final double? maximumOutstanding;
  final CollectionPriority? collectionPriority;
  final RiskCategory? riskCategory;

  CreditProfileRequest({
    this.creditEnabled,
    this.creditLimit,
    this.creditDays,
    this.maximumOutstanding,
    this.collectionPriority,
    this.riskCategory,
  });

  Map<String, dynamic> toJson() => {
    if (creditEnabled != null) 'credit_enabled': creditEnabled,
    if (creditLimit != null) 'credit_limit': creditLimit,
    if (creditDays != null) 'credit_days': creditDays,
    if (maximumOutstanding != null) 'maximum_outstanding': maximumOutstanding,
    if (collectionPriority != null) 'collection_priority': collectionPriority!.value,
    if (riskCategory != null) 'risk_category': riskCategory!.value,
  };
}

// =============================================================================
// Outstanding Summary
// =============================================================================

class OutstandingSummary {
  final double totalOutstanding;
  final double currentOutstanding;
  final double overdueAmount;
  final int overdueDays;
  final double? creditLimit;
  final double? availableCredit;
  final DateTime? lastPaymentDate;
  final double? lastPaymentAmount;

  OutstandingSummary({
    this.totalOutstanding = 0,
    this.currentOutstanding = 0,
    this.overdueAmount = 0,
    this.overdueDays = 0,
    this.creditLimit,
    this.availableCredit,
    this.lastPaymentDate,
    this.lastPaymentAmount,
  });

  factory OutstandingSummary.fromJson(Map<String, dynamic> json) {
    return OutstandingSummary(
      totalOutstanding: _toDouble(json['total_outstanding']),
      currentOutstanding: _toDouble(json['current_outstanding']),
      overdueAmount: _toDouble(json['overdue_amount']),
      overdueDays: json['overdue_days'] ?? 0,
      creditLimit: _toDouble(json['credit_limit']),
      availableCredit: _toDouble(json['available_credit']),
      lastPaymentDate: json['last_payment_date'] != null
          ? DateTime.parse(json['last_payment_date'])
          : null,
      lastPaymentAmount: _toDouble(json['last_payment_amount']),
    );
  }
}

// =============================================================================
// Workspace
// =============================================================================

class RetailerWorkspace {
  final Retailer retailer;
  final List<RetailerContact> contacts;
  final List<RetailerAddress> addresses;
  final DeliveryPreferences? deliveryPreference;
  final CollectionPreferences? collectionPreference;
  final CreditProfile? creditProfile;

  RetailerWorkspace({
    required this.retailer,
    this.contacts = const [],
    this.addresses = const [],
    this.deliveryPreference,
    this.collectionPreference,
    this.creditProfile,
  });

  factory RetailerWorkspace.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('data') ? json['data'] as Map<String, dynamic> : json;
    return RetailerWorkspace(
      retailer: Retailer.fromJson(data['retailer'] ?? {}),
      contacts: (data['contacts'] as List?)
              ?.map((e) => RetailerContact.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      addresses: (data['addresses'] as List?)
              ?.map((e) => RetailerAddress.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      deliveryPreference: data['delivery_preference'] != null
          ? DeliveryPreferences.fromJson(data['delivery_preference'])
          : null,
      collectionPreference: data['collection_preference'] != null
          ? CollectionPreferences.fromJson(data['collection_preference'])
          : null,
      creditProfile: data['credit_profile'] != null
          ? CreditProfile.fromJson(data['credit_profile'])
          : null,
    );
  }
}

// =============================================================================
// Duplicate Check
// =============================================================================

class DuplicateCheckResult {
  final bool isDuplicate;
  final String? matchType;
  final double? similarityScore;
  final String? existingRetailerId;

  DuplicateCheckResult({
    this.isDuplicate = false,
    this.matchType,
    this.similarityScore,
    this.existingRetailerId,
  });

  factory DuplicateCheckResult.fromJson(Map<String, dynamic> json) {
    return DuplicateCheckResult(
      isDuplicate: json['is_duplicate'] ?? false,
      matchType: json['match_type'],
      similarityScore: _toDouble(json['similarity_score']),
      existingRetailerId: json['existing_retailer_id']?.toString(),
    );
  }
}

// =============================================================================
// Credit History
// =============================================================================

class CreditHistoryEntry {
  final String id;
  final String? retailerId;
  final String eventType;
  final String? previousValue;
  final String? newValue;
  final String? changedBy;
  final DateTime? createdAt;

  CreditHistoryEntry({
    required this.id,
    this.retailerId,
    required this.eventType,
    this.previousValue,
    this.newValue,
    this.changedBy,
    this.createdAt,
  });

  factory CreditHistoryEntry.fromJson(Map<String, dynamic> json) {
    return CreditHistoryEntry(
      id: json['id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString(),
      eventType: json['event_type'] ?? '',
      previousValue: json['previous_value'],
      newValue: json['new_value'],
      changedBy: json['changed_by']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }
}

// =============================================================================
// Operational Notes
// =============================================================================

class OperationalNote {
  final String id;
  final String retailerId;
  final String note;
  final String? priority;
  final DateTime createdAt;
  final String createdBy;

  OperationalNote({
    required this.id,
    required this.retailerId,
    required this.note,
    this.priority,
    required this.createdAt,
    required this.createdBy,
  });

  factory OperationalNote.fromJson(Map<String, dynamic> json) {
    return OperationalNote(
      id: json['id'] as String,
      retailerId: json['retailer_id'] as String,
      note: json['note'] as String,
      priority: json['priority'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      createdBy: json['created_by'] as String,
    );
  }
}

class OperationalNoteRequest {
  final String note;
  final String? priority;

  OperationalNoteRequest({
    required this.note,
    this.priority,
  });

  Map<String, dynamic> toJson() {
    return {
      'note': note,
      if (priority != null) 'priority': priority,
    };
  }
}
