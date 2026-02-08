import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/dressage_test/presentation/screens/test_category_screen.dart';
import '../../features/dressage_test/presentation/screens/test_list_screen.dart';
import '../../features/dressage_test/presentation/screens/test_viewer_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Menu Principal
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Reprises - Catégories (Dressage / Eventing)
      GoRoute(
        path: '/tests',
        name: 'tests',
        builder: (context, state) => const TestCategoryScreen(),
        routes: [
          // Dressage Tests
          GoRoute(
            path: 'dressage',
            name: 'dressage',
            builder: (context, state) => const TestListScreen(
              category: TestCategory.dressage,
            ),
            routes: [
              GoRoute(
                path: ':testId',
                name: 'dressage-test',
                builder: (context, state) {
                  final testId = state.pathParameters['testId']!;
                  return TestViewerScreen(
                    testId: testId,
                    category: TestCategory.dressage,
                  );
                },
              ),
            ],
          ),

          // Eventing Tests
          GoRoute(
            path: 'eventing',
            name: 'eventing',
            builder: (context, state) => const TestListScreen(
              category: TestCategory.eventing,
            ),
            routes: [
              GoRoute(
                path: ':testId',
                name: 'eventing-test',
                builder: (context, state) {
                  final testId = state.pathParameters['testId']!;
                  return TestViewerScreen(
                    testId: testId,
                    category: TestCategory.eventing,
                  );
                },
              ),
            ],
          ),
        ],
      ),

    ],
  );
}

enum TestCategory {
  dressage,
  eventing,
}
