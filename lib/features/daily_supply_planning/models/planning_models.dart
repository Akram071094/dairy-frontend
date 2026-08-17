enum PlanningStatus { draft, generated, reviewed, approved, completed, archived, cancelled }

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final parsed = DateTime.tryParse(value.toString());
  return parsed;
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 0;
    return double.tryParse(trimmed) ?? 0;
  }
  return 0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 0;
    return int.tryParse(trimmed) ?? 0;
  }
  return 0;
}
extension PlanningStatusExtension on PlanningStatus {
  String get value {
    switch (this) {
      case PlanningStatus.draft: return 'draft';
      case PlanningStatus.generated: return 'generated';
      case PlanningStatus.reviewed: return 'reviewed';
      case PlanningStatus.approved: return 'approved';
      case PlanningStatus.completed: return 'completed';
      case PlanningStatus.archived: return 'archived';
      case PlanningStatus.cancelled: return 'cancelled';
    }
  }

  static PlanningStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'draft': return PlanningStatus.draft;
      case 'generated': return PlanningStatus.generated;
      case 'reviewed': return PlanningStatus.reviewed;
      case 'approved': return PlanningStatus.approved;
      case 'completed': return PlanningStatus.completed;
      case 'archived': return PlanningStatus.archived;
      case 'cancelled': return PlanningStatus.cancelled;
      default: return PlanningStatus.draft;
    }
  }
}

class PlanningBatch {
  final String id;
  final String organizationId;
  final DateTime planningDate;
  final String planningSession;
  final PlanningStatus status;
  final int totalRetailers;
  final int totalItems;
  final int totalExceptions;
  final String? notes;
  final DateTime? generatedAt;
  final String? generatedBy;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final DateTime? approvedAt;
  final String? approvedBy;
  final DateTime? regeneratedAt;
  final String? regeneratedBy;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final String? cancellationReason;
  final DateTime createdAt;
  final int version;

  PlanningBatch({
    required this.id,
    required this.organizationId,
    required this.planningDate,
    required this.planningSession,
    required this.status,
    required this.totalRetailers,
    required this.totalItems,
    required this.totalExceptions,
    this.notes,
    this.generatedAt,
    this.generatedBy,
    this.reviewedAt,
    this.reviewedBy,
    this.approvedAt,
    this.approvedBy,
    this.regeneratedAt,
    this.regeneratedBy,
    this.cancelledAt,
    this.cancelledBy,
    this.cancellationReason,
    required this.createdAt,
    required this.version,
  });

  factory PlanningBatch.fromJson(Map<String, dynamic> json) {
    return PlanningBatch(
      id: json['id']?.toString() ?? '',
      organizationId: json['organization_id']?.toString() ?? '',
      planningDate: _toDateTime(json['planning_date']) ?? DateTime.now(),
      planningSession: json['planning_session']?.toString() ?? '',
      status: PlanningStatusExtension.fromString(json['status']?.toString() ?? ''),
      totalRetailers: _toInt(json['total_retailers']),
      totalItems: _toInt(json['total_items']),
      totalExceptions: _toInt(json['total_exceptions']),
      notes: json['notes'],
      generatedAt: _toDateTime(json['generated_at']),
      generatedBy: json['generated_by'],
      reviewedAt: _toDateTime(json['reviewed_at']),
      reviewedBy: json['reviewed_by'],
      approvedAt: _toDateTime(json['approved_at']),
      approvedBy: json['approved_by'],
      regeneratedAt: _toDateTime(json['regenerated_at']),
      regeneratedBy: json['regenerated_by'],
      cancelledAt: _toDateTime(json['cancelled_at']),
      cancelledBy: json['cancelled_by'],
      cancellationReason: json['cancellation_reason'] ?? json['reason'],
      createdAt: _toDateTime(json['created_at']) ?? DateTime.now(),
      version: _toInt(json['version'] ?? 1),
    );
  }

