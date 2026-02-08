import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/dressage_test.dart';
import '../../../../core/router/app_router.dart';

/// Repository for loading and managing dressage/eventing tests
class TestRepository {
  static final TestRepository _instance = TestRepository._internal();
  factory TestRepository() => _instance;
  TestRepository._internal();

  List<DressageTest>? _dressageTests;
  List<DressageTest>? _eventingTests;
  bool _isLoaded = false;

  // Known test files - updated when new tests are added
  static const List<String> _dressageTestFiles = [
    'assets/tests/dressage/usdf_training_1.json',
    'assets/tests/dressage/usdf_training_2.json',
    'assets/tests/dressage/usdf_training_3.json',
    'assets/tests/dressage/usdf_first_1.json',
    'assets/tests/dressage/usdf_first_2.json',
    'assets/tests/dressage/usdf_first_3.json',
    'assets/tests/dressage/usdf_second_1.json',
    'assets/tests/dressage/usdf_second_2.json',
    'assets/tests/dressage/usdf_second_3.json',
  ];

  static const List<String> _eventingTestFiles = [
    'assets/tests/eventing/be80_2016.json',
    'assets/tests/eventing/be90_2016.json',
    'assets/tests/eventing/be100_107_2016.json',
    'assets/tests/eventing/pony_ev80_1.json',
    'assets/tests/eventing/pony_ev80_2.json',
    'assets/tests/eventing/pony_ev90_1.json',
    'assets/tests/eventing/pony_ev90_2.json',
  ];

  /// Reset cache (useful for testing)
  void resetCache() {
    _dressageTests = null;
    _eventingTests = null;
    _isLoaded = false;
  }

  /// Load all tests from assets
  Future<void> loadTests() async {
    if (_isLoaded) return;

    _dressageTests = await _loadTestsFromList(_dressageTestFiles);
    _eventingTests = await _loadTestsFromList(_eventingTestFiles);
    _isLoaded = true;
  }

  Future<List<DressageTest>> _loadTestsFromList(List<String> testFiles) async {
    final List<DressageTest> tests = [];

    for (final filePath in testFiles) {
      try {
        final jsonString = await rootBundle.loadString(filePath);
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        tests.add(DressageTest.fromJson(jsonData));
      } catch (e) {
        // Skip files that fail to load
        print('Error loading test from $filePath: $e');
      }
    }

    // Sort by level and test number
    tests.sort((a, b) {
      final levelCompare = _getLevelOrder(a.level).compareTo(_getLevelOrder(b.level));
      if (levelCompare != 0) return levelCompare;
      return a.name.compareTo(b.name);
    });

    return tests;
  }

  int _getLevelOrder(String level) {
    final levelLower = level.toLowerCase();
    if (levelLower.contains('training') || levelLower.contains('intro')) return 0;
    if (levelLower.contains('first') || levelLower.contains('preliminary')) return 1;
    if (levelLower.contains('second') || levelLower.contains('novice')) return 2;
    if (levelLower.contains('third') || levelLower.contains('elementary')) return 3;
    if (levelLower.contains('fourth') || levelLower.contains('medium')) return 4;
    if (levelLower.contains('be80') || levelLower.contains('ev80')) return 0;
    if (levelLower.contains('be90') || levelLower.contains('ev90')) return 1;
    if (levelLower.contains('be100') || levelLower.contains('ev100')) return 2;
    if (levelLower.contains('be105')) return 3;
    if (levelLower.contains('be110')) return 4;
    if (levelLower.contains('pony')) return 10;
    return 99;
  }

  /// Get all dressage tests
  Future<List<DressageTest>> getDressageTests() async {
    await loadTests();
    return _dressageTests ?? [];
  }

  /// Get all eventing tests
  Future<List<DressageTest>> getEventingTests() async {
    await loadTests();
    return _eventingTests ?? [];
  }

  /// Get tests by category
  Future<List<DressageTest>> getTestsByCategory(TestCategory category) async {
    await loadTests();
    switch (category) {
      case TestCategory.dressage:
        return _dressageTests ?? [];
      case TestCategory.eventing:
        return _eventingTests ?? [];
    }
  }

  /// Get a single test by ID
  Future<DressageTest?> getTestById(String testId, TestCategory category) async {
    final tests = await getTestsByCategory(category);
    try {
      return tests.firstWhere((t) => t.id == testId);
    } catch (e) {
      return null;
    }
  }

  /// Group tests by level
  Future<Map<String, List<DressageTest>>> getTestsGroupedByLevel(TestCategory category) async {
    final tests = await getTestsByCategory(category);
    final Map<String, List<DressageTest>> grouped = {};

    for (final test in tests) {
      final level = test.level;
      if (!grouped.containsKey(level)) {
        grouped[level] = [];
      }
      grouped[level]!.add(test);
    }

    return grouped;
  }

  /// Get test metadata for list display
  List<TestMetadata> getTestMetadataList(List<DressageTest> tests) {
    return tests.map((t) => TestMetadata(
      id: t.id,
      name: t.name,
      level: t.level,
      year: t.year,
      movementCount: t.movements.length,
      arenaSize: t.arenaSize.isLarge ? '20x60m' : '20x40m',
      organization: t.organization,
    )).toList();
  }
}

/// Light metadata for list display (avoids loading full movement paths)
class TestMetadata {
  final String id;
  final String name;
  final String level;
  final int year;
  final int movementCount;
  final String arenaSize;
  final String organization;

  const TestMetadata({
    required this.id,
    required this.name,
    required this.level,
    required this.year,
    required this.movementCount,
    required this.arenaSize,
    required this.organization,
  });
}
