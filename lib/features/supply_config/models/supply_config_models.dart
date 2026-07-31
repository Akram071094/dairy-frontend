// =============================================================================
// Helpers
// =============================================================================

double _toDouble(dynamic v, [double fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

String _pad2(int v) => v.toString().padLeft(2, '0');

String _dateOnly(DateTime? d) =>
    d == null ? '' : '${d.year.toString().padLeft(4, '0')}-${_pad2(d.month)}-${_pad2(d.day)}';

DateTime? _parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

List<String> _parseDays(dynamic v) {
  if (v == null) return const [];
  return v
      .toString()
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

String _joinDays(List<String> days) => days.join(',');

// =============================================================================
// Enums (aligned with dairy-platform enums — UPPERCASE values)
// =============================================================================

enum SupplyModel { standingOrder, dailyOrder, routeSales, hybrid }

extension SupplyModelExtension on SupplyModel {
  String get value {
    switch (this) {
      case SupplyModel.standingOrder:
        return 'standing_order';
      case SupplyModel.dailyOrder:
        return 'daily_order';
      case SupplyModel.routeSales:
        return 'route_sales';
      case SupplyModel.hybrid:
        return 'hybrid';
    }
  }

  static SupplyModel fromString(String value) {
    switch (value.toUpperCase()) {
      case 'STANDING_ORDER':
        return SupplyModel.standingOrder;
      case 'DAILY_ORDER':
        return SupplyModel.dailyOrder;
      case 'ROUTE_SALES':
        return SupplyModel.routeSales;
      case 'HYBRID':
        return SupplyModel.hybrid;
      default:
        return SupplyModel.standingOrder;
    }
  }
}

enum ScheduleStatus { active, suspended, inactive }

extension ScheduleStatusExtension on ScheduleStatus {
  String get value {
    switch (this) {
      case ScheduleStatus.active:
        return 'active';
      case ScheduleStatus.suspended:
        return 'suspended';
      case ScheduleStatus.inactive:
        return 'inactive';
    }
  }

  static ScheduleStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'ACTIVE':
        return ScheduleStatus.active;
      case 'SUSPENDED':
        return ScheduleStatus.suspended;
      case 'INACTIVE':
        return ScheduleStatus.inactive;
      default:
        return ScheduleStatus.active;
    }
  }
}

enum DailyOrderStatus { draft, confirmed, delivered, cancelled }

extension DailyOrderStatusExtension on DailyOrderStatus {
  String get value {
    switch (this) {
      case DailyOrderStatus.draft:
        return 'draft';
      case DailyOrderStatus.confirmed:
        return 'confirmed';
      case DailyOrderStatus.delivered:
        return 'delivered';
      case DailyOrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static DailyOrderStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'DRAFT':
        return DailyOrderStatus.draft;
      case 'CONFIRMED':
        return DailyOrderStatus.confirmed;
      case 'DELIVERED':
        return DailyOrderStatus.delivered;
      case 'CANCELLED':
        return DailyOrderStatus.cancelled;
      default:
        return DailyOrderStatus.draft;
    }
  }
}

enum OrderSource { manual, phone, whatsapp, salesRep, api }

extension OrderSourceExtension on OrderSource {
  String get value {
    switch (this) {
      case OrderSource.manual:
        return 'manual';
      case OrderSource.phone:
        return 'phone';
      case OrderSource.whatsapp:
        return 'whatsapp';
      case OrderSource.salesRep:
        return 'sales_rep';
      case OrderSource.api:
        return 'api';
    }
  }

  static OrderSource fromString(String value) {
    switch (value.toUpperCase()) {
      case 'MANUAL':
        return OrderSource.manual;
      case 'PHONE':
        return OrderSource.phone;
      case 'WHATSAPP':
        return OrderSource.whatsapp;
      case 'SALES_REP':
        return OrderSource.salesRep;
      case 'API':
        return OrderSource.api;
      default:
        return OrderSource.manual;
    }
  }
}

enum UnitOfMeasure { each, kg, litre, pack, box }

extension UnitOfMeasureExtension on UnitOfMeasure {
  String get value {
    switch (this) {
      case UnitOfMeasure.each:
        return 'each';
      case UnitOfMeasure.kg:
        return 'kg';
      case UnitOfMeasure.litre:
        return 'litre';
      case UnitOfMeasure.pack:
        return 'pack';
      case UnitOfMeasure.box:
        return 'box';
    }
  }

  static UnitOfMeasure fromString(String value) {
    switch (value.toUpperCase()) {
      case 'EACH':
        return UnitOfMeasure.each;
      case 'KG':
        return UnitOfMeasure.kg;
      case 'LITRE':
        return UnitOfMeasure.litre;
      case 'PACK':
        return UnitOfMeasure.pack;
      case 'BOX':
        return UnitOfMeasure.box;
      default:
        return UnitOfMeasure.each;
    }
  }
}

enum DeliverySession { morning, evening, both }

extension DeliverySessionExtension on DeliverySession {
  String get value {
    switch (this) {
      case DeliverySession.morning:
        return 'morning';
      case DeliverySession.evening:
        return 'evening';
      case DeliverySession.both:
        return 'both';
    }
  }

  static DeliverySession fromString(String value) {
    switch (value.toLowerCase()) {
      case 'morning':
        return DeliverySession.morning;
      case 'evening':
        return DeliverySession.evening;
      case 'both':
        return DeliverySession.both;
      default:
        return DeliverySession.morning;
    }
  }
}

enum ChangeType {
  supplyModelChanged,
  scheduleUpdated,
  statusChanged,
  configurationRestored,
}

extension ChangeTypeExtension on ChangeType {
  String get value {
    switch (this) {
      case ChangeType.supplyModelChanged:
        return 'supply_model_changed';
      case ChangeType.scheduleUpdated:
        return 'schedule_updated';
      case ChangeType.statusChanged:
        return 'status_changed';
      case ChangeType.configurationRestored:
        return 'configuration_restored';
    }
  }

  static ChangeType fromString(String value) {
    switch (value.toUpperCase()) {
      case 'SUPPLY_MODEL_CHANGED':
        return ChangeType.supplyModelChanged;
      case 'SCHEDULE_UPDATED':
        return ChangeType.scheduleUpdated;
      case 'STATUS_CHANGED':
        return ChangeType.statusChanged;
      case 'CONFIGURATION_RESTORED':
        return ChangeType.configurationRestored;
      default:
        return ChangeType.configurationRestored;
    }
  }
}

// =============================================================================
// Supply Configuration
// =============================================================================

class SupplyConfiguration {
  final String id;
  final String organizationId;
  final String retailerId;
  final SupplyModel supplyModel;
  final bool isActive;
  final DateTime? effectiveFrom;
  final DateTime? effectiveTo;
  final String? notes;
  final Map<String, dynamic> metadata;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int version;

  SupplyConfiguration({
    required this.id,
    required this.organizationId,
    required this.retailerId,
    this.supplyModel = SupplyModel.standingOrder,
    this.isActive = true,
    this.effectiveFrom,
    this.effectiveTo,
    this.notes,
    this.metadata = const {},
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
    this.version = 1,
  });

  factory SupplyConfiguration.fromJson(Map<String, dynamic> json) {
    return SupplyConfiguration(
      id: json['id']?.toString() ?? '',
      organizationId: json['organization_id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString() ?? '',
      supplyModel: json['supply_model'] != null
          ? SupplyModelExtension.fromString(json['supply_model'])
          : SupplyModel.standingOrder,
      isActive: json['is_active'] ?? true,
      effectiveFrom: _parseDate(json['effective_from']),
      effectiveTo: _parseDate(json['effective_to']),
      notes: json['notes'],
      metadata: json['metadata'] is Map<String, dynamic> ? json['metadata'] : const {},
      createdAt: _parseDate(json['created_at']),
      createdBy: json['created_by']?.toString(),
      updatedAt: _parseDate(json['updated_at']),
      updatedBy: json['updated_by']?.toString(),
      version: json['version'] ?? 1,
    );
  }
}

class SupplyConfigurationCreateRequest {
  final SupplyModel supplyModel;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final String? notes;
  final Map<String, dynamic> metadata;

  SupplyConfigurationCreateRequest({
    required this.supplyModel,
    required this.effectiveFrom,
    this.effectiveTo,
    this.notes,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() => {
    'supply_model': supplyModel.value,
    'effective_from': _dateOnly(effectiveFrom),
    if (effectiveTo != null) 'effective_to': _dateOnly(effectiveTo),
    if (notes != null && notes!.isNotEmpty) 'notes': notes,
    if (metadata.isNotEmpty) 'metadata': metadata,
  };
}

// =============================================================================
// Standing Orders
// =============================================================================

class StandingOrderLine {
  final String? id;
  final String skuId;
  final double quantity;
  final UnitOfMeasure unit;
  final DeliverySession deliverySession;
  final String? status;
  final String? specialNotes;

  StandingOrderLine({
    this.id,
    required this.skuId,
    this.quantity = 0,
    this.unit = UnitOfMeasure.each,
    this.deliverySession = DeliverySession.both,
    this.status,
    this.specialNotes,
  });

  factory StandingOrderLine.fromJson(Map<String, dynamic> json) {
    return StandingOrderLine(
      id: json['id']?.toString(),
      skuId: json['sku_id']?.toString() ?? '',
      quantity: _toDouble(json['quantity']),
      unit: json['unit'] != null
          ? UnitOfMeasureExtension.fromString(json['unit'])
          : UnitOfMeasure.each,
      deliverySession: json['delivery_session'] != null
          ? DeliverySessionExtension.fromString(json['delivery_session'])
          : DeliverySession.both,
      status: json['status']?.toString(),
      specialNotes: json['special_notes'],
    );
  }
}

class StandingOrderLineRequest {
  final String skuId;
  final double quantity;
  final UnitOfMeasure unit;
  final DeliverySession deliverySession;
  final String? specialNotes;

  StandingOrderLineRequest({
    required this.skuId,
    required this.quantity,
    this.unit = UnitOfMeasure.each,
    this.deliverySession = DeliverySession.both,
    this.specialNotes,
  });

  Map<String, dynamic> toJson() => {
    'sku_id': skuId,
    'quantity': quantity,
    'unit': unit.value,
    'delivery_session': deliverySession.value,
    if (specialNotes != null && specialNotes!.isNotEmpty) 'special_notes': specialNotes,
  };
}

class StandingOrder {
  final String id;
  final String organizationId;
  final String supplyConfigurationId;
  final String scheduleName;
  final DeliverySession deliverySession;
  final List<String> deliveryDays;
  final DateTime? effectiveFrom;
  final DateTime? effectiveTo;
  final bool isSuspended;
  final String? suspensionReason;
  final String? specialNotes;
  final ScheduleStatus status;
  final List<StandingOrderLine> lines;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int version;

  StandingOrder({
    required this.id,
    required this.organizationId,
    required this.supplyConfigurationId,
    required this.scheduleName,
    this.deliverySession = DeliverySession.both,
    this.deliveryDays = const [],
    this.effectiveFrom,
    this.effectiveTo,
    this.isSuspended = false,
    this.suspensionReason,
    this.specialNotes,
    this.status = ScheduleStatus.active,
    this.lines = const [],
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
    this.version = 1,
  });

  factory StandingOrder.fromJson(Map<String, dynamic> json) {
    return StandingOrder(
      id: json['id']?.toString() ?? '',
      organizationId: json['organization_id']?.toString() ?? '',
      supplyConfigurationId: json['supply_configuration_id']?.toString() ?? '',
      scheduleName: json['schedule_name'] ?? '',
      deliverySession: json['delivery_session'] != null
          ? DeliverySessionExtension.fromString(json['delivery_session'])
          : DeliverySession.both,
      deliveryDays: _parseDays(json['delivery_days']),
      effectiveFrom: _parseDate(json['effective_from']),
      effectiveTo: _parseDate(json['effective_to']),
      isSuspended: json['is_suspended'] ?? false,
      suspensionReason: json['suspension_reason'],
      specialNotes: json['special_notes'],
      status: json['status'] != null
          ? ScheduleStatusExtension.fromString(json['status'])
          : ScheduleStatus.active,
      lines: json['lines'] != null
          ? (json['lines'] as List)
              .map((e) => StandingOrderLine.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: _parseDate(json['created_at']),
      createdBy: json['created_by']?.toString(),
      updatedAt: _parseDate(json['updated_at']),
      updatedBy: json['updated_by']?.toString(),
      version: json['version'] ?? 1,
    );
  }

  String get deliveryDaysLabel {
    if (deliveryDays.isEmpty) return 'Every day';
    final names = <String, String>{
      'MON': 'Mon',
      'TUE': 'Tue',
      'WED': 'Wed',
      'THU': 'Thu',
      'FRI': 'Fri',
      'SAT': 'Sat',
      'SUN': 'Sun',
    };
    return deliveryDays.map((d) => names[d.toUpperCase()] ?? d).join(', ');
  }
}

class StandingOrderCreateRequest {
  final String scheduleName;
  final DeliverySession deliverySession;
  final List<String> deliveryDays;
  final DateTime? effectiveFrom;
  final DateTime? effectiveTo;
  final String? specialNotes;
  final List<StandingOrderLineRequest> lines;

  StandingOrderCreateRequest({
    required this.scheduleName,
    this.deliverySession = DeliverySession.both,
    this.deliveryDays = const [],
    this.effectiveFrom,
    this.effectiveTo,
    this.specialNotes,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
    'schedule_name': scheduleName,
    'delivery_session': deliverySession.value,
    'delivery_days': _joinDays(deliveryDays),
    if (effectiveFrom != null) 'effective_from': _dateOnly(effectiveFrom),
    if (effectiveTo != null) 'effective_to': _dateOnly(effectiveTo),
    if (specialNotes != null && specialNotes!.isNotEmpty) 'special_notes': specialNotes,
    'lines': lines.map((e) => e.toJson()).toList(),
  };
}

class StandingOrderLifecycle {
  final String id;
  final ScheduleStatus status;
  final bool isSuspended;
  final String? suspensionReason;
  final int version;

  StandingOrderLifecycle({
    required this.id,
    this.status = ScheduleStatus.active,
    this.isSuspended = false,
    this.suspensionReason,
    this.version = 1,
  });

  factory StandingOrderLifecycle.fromJson(Map<String, dynamic> json) {
    return StandingOrderLifecycle(
      id: json['id']?.toString() ?? '',
      status: json['status'] != null
          ? ScheduleStatusExtension.fromString(json['status'])
          : ScheduleStatus.active,
      isSuspended: json['is_suspended'] ?? false,
      suspensionReason: json['suspension_reason'],
      version: json['version'] ?? 1,
    );
  }
}

// =============================================================================
// Daily Orders
// =============================================================================

class DailyOrderLine {
  final String? id;
  final String skuId;
  final double quantity;
  final UnitOfMeasure unit;
  final String? notes;

  DailyOrderLine({
    this.id,
    required this.skuId,
    this.quantity = 0,
    this.unit = UnitOfMeasure.each,
    this.notes,
  });

  factory DailyOrderLine.fromJson(Map<String, dynamic> json) {
    return DailyOrderLine(
      id: json['id']?.toString(),
      skuId: json['sku_id']?.toString() ?? '',
      quantity: _toDouble(json['quantity']),
      unit: json['unit'] != null
          ? UnitOfMeasureExtension.fromString(json['unit'])
          : UnitOfMeasure.each,
      notes: json['notes'],
    );
  }
}

class DailyOrderLineRequest {
  final String skuId;
  final double quantity;
  final UnitOfMeasure unit;
  final String? notes;

  DailyOrderLineRequest({
    required this.skuId,
    required this.quantity,
    this.unit = UnitOfMeasure.each,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'sku_id': skuId,
    'quantity': quantity,
    'unit': unit.value,
    if (notes != null && notes!.isNotEmpty) 'notes': notes,
  };
}

class DailyOrder {
  final String id;
  final String organizationId;
  final String supplyConfigurationId;
  final String retailerId;
  final DateTime? orderDate;
  final OrderSource source;
  final String? notes;
  final DailyOrderStatus status;
  final DateTime? confirmedAt;
  final String? confirmedBy;
  final List<DailyOrderLine> lines;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int version;

  DailyOrder({
    required this.id,
    required this.organizationId,
    required this.supplyConfigurationId,
    required this.retailerId,
    this.orderDate,
    this.source = OrderSource.manual,
    this.notes,
    this.status = DailyOrderStatus.draft,
    this.confirmedAt,
    this.confirmedBy,
    this.lines = const [],
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
    this.version = 1,
  });

  factory DailyOrder.fromJson(Map<String, dynamic> json) {
    return DailyOrder(
      id: json['id']?.toString() ?? '',
      organizationId: json['organization_id']?.toString() ?? '',
      supplyConfigurationId: json['supply_configuration_id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString() ?? '',
      orderDate: _parseDate(json['order_date']),
      source: json['source'] != null
          ? OrderSourceExtension.fromString(json['source'])
          : OrderSource.manual,
      notes: json['notes'],
      status: json['status'] != null
          ? DailyOrderStatusExtension.fromString(json['status'])
          : DailyOrderStatus.draft,
      confirmedAt: _parseDate(json['confirmed_at']),
      confirmedBy: json['confirmed_by']?.toString(),
      lines: json['lines'] != null
          ? (json['lines'] as List)
              .map((e) => DailyOrderLine.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: _parseDate(json['created_at']),
      createdBy: json['created_by']?.toString(),
      updatedAt: _parseDate(json['updated_at']),
      updatedBy: json['updated_by']?.toString(),
      version: json['version'] ?? 1,
    );
  }
}

class DailyOrderCreateRequest {
  final DateTime orderDate;
  final OrderSource source;
  final String? notes;
  final List<DailyOrderLineRequest> lines;

  DailyOrderCreateRequest({
    required this.orderDate,
    this.source = OrderSource.manual,
    this.notes,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
    'order_date': _dateOnly(orderDate),
    'source': source.value,
    if (notes != null && notes!.isNotEmpty) 'notes': notes,
    'lines': lines.map((e) => e.toJson()).toList(),
  };
}

class DailyOrderLifecycle {
  final String id;
  final DailyOrderStatus status;
  final DateTime? confirmedAt;
  final String? confirmedBy;
  final int version;

  DailyOrderLifecycle({
    required this.id,
    this.status = DailyOrderStatus.draft,
    this.confirmedAt,
    this.confirmedBy,
    this.version = 1,
  });

  factory DailyOrderLifecycle.fromJson(Map<String, dynamic> json) {
    return DailyOrderLifecycle(
      id: json['id']?.toString() ?? '',
      status: json['status'] != null
          ? DailyOrderStatusExtension.fromString(json['status'])
          : DailyOrderStatus.draft,
      confirmedAt: _parseDate(json['confirmed_at']),
      confirmedBy: json['confirmed_by']?.toString(),
      version: json['version'] ?? 1,
    );
  }
}

// =============================================================================
// Supply History
// =============================================================================

class SupplyHistory {
  final String id;
  final String organizationId;
  final String supplyConfigurationId;
  final ChangeType changeType;
  final Map<String, dynamic> previousValue;
  final Map<String, dynamic> newValue;
  final String? changeReason;
  final DateTime? changedAt;
  final String? changedBy;

  SupplyHistory({
    required this.id,
    required this.organizationId,
    required this.supplyConfigurationId,
    this.changeType = ChangeType.configurationRestored,
    this.previousValue = const {},
    this.newValue = const {},
    this.changeReason,
    this.changedAt,
    this.changedBy,
  });

  factory SupplyHistory.fromJson(Map<String, dynamic> json) {
    return SupplyHistory(
      id: json['id']?.toString() ?? '',
      organizationId: json['organization_id']?.toString() ?? '',
      supplyConfigurationId: json['supply_configuration_id']?.toString() ?? '',
      changeType: json['change_type'] != null
          ? ChangeTypeExtension.fromString(json['change_type'])
          : ChangeType.configurationRestored,
      previousValue: json['previous_value'] is Map<String, dynamic>
          ? json['previous_value']
          : const {},
      newValue: json['new_value'] is Map<String, dynamic>
          ? json['new_value']
          : const {},
      changeReason: json['change_reason'],
      changedAt: _parseDate(json['changed_at']),
      changedBy: json['changed_by']?.toString(),
    );
  }

  String get summary {
    final prev = previousValue['supply_model']?.toString();
    final next = newValue['supply_model']?.toString();
    if (prev != null && next != null && prev != next) {
      return '$prev → $next';
    }
    return newValue.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  }
}

// =============================================================================
// Action Requests
// =============================================================================

class OrderActionRequest {
  final String reason;

  OrderActionRequest({required this.reason});

  Map<String, dynamic> toJson() => {'reason': reason};
}
