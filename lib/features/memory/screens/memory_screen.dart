import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/memory/models/memory_models.dart';
import 'package:dairy_frontend/features/memory/providers/memory_provider.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  String _activeTab = 'observations';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemoryProvider>().loadObservations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _switchTab(String tab) {
    setState(() => _activeTab = tab);
    final provider = context.read<MemoryProvider>();
    switch (tab) {
      case 'observations':
        provider.loadObservations();
        break;
      case 'patterns':
        provider.loadPatterns();
        break;
      case 'decisions':
        provider.loadDecisions();
        break;
      case 'knowledge':
        if (_searchController.text.isNotEmpty) {
          provider.searchKnowledge(_searchController.text);
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131A17),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Operational Memory',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () => _switchTab(_activeTab),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildTabBar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F), width: 1)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search knowledge base...',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.3), size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: Color(0xFF5A8066), size: 18),
                  onPressed: () {
                    _searchController.clear();
                    context.read<MemoryProvider>().clearSearch();
                    _switchTab(_activeTab);
                  },
                )
              : null,
          filled: true,
          fillColor: const Color(0xFF19251F),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1A241F)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1A241F)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF0E7C66)),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onSubmitted: (value) {
          if (value.isNotEmpty) {
            setState(() => _activeTab = 'knowledge');
            context.read<MemoryProvider>().searchKnowledge(value);
          }
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F), width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _tabButton('Observations', 'observations'),
            const SizedBox(width: 8),
            _tabButton('Patterns', 'patterns'),
            const SizedBox(width: 8),
            _tabButton('Decisions', 'decisions'),
            const SizedBox(width: 8),
            _tabButton('Knowledge', 'knowledge'),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label, String tab) {
    final isActive = _activeTab == tab;
    return GestureDetector(
      onTap: () => _switchTab(tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1E3A2C) : const Color(0xFF19251F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? const Color(0xFF234B36) : const Color(0xFF1A241F)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF6EDC9E) : const Color(0xFF5A8066),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_activeTab) {
      case 'patterns':
        return _buildPatternsList();
      case 'decisions':
        return _buildDecisionsList();
      case 'knowledge':
        return _buildKnowledgeList();
      default:
        return _buildObservationsList();
    }
  }

  Widget _buildObservationsList() {
    return Consumer<MemoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.observations.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.error != null && provider.observations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                const SizedBox(height: 16),
                Text(provider.error!, style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14), textAlign: TextAlign.center),
              ],
            ),
          );
        }
        if (provider.observations.isEmpty) {
          return _emptyState(Icons.psychology_rounded, 'No Observations', 'Business observations will appear here.');
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadObservations(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.observations.length,
            itemBuilder: (context, index) => _buildObservationCard(provider.observations[index]),
          ),
        );
      },
    );
  }

  Widget _buildObservationCard(BusinessObservation obs) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A241F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF4FC3F7).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  (obs.observationType?.value ?? 'general').toUpperCase(),
                  style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFF1E3A2C), borderRadius: BorderRadius.circular(4)),
                child: Text(
                  '${(obs.confidence * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(color: Color(0xFF6EDC9E), fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              if (obs.entityType != null)
                Text(obs.entityType!.value, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 10)),
            ],
          ),
          const SizedBox(height: 10),
          Text(obs.observation, style: const TextStyle(color: Colors.white, fontSize: 13)),
          if (obs.createdAt != null) ...[
            const SizedBox(height: 8),
            Text(
              '${obs.createdAt!.day}/${obs.createdAt!.month}/${obs.createdAt!.year}',
              style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPatternsList() {
    return Consumer<MemoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.patterns.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.patterns.isEmpty) {
          return _emptyState(Icons.timeline_rounded, 'No Patterns', 'Detected business patterns will appear here.');
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadPatterns(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.patterns.length,
            itemBuilder: (context, index) {
              final p = provider.patterns[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131A17),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF1A241F)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFFFB74D).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                          child: Text(p.patternType.toUpperCase(), style: const TextStyle(color: Color(0xFFFFB74D), fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                        if (p.frequency != null) ...[
                          const SizedBox(width: 6),
                          Text(p.frequency!.value, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 10)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(p.pattern, style: const TextStyle(color: Colors.white, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('Observed ${p.observationCount} times', style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDecisionsList() {
    return Consumer<MemoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.decisions.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.decisions.isEmpty) {
          return _emptyState(Icons.gavel_rounded, 'No Decisions', 'Manager decisions will appear here.');
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadDecisions(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.decisions.length,
            itemBuilder: (context, index) {
              final d = provider.decisions[index];
              final outcomeColor = _decisionColor(d.outcome);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131A17),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF1A241F)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: outcomeColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            d.decisionType.toUpperCase(),
                            style: TextStyle(color: outcomeColor, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Spacer(),
                        if (d.decisionDate != null)
                          Text(
                            '${d.decisionDate!.day}/${d.decisionDate!.month}/${d.decisionDate!.year}',
                            style: const TextStyle(color: Color(0xFF5A8066), fontSize: 10),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(d.decision, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    if (d.rationale != null) ...[
                      const SizedBox(height: 4),
                      Text(d.rationale!, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildKnowledgeList() {
    return Consumer<MemoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.knowledgeList.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.knowledgeList.isEmpty) {
          return _emptyState(Icons.menu_book_rounded, 'No Knowledge', 'Search above to find knowledge entries.');
        }

        return RefreshIndicator(
          onRefresh: () async {},
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.knowledgeList.length,
            itemBuilder: (context, index) {
              final k = provider.knowledgeList[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131A17),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF1A241F)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k['entity_type']?.toString() ?? 'Unknown',
                      style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      k['knowledge_summary']?.toString() ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(title, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
        ],
      ),
    );
  }

  Color _decisionColor(DecisionOutcome? outcome) {
    switch (outcome) {
      case DecisionOutcome.positive:
        return const Color(0xFF6EDC9E);
      case DecisionOutcome.negative:
        return const Color(0xFFEF5350);
      case DecisionOutcome.neutral:
        return const Color(0xFF5A8066);
      case null:
        return const Color(0xFF5A8066);
    }
  }
}