  Map<String, dynamic> toJson() => {

    'id': id,
    'organization_id': organizationId,
    'planning_date': planningDate.toIso8601String().split('T')[0],
    'planning_session': planningSession,
    'status': status.value,
    'total_retailers': totalRetailers,
    'total_items': totalItems,
    'total_exceptions': totalExceptions,
    if (notes != null) 'notes': notes,
    if (generatedAt != null) 'generated_at': generatedAt!.toIso8601String(),
    if (generatedBy != null) 'generated_by': generatedBy,
    if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
    if (reviewedBy != null) 'reviewed_by': reviewedBy,
    if (approvedAt != null) 'approved_at': approvedAt!.toIso8601String(),
    if (approvedBy != null) 'approved_by': approvedBy,
    if (regeneratedAt != null) 'regenerated_at': regeneratedAt!.toIso8601String(),
    if (regeneratedBy != null) 'regenerated_by': regeneratedBy,
    if (cancelledAt != null) 'cancelled_at': cancelledAt!.toIso8601String(),
    if (cancelledBy != null) 'cancelled_by': cancelledBy,
    if (cancellationReason != null) 'cancellation_reason': cancellationReason,
    'created_at': createdAt.toIso8601String(),
    'version': version,
  };
}

class DeliveryManifest {
  final String id;
  final String planningBatchId;
  final DateTime manifestDate;
  final String status;
  final int totalRetailers;
  final int totalItems;
  final double totalQuantity;
  final List<ManifestItem> items;
  final DateTime createdAt;
  final int version;

  DeliveryManifest({
    required this.id,
    required this.planningBatchId,
    required this.manifestDate,
    required this.status,
    required this.totalRetailers,
    required this.totalItems,
    required this.totalQuantity,
    required this.items,
    required this.createdAt,
    required this.version,
  });

  factory DeliveryManifest.fromJson(Map<String, dynamic> json) {
    return DeliveryManifest(
      id: json['id']?.toString() ?? '',
      planningBatchId: json['planning_batch_id']?.toString() ?? '',
      manifestDate: _toDateTime(json['manifest_date']) ?? DateTime.now(),
      status: json['status']?.toString() ?? '',
      totalRetailers: _toInt(json['total_retailers']),
      totalItems: _toInt(json['total_items']),
      totalQuantity: _toDouble(json['total_quantity']),
      items: (json['items'] as List? ?? []).map((e) => ManifestItem.fromJson(e)).toList(),
      createdAt: _toDateTime(json['created_at']) ?? DateTime.now(),
      version: _toInt(json['version'] ?? 1),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'planning_batch_id': planningBatchId,
    'manifest_date': manifestDate.toIso8601String().split('T')[0],
    'status': status,
    'total_retailers': totalRetailers,
    'total_items': totalItems,
    'total_quantity': totalQuantity,
    'items': items.map((e) => e.toJson()).toList(),
    'created_at': createdAt.toIso8601String(),
    'version': version,
  };
}

class ManifestItem {
  final String id;
  final String manifestId;
  final String retailerId;
  final String retailerName;
  final String deliverySession;
  final String skuId;
  final String skuName;
  final double quantity;
  final double? originalQuantity;
  final double? modifiedQuantity;
  final String? modificationReason;
  final String unit;
  final String supplyModel;
  final String source;
  final String status;
  final int sortOrder;

  ManifestItem({
    required this.id,
    required this.manifestId,
    required this.retailerId,
    required this.retailerName,
    required this.deliverySession,
    required this.skuId,
    required this.skuName,
    required this.quantity,
    this.originalQuantity,
    this.modifiedQuantity,
    this.modificationReason,
    required this.unit,
    required this.supplyModel,
    required this.source,
    required this.status,
    required this.sortOrder,
  });

