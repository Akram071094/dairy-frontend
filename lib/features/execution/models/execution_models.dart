enum ExecutionStatus { pending, inProgress, completed, cancelled }

extension ExecutionStatusExtension on ExecutionStatus {
  String get value {
    switch (this) {
      case ExecutionStatus.pending:
        return 'pending';
      case ExecutionStatus.inProgress:
        return 'in_progress';
      case ExecutionStatus.completed:
        return 'completed';
      case ExecutionStatus.cancelled:
        return 'cancelled';
    }
  }

  static ExecutionStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ExecutionStatus.pending;
      case 'in_progress':
        return ExecutionStatus.inProgress;
      case 'completed':
        return ExecutionStatus.completed;
      case 'cancelled':
        return ExecutionStatus.cancelled;
      default:
        return ExecutionStatus.pending;
    }
  }
}

enum VisitStatus { pending, inProgress, completed, skipped }

extension VisitStatusExtension on VisitStatus {
  String get value {
    switch (this) {
      case VisitStatus.pending:
        return 'pending';
      case VisitStatus.inProgress:
        return 'in_progress';
      case VisitStatus.completed:
        return 'completed';
      case VisitStatus.skipped:
        return 'skipped';
    }
  }

  static VisitStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return VisitStatus.pending;
      case 'in_progress':
        return VisitStatus.inProgress;
      case 'completed':
        return VisitStatus.completed;
      case 'skipped':
        return VisitStatus.skipped;
      default:
        return VisitStatus.pending;
    }
  }
}

class Execution {
  final String id;
  final String manifestId;
  final String driverId;
  final String driverName;
  final ExecutionStatus status;
  final String deliverySession;
  final DateTime? manifestDate;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int totalVisits;
  final int completedVisits;
  final int skippedVisits;
  final double totalRevenue;
  final int totalReturns;

  Execution({
    required this.id,
    required this.manifestId,
    this.driverId = '',
    this.driverName = '',
    this.status = ExecutionStatus.pending,
    this.deliverySession = '',
    this.manifestDate,
    this.startedAt,
    this.completedAt,
    this.totalVisits = 0,
    this.completedVisits = 0,
    this.skippedVisits = 0,
    this.totalRevenue = 0,
    this.totalReturns = 0,
  });

  factory Execution.fromJson(Map<String, dynamic> json) {
    return Execution(
      id: json['id']?.toString() ?? '',
      manifestId: json['manifest_id']?.toString() ?? '',
      driverId: json['driver_id']?.toString() ?? '',
      driverName: json['driver_name'] ?? '',
      status: json['status'] != null
          ? ExecutionStatusExtension.fromString(json['status'])
          : ExecutionStatus.pending,
      deliverySession: json['delivery_session'] ?? '',
      manifestDate: json['manifest_date'] != null
          ? DateTime.parse(json['manifest_date'])
          : null,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      totalVisits: json['total_visits'] ?? 0,
      completedVisits: json['completed_visits'] ?? 0,
      skippedVisits: json['skipped_visits'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalReturns: json['total_returns'] ?? 0,
    );
  }
}

class ExecutionVisit {
  final String id;
  final String executionId;
  final String retailerId;
  final String retailerName;
  final VisitStatus status;
  final int visitOrder;
  final double? deliveredAmount;
  final double? collectedAmount;
  final int itemCount;
  final int returnCount;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? notes;

  ExecutionVisit({
    required this.id,
    required this.executionId,
    this.retailerId = '',
    this.retailerName = '',
    this.status = VisitStatus.pending,
    this.visitOrder = 0,
    this.deliveredAmount,
    this.collectedAmount,
    this.itemCount = 0,
    this.returnCount = 0,
    this.startedAt,
    this.completedAt,
    this.notes,
  });

  factory ExecutionVisit.fromJson(Map<String, dynamic> json) {
    return ExecutionVisit(
      id: json['id']?.toString() ?? '',
      executionId: json['execution_id']?.toString() ?? '',
      retailerId: json['retailer_id']?.toString() ?? '',
      retailerName: json['retailer_name'] ?? '',
      status: json['status'] != null
          ? VisitStatusExtension.fromString(json['status'])
          : VisitStatus.pending,
      visitOrder: json['visit_order'] ?? 0,
      deliveredAmount: json['delivered_amount'] != null
          ? (json['delivered_amount']).toDouble()
          : null,
      collectedAmount: json['collected_amount'] != null
          ? (json['collected_amount']).toDouble()
          : null,
      itemCount: json['item_count'] ?? 0,
      returnCount: json['return_count'] ?? 0,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      notes: json['notes'],
    );
  }
}

class ExecutionSummary {
  final int totalVisits;
  final int completedVisits;
  final int skippedVisits;
  final int pendingVisits;
  final double totalDelivered;
  final double totalCollected;
  final int totalReturns;
  final int totalExceptions;

  ExecutionSummary({
    this.totalVisits = 0,
    this.completedVisits = 0,
    this.skippedVisits = 0,
    this.pendingVisits = 0,
    this.totalDelivered = 0,
    this.totalCollected = 0,
    this.totalReturns = 0,
    this.totalExceptions = 0,
  });

  factory ExecutionSummary.fromJson(Map<String, dynamic> json) {
    return ExecutionSummary(
      totalVisits: json['total_visits'] ?? 0,
      completedVisits: json['completed_visits'] ?? 0,
      skippedVisits: json['skipped_visits'] ?? 0,
      pendingVisits: json['pending_visits'] ?? 0,
      totalDelivered: (json['total_delivered'] ?? 0).toDouble(),
      totalCollected: (json['total_collected'] ?? 0).toDouble(),
      totalReturns: json['total_returns'] ?? 0,
      totalExceptions: json['total_exceptions'] ?? 0,
    );
  }
}
