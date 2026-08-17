enum RecommendationDomain { stock, collections }

extension RecommendationDomainExtension on RecommendationDomain {
  String get value {
    switch (this) {
      case RecommendationDomain.stock:
        return 'stock';
      case RecommendationDomain.collections:
        return 'collections';
    }
  }

  static RecommendationDomain fromString(String value) {
    switch (value) {
      case 'stock':
        return RecommendationDomain.stock;
      case 'collections':
        return RecommendationDomain.collections;
      default:
        return RecommendationDomain.stock;
    }
  }

  String get displayName {
    switch (this) {
      case RecommendationDomain.stock:
        return 'Stock Replenishment';
      case RecommendationDomain.collections:
        return 'Collections Follow-up';
    }
  }
}

class RecommendationDomainInfo {
  final RecommendationDomain domain;
  final String description;

  RecommendationDomainInfo({
    required this.domain,
    required this.description,
  });

  factory RecommendationDomainInfo.fromJson(Map<String, dynamic> json) {
    return RecommendationDomainInfo(
      domain: RecommendationDomainExtension.fromString(json['domain'] ?? ''),
      description: json['description'] ?? '',
    );
  }
}

class RecommendationItem {
  final String itemId;
  final String label;
  final double score;
  final String reason;

  RecommendationItem({
    required this.itemId,
    required this.label,
    required this.score,
    this.reason = '',
  });

  factory RecommendationItem.fromJson(Map<String, dynamic> json) {
    return RecommendationItem(
      itemId: json['item_id']?.toString() ?? '',
      label: json['label'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      reason: json['reason'] ?? '',
    );
  }
}

class RecommendationResponse {
  final String organizationId;
  final RecommendationDomain domain;
  final DateTime? generatedAt;
  final List<RecommendationItem> recommendations;

  RecommendationResponse({
    required this.organizationId,
    required this.domain,
    this.generatedAt,
    this.recommendations = const [],
  });

  factory RecommendationResponse.fromJson(Map<String, dynamic> json) {
    return RecommendationResponse(
      organizationId: json['organization_id']?.toString() ?? '',
      domain: RecommendationDomainExtension.fromString(json['domain'] ?? ''),
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'])
          : null,
      recommendations: (json['recommendations'] as List?)
              ?.map((e) => RecommendationItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}