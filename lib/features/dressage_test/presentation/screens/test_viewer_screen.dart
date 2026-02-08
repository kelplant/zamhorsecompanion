import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/dressage_test.dart';
import '../../data/repositories/test_repository.dart';
import '../controllers/playback_controller.dart';
import '../widgets/arena_canvas.dart';
import '../widgets/playback_controls.dart';

class TestViewerScreen extends StatefulWidget {
  final String testId;
  final TestCategory category;

  const TestViewerScreen({
    super.key,
    required this.testId,
    required this.category,
  });

  @override
  State<TestViewerScreen> createState() => _TestViewerScreenState();
}

class _TestViewerScreenState extends State<TestViewerScreen>
    with SingleTickerProviderStateMixin {
  final TestRepository _repository = TestRepository();
  final PlaybackController _playbackController = PlaybackController();

  DressageTest? _test;
  bool _isLoading = true;
  String? _error;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    // Créer l'AnimationController
    _animationController = AnimationController(
      duration: _playbackController.effectiveMovementDuration,
      vsync: this,
    );

    // L'attacher au PlaybackController
    _playbackController.attachAnimationController(_animationController);

    _loadTest();
  }

  Future<void> _loadTest() async {
    try {
      final test = await _repository.getTestById(widget.testId, widget.category);
      if (test != null) {
        setState(() {
          _test = test;
          _isLoading = false;
        });
        _playbackController.loadTest(test);
      } else {
        setState(() {
          _error = 'Test not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _playbackController.detachAnimationController();
    _playbackController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDressage = widget.category == TestCategory.dressage;
    final categoryName = isDressage ? l10n.dressage : l10n.eventing;
    final accentColor = isDressage ? AppTheme.primaryGreen : AppTheme.primaryOrange;

    return Scaffold(
      appBar: AppBar(
        title: Text(_test?.name ?? 'Loading...'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final path = isDressage ? '/tests/dressage' : '/tests/eventing';
            context.go(path);
          },
        ),
        actions: [
          // Bouton stop/reset
          ListenableBuilder(
            listenable: _playbackController,
            builder: (context, _) {
              if (!_playbackController.isStopped &&
                  _playbackController.currentMovementIndex > 0) {
                return IconButton(
                  icon: const Icon(Icons.replay),
                  tooltip: l10n.reset,
                  onPressed: _playbackController.stop,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _buildContent(context, l10n, isDressage, categoryName, accentColor),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    bool isDressage,
    String categoryName,
    Color accentColor,
  ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null || _test == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Test not found',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final path = isDressage ? '/tests/dressage' : '/tests/eventing';
                context.go(path);
              },
              child: Text(l10n.back),
            ),
          ],
        ),
      );
    }

    return ListenableBuilder(
      listenable: _playbackController,
      builder: (context, _) {
        return Column(
          children: [
            // Breadcrumb
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _BreadcrumbItem(text: l10n.mainMenu, isLast: false),
                    _BreadcrumbItem(text: l10n.tests, isLast: false),
                    _BreadcrumbItem(text: categoryName, isLast: false),
                    _BreadcrumbItem(text: _test!.name, isLast: true),
                  ],
                ),
              ),
            ),

            // Arena view
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ArenaCanvas(
                    arenaSize: _test!.arenaSize,
                    currentMovement: _playbackController.currentMovement,
                    completedMovements: _playbackController.completedMovements,
                    horseProgress: _playbackController.movementProgress,
                  ),
                ),
              ),
            ),

            // Panel de contrôle
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Infos du mouvement
                      Expanded(
                        child: MovementInfoCard(
                          controller: _playbackController,
                          accentColor: accentColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Contrôles de lecture
                      PlaybackControls(
                        controller: _playbackController,
                        accentColor: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BreadcrumbItem extends StatelessWidget {
  final String text;
  final bool isLast;

  const _BreadcrumbItem({
    required this.text,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: TextStyle(
            color: isLast
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[600],
            fontWeight: isLast ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
          ),
        ),
        if (!isLast) ...[
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 4),
        ],
      ],
    );
  }
}
