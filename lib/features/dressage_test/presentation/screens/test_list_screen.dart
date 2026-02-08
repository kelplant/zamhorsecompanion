import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/dressage_test.dart';
import '../../data/repositories/test_repository.dart';

class TestListScreen extends StatefulWidget {
  final TestCategory category;

  const TestListScreen({
    super.key,
    required this.category,
  });

  @override
  State<TestListScreen> createState() => _TestListScreenState();
}

class _TestListScreenState extends State<TestListScreen> {
  final TestRepository _repository = TestRepository();
  Map<String, List<DressageTest>>? _groupedTests;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTests();
  }

  Future<void> _loadTests() async {
    try {
      final grouped = await _repository.getTestsGroupedByLevel(widget.category);
      setState(() {
        _groupedTests = grouped;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDressage = widget.category == TestCategory.dressage;
    final categoryName = isDressage ? l10n.dressage : l10n.eventing;

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/tests'),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb
            Padding(
              padding: const EdgeInsets.all(16),
              child: _Breadcrumb(
                items: [l10n.mainMenu, l10n.tests, categoryName],
              ),
            ),

            // Content
            Expanded(
              child: _buildContent(isDressage),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isDressage) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Error loading tests',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadTests();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_groupedTests == null || _groupedTests!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No tests available',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _groupedTests!.length,
      itemBuilder: (context, index) {
        final level = _groupedTests!.keys.elementAt(index);
        final tests = _groupedTests![level]!;

        return _LevelSection(
          level: level,
          tests: tests,
          isDressage: isDressage,
          category: widget.category,
        );
      },
    );
  }
}

class _LevelSection extends StatelessWidget {
  final String level;
  final List<DressageTest> tests;
  final bool isDressage;
  final TestCategory category;

  const _LevelSection({
    required this.level,
    required this.tests,
    required this.isDressage,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Level header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDressage
                      ? AppTheme.primaryGreen.withOpacity(0.1)
                      : AppTheme.primaryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  level,
                  style: TextStyle(
                    color: isDressage ? AppTheme.primaryGreen : AppTheme.primaryOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${tests.length} test${tests.length > 1 ? 's' : ''}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        // Tests in this level
        ...tests.map((test) => _TestCard(
              test: test,
              isDressage: isDressage,
              onTap: () {
                final path = isDressage
                    ? '/tests/dressage/${test.id}'
                    : '/tests/eventing/${test.id}';
                context.push(path);
              },
            )),

        const SizedBox(height: 8),
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  final List<String> items;

  const _Breadcrumb({required this.items});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
            Text(
              items[i],
              style: TextStyle(
                color: i == items.length - 1
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[600],
                fontWeight:
                    i == items.length - 1 ? FontWeight.w600 : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  final DressageTest test;
  final bool isDressage;
  final VoidCallback onTap;

  const _TestCard({
    required this.test,
    required this.isDressage,
    required this.onTap,
  });

  String _getLevelAbbreviation(String level) {
    if (level.toLowerCase().contains('training')) return 'TR';
    if (level.toLowerCase().contains('first')) return '1';
    if (level.toLowerCase().contains('second')) return '2';
    if (level.toLowerCase().contains('third')) return '3';
    if (level.toLowerCase().contains('fourth')) return '4';
    if (level.toLowerCase().contains('be80') || level.toLowerCase().contains('ev80')) return '80';
    if (level.toLowerCase().contains('be90') || level.toLowerCase().contains('ev90')) return '90';
    if (level.toLowerCase().contains('be100') || level.toLowerCase().contains('ev100')) return '100';
    if (level.toLowerCase().contains('be105')) return '105';
    if (level.toLowerCase().contains('pony')) return 'P';
    return level.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = isDressage ? AppTheme.primaryGreen : AppTheme.primaryOrange;
    final arenaSize = test.arenaSize.isLarge ? '20x60m' : '20x40m';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Level badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _getLevelAbbreviation(test.level),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Test info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      test.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _InfoChip(
                          icon: Icons.calendar_today,
                          label: test.year.toString(),
                        ),
                        _InfoChip(
                          icon: Icons.straighten,
                          label: arenaSize,
                        ),
                        _InfoChip(
                          icon: Icons.format_list_numbered,
                          label: '${test.movements.length} mov.',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