  factory ManifestItem.fromJson(Map<String, dynamic> json) {
    return ManifestItem(
      id: json['id']?.toString() ?? '',
      manifestId: json['manifest_id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString() ?? '',
      retailerName: json['retailer_name']?.toString() ?? '',
      deliverySession: json['delivery_session']?.toString() ?? '',
      skuId: json['sku_id']?.toString() ?? '',
      skuName: json['sku_name']?.toString() ?? '',
      quantity: _toDouble(json['quantity']),
      originalQuantity: json['original_quantity'] != null ? _toDouble(json['original_quantity']) : null,
      modifiedQuantity: json['modified_quantity'] != null ? _toDouble(json['modified_quantity']) : null,
      modificationReason: json['modification_reason'],
      unit: json['unit']?.toString() ?? '',
      supplyModel: json['supply_model']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      sortOrder: _toInt(json['sort_order']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'manifest_id': manifestId,
    'retailer_id': retailerId,
    'retailer_name': retailerName,
    'delivery_session': deliverySession,
    'sku_id': skuId,
    'sku_name': skuName,
    'quantity': quantity,
    if (originalQuantity != null) 'original_quantity': originalQuantity,
    if (modifiedQuantity != null) 'modified_quantity': modifiedQuantity,
    if (modificationReason != null) 'modification_reason': modificationReason,
    'unit': unit,
    'supply_model': supplyModel,
    'source': source,
    'status': status,
    'sort_order': sortOrder,
  };
}

class PlanningSummary {
  final String id;
  final String planningBatchId;
  final DateTime summaryDate;
  final int totalRetailers;
  final int totalItems;
  final double totalQuantity;
  final int standingOrderRetailers;
  final int dailyOrderRetailers;
  final int routeSalesRetailers;
  final int hybridRetailers;
  final int morningItems;
  final int eveningItems;
  final int totalExceptions;
  final int warningExceptions;
  final int errorExceptions;
  final DateTime createdAt;

  PlanningSummary({
    required this.id,
    required this.planningBatchId,
    required this.summaryDate,
    required this.totalRetailers,
    required this.totalItems,
    required this.totalQuantity,
    required this.standingOrderRetailers,
    required this.dailyOrderRetailers,
    required this.routeSalesRetailers,
    required this.hybridRetailers,
    required this.morningItems,
    required this.eveningItems,
    required this.totalExceptions,
    required this.warningExceptions,
    required this.errorExceptions,
    required this.createdAt,
  });

  factory PlanningSummary.fromJson(Map<String, dynamic> json) {
    return PlanningSummary(
      id: json['id']?.toString() ?? '',
      planningBatchId: json['planning_batch_id']?.toString() ?? '',
      summaryDate: _toDateTime(json['summary_date']) ?? DateTime.now(),
      totalRetailers: _toInt(json['total_retailers']),
      totalItems: _toInt(json['total_items']),
      totalQuantity: _toDouble(json['total_quantity']),
      standingOrderRetailers: _toInt(json['standing_order_retailers']),
      dailyOrderRetailers: _toInt(json['daily_order_retailers']),
      routeSalesRetailers: _toInt(json['route_sales_retailers']),
      hybridRetailers: _toInt(json['hybrid_retailers']),
      morningItems: _toInt(json['morning_items']),
      eveningItems: _toInt(json['evening_items']),
      totalExceptions: _toInt(json['total_exceptions']),
      warningExceptions: _toInt(json['warning_exceptions']),
      errorExceptions: _toInt(json['error_exceptions']),
      createdAt: _toDateTime(json['created_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'planning_batch_id': planningBatchId,
    'summary_date': summaryDate.toIso8601String().split('T')[0],
    'total_retailers': totalRetailers,
    'total_items': totalItems,
    'total_quantity': totalQuantity,
    'standing_order_retailers': standingOrderRetailers,
    'daily_order_retailers': dailyOrderRetailers,
    'route_sales_retailers': routeSalesRetailers,
    'hybrid_retailers': hybridRetailers,
    'morning_items': morningItems,
    'evening_items': eveningItems,
    'total_exceptions': totalExceptions,
    'warning_exceptions': warningExceptions,
    'error_exceptions': errorExceptions,
    'created_at': createdAt.toIso8601String(),
  };
}

class PlanningException {
  final String id;
  final String planningBatchId;
  final String exceptionType;
  final String severity;
  final String entityType;
  final String entityId;
  final String retailerId;
  final String exceptionMessage;
  final String status;
  final String? resolutionNotes;
  final String? resolvedBy;
  final DateTime? resolvedAt;
  final int version;
  final DateTime createdAt;

  PlanningException({
    required this.id,
    required this.planningBatchId,
    required this.exceptionType,
    required this.severity,
    required this.entityType,
    required this.entityId,
    this.retailerId = '',
    required this.exceptionMessage,
    required this.status,
    this.resolutionNotes,
    this.resolvedBy,
    this.resolvedAt,
    this.version = 1,
    required this.createdAt,
  });

  factory PlanningException.fromJson(Map<String, dynamic> json) {
    return PlanningException(
      id: json['id']?.toString() ?? '',
      planningBatchId: json['planning_batch_id']?.toString() ?? '',
      exceptionType: json['exception_type']?.toString() ?? '',
      severity: json['severity']?.toString() ?? '',
      entityType: json['entity_type']?.toString() ?? '',
      entityId: json['entity_id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString() ?? '',
      exceptionMessage: json['exception_message']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      resolutionNotes: json['resolution_notes'],
      resolvedBy: json['resolved_by'],
      resolvedAt: _toDateTime(json['resolved_at']),
      version: _toInt(json['version'] ?? 1),
      createdAt: _toDateTime(json['created_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'planning_batch_id': planningBatchId,
    'exception_type': exceptionType,
    'severity': severity,
    'entity_type': entityType,
    'entity_id': entityId,
    if (retailerId.isNotEmpty) 'retailer_id': retailerId,
    'exception_message': exceptionMessage,
    'status': status,
    if (resolutionNotes != null) 'resolution_notes': resolutionNotes,
    if (resolvedBy != null) 'resolved_by': resolvedBy,
    if (resolvedAt != null) 'resolved_at': resolvedAt!.toIso8601String(),
    'version': version,
    'created_at': createdAt.toIso8601String(),
  };
}

class GeneratePlanningRequest {
  final DateTime planningDate;
  final String planningSession;
  final String? notes;

  GeneratePlanningRequest({
    required this.planningDate,
    required this.planningSession,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'planning_date': planningDate.toIso8601String().split('T')[0],
    'planning_session': planningSession,
    if (notes != null) 'notes': notes,
  };
}

class ReviewPlanningRequest {
  final String? notes;

  ReviewPlanningRequest({this.notes});

  Map<String, dynamic> toJson() => {
    if (notes != null) 'notes': notes,
  };
}

class ApprovePlanningRequest {
  final String? notes;

  ApprovePlanningRequest({this.notes});

  Map<String, dynamic> toJson() => {
    if (notes != null) 'notes': notes,
  };
}

class RegeneratePlanningRequest {
  final String? notes;

  RegeneratePlanningRequest({this.notes});

  Map<String, dynamic> toJson() => {
    if (notes != null) 'notes': notes,
  };
}

class CancelPlanningRequest {
  final String reason;

  CancelPlanningRequest({required this.reason});

  Map<String, dynamic> toJson() => {
    'reason': reason,
  };
}

class ModifyManifestItemRequest {
  final double? modifiedQuantity;
  final String? modificationReason;

  ModifyManifestItemRequest({
    this.modifiedQuantity,
    this.modificationReason,
  });

  Map<String, dynamic> toJson() => {
    if (modifiedQuantity != null) 'modified_quantity': modifiedQuantity,
    if (modificationReason != null) 'modification_reason': modificationReason,
  };
}

class ResolveExceptionRequest {
  final String resolutionNotes;
  final String status;

  ResolveExceptionRequest({required this.resolutionNotes, this.status = 'RESOLVED'});

  Map<String, dynamic> toJson() => {
    'resolution_notes': resolutionNotes,
    'status': status,
  };
}

class PlanningResult {
  final DeliveryManifest manifest;
  final PlanningSummary summary;
  final List<PlanningException> exceptions;

  PlanningResult({
    required this.manifest,
    required this.summary,
    required this.exceptions,
  });

  factory PlanningResult.fromJson(Map<String, dynamic> json) {
    return PlanningResult(
      manifest: DeliveryManifest.fromJson(json['manifest'] as Map<String, dynamic>),
      summary: PlanningSummary.fromJson(json['summary'] as Map<String, dynamic>),
      exceptions: (json['exceptions'] as List).map((e) => PlanningException.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class PlanningResponseEnvelope {
  final bool success;
  final PlanningData data;
  final Map<String, dynamic>? metadata;
  final String? message;
  final String? timestamp;
  final String? requestId;

  PlanningResponseEnvelope({
    required this.success,
    required this.data,
    this.metadata,
    this.message,
    this.timestamp,
    this.requestId,
  });

  factory PlanningResponseEnvelope.fromJson(Map<String, dynamic> json) {
    return PlanningResponseEnvelope(
      success: json['success'] ?? false,
      data: PlanningData.fromJson(json['data'] as Map<String, dynamic>),
      metadata: json['metadata'] as Map<String, dynamic>?,
      message: json['message'],
      timestamp: json['timestamp'],
      requestId: json['request_id'],
    );
  }
}

class PlanningData {
  final DeliveryManifest manifest;
  final PlanningSummary summary;
  final List<PlanningException> exceptions;

  PlanningData({
    required this.manifest,
    required this.summary,
    required this.exceptions,
  });

  factory PlanningData.fromJson(Map<String, dynamic> json) {
    return PlanningData(
      manifest: DeliveryManifest.fromJson(json['manifest'] as Map<String, dynamic>),
      summary: PlanningSummary.fromJson(json['summary'] as Map<String, dynamic>),
      exceptions: (json['exceptions'] as List).map((e) => PlanningException.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
