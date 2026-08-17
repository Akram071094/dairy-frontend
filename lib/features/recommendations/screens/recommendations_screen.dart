import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/recommendations/providers/recommendation_provider.dart';
import 'package:dairy_frontend/features/recommendations/models/recommendation_models.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  RecommendationDomain _selectedDomain = RecommendationDomain.stock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final provider = context.read<RecommendationProvider>();
    provider.loadDomains();
    _loadStoredRecommendations();
  }

  void _loadStoredRecommendations() {
    final authProvider = context.read<AuthProvider>();
    final orgId = authProvider.organizationId;
    if (orgId != null) {
      context.read<RecommendationProvider>().loadStoredRecommendations(
        organizationId: orgId,
        domain: _selectedDomain.value,
      );
    }
  }

  void _generateRecommendations() {
    final authProvider = context.read<AuthProvider>();
    final orgId = authProvider.organizationId;
    if (orgId != null) {
      context.read<RecommendationProvider>().generateRecommendations(
        organizationId: orgId,
        domain: _selectedDomain.value,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Recommendations',
          style: AppTypography.h3.copyWith(color: AppColors.text),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStoredRecommendations,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDomainSelector(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildDomainSelector() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<RecommendationDomain>(
                  segments: provider.domains.map((domain) {
                    return ButtonSegment<RecommendationDomain>(
                      value: domain.domain,
                      label: Text(domain.domain.displayName),
                    );
                  }).toList(),
                  selected: {_selectedDomain},
                  onSelectionChanged: (Set<RecommendationDomain> selected) {
                    setState(() {
                      _selectedDomain = selected.first;
                    });
                    _loadStoredRecommendations();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.primary;
                      }
                      return AppColors.surface;
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.textOnPrimary;
                      }
                      return AppColors.text;
                    }),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: provider.isLoading ? null : _generateRecommendations,
                icon: provider.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Generate'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return Consumer<RecommendationProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.recommendations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: 16),
                Text(
                  provider.error!,
                  style: AppTypography.body.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loadStoredRecommendations,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (provider.recommendations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  size: 64,
                  color: AppColors.textSecondary.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 16),
                Text(
                  'No Recommendations',
                  style: AppTypography.h2.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Generate recommendations to see insights for your organization.',
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return _buildRecommendationsList(provider);
      },
    );
  }

  Widget _buildRecommendationsList(RecommendationProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.recommendations.length,
      itemBuilder: (context, index) {
        final item = provider.recommendations[index];
        return _buildRecommendationCard(item, index);
      },
    );
  }

  Widget _buildRecommendationCard(RecommendationItem item, int index) {
    final scorePercentage = (item.score * 100).toInt();
    final scoreColor = item.score >= 0.7
        ? AppColors.success
        : item.score >= 0.4
            ? AppColors.warning
            : AppColors.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTypography.h4.copyWith(color: AppColors.text),
                  ),
                ),
                _buildScoreBadge(scorePercentage, scoreColor),
              ],
            ),
            if (item.reason.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                item.reason,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Item ID: ${item.itemId}',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBadge(int scorePercentage, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$scorePercentage%',
        style: AppTypography.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}