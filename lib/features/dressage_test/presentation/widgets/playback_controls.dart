import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/playback_controller.dart';

/// Barre de contrôles de lecture complète
class PlaybackControls extends StatelessWidget {
  final PlaybackController controller;
  final Color accentColor;

  const PlaybackControls({
    super.key,
    required this.controller,
    this.accentColor = AppTheme.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Barre de progression cliquable
            _ProgressBar(
              controller: controller,
              accentColor: accentColor,
            ),

            const SizedBox(height: 12),

            // Contrôles principaux
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mode (continu/manuel)
                _ModeButton(controller: controller),

                const SizedBox(width: 8),

                // Step backward
                _ControlButton(
                  icon: Icons.chevron_left,
                  onPressed: controller.stepBackward,
                  tooltip: 'Step back',
                  size: 36,
                ),

                // Previous movement
                _ControlButton(
                  icon: Icons.skip_previous,
                  onPressed: controller.canGoPrevious
                      ? controller.previousMovement
                      : null,
                  tooltip: 'Previous movement',
                ),

                const SizedBox(width: 8),

                // Play/Pause
                _PlayPauseButton(
                  controller: controller,
                  accentColor: accentColor,
                ),

                const SizedBox(width: 8),

                // Next movement
                _ControlButton(
                  icon: Icons.skip_next,
                  onPressed: controller.canGoNext
                      ? controller.nextMovement
                      : null,
                  tooltip: 'Next movement',
                ),

                // Step forward
                _ControlButton(
                  icon: Icons.chevron_right,
                  onPressed: controller.stepForward,
                  tooltip: 'Step forward',
                  size: 36,
                ),

                const SizedBox(width: 8),

                // Speed control
                _SpeedButton(
                  controller: controller,
                  accentColor: accentColor,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Barre de progression interactive
class _ProgressBar extends StatefulWidget {
  final PlaybackController controller;
  final Color accentColor;

  const _ProgressBar({
    required this.controller,
    required this.accentColor,
  });

  @override
  State<_ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<_ProgressBar> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final progress = widget.controller.overallProgress;
    final totalMovements = widget.controller.totalMovements;
    final currentIndex = widget.controller.currentMovementIndex;

    return Column(
      children: [
        // Indicateur de mouvement
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Movement ${currentIndex + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: widget.accentColor,
                ),
              ),
              Text(
                '${currentIndex + 1} / $totalMovements',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Barre de progression
        GestureDetector(
          onHorizontalDragStart: (_) {
            setState(() => _isDragging = true);
          },
          onHorizontalDragUpdate: (details) {
            final box = context.findRenderObject() as RenderBox;
            final localPosition = box.globalToLocal(details.globalPosition);
            final progress = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
            widget.controller.seekTo(progress);
          },
          onHorizontalDragEnd: (_) {
            setState(() => _isDragging = false);
          },
          onTapDown: (details) {
            final box = context.findRenderObject() as RenderBox;
            final localPosition = box.globalToLocal(details.globalPosition);
            final progress = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
            widget.controller.seekTo(progress);
          },
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Stack(
              children: [
                // Background avec marqueurs de mouvements
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Stack(
                    children: [
                      // Marqueurs de séparation des mouvements
                      if (totalMovements > 1)
                        ...List.generate(totalMovements - 1, (i) {
                          final position = (i + 1) / totalMovements;
                          return Positioned(
                            left: position * MediaQuery.of(context).size.width * 0.85 - 1,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: 2,
                              color: Colors.grey[300],
                            ),
                          );
                        }),
                    ],
                  ),
                ),

                // Progression
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),

                // Handle
                Positioned(
                  left: progress * (MediaQuery.of(context).size.width - 80) - 8,
                  top: -4,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    width: _isDragging ? 20 : 16,
                    height: _isDragging ? 20 : 16,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.accentColor.withOpacity(0.3),
                          blurRadius: _isDragging ? 8 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bouton Play/Pause principal
class _PlayPauseButton extends StatelessWidget {
  final PlaybackController controller;
  final Color accentColor;

  const _PlayPauseButton({
    required this.controller,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying = controller.isPlaying;
    final isFinished = controller.isFinished;

    IconData icon;
    if (isFinished) {
      icon = Icons.replay;
    } else if (isPlaying) {
      icon = Icons.pause;
    } else {
      icon = Icons.play_arrow;
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: controller.togglePlayPause,
        backgroundColor: accentColor,
        elevation: 0,
        child: Icon(
          icon,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }
}

/// Bouton de contrôle standard
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isEnabled ? Colors.grey[100] : Colors.grey[50],
        borderRadius: BorderRadius.circular(size / 2),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size / 2),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              color: isEnabled ? Colors.grey[800] : Colors.grey[400],
              size: size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton de vitesse
class _SpeedButton extends StatelessWidget {
  final PlaybackController controller;
  final Color accentColor;

  const _SpeedButton({
    required this.controller,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final speed = controller.speed;
    final speedText = speed == 1.0 ? '1x' : '${speed}x';

    return Tooltip(
      message: 'Playback speed',
      child: Material(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: controller.cycleSpeed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              speedText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: speed != 1.0 ? accentColor : Colors.grey[700],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton de mode (continu/manuel)
class _ModeButton extends StatelessWidget {
  final PlaybackController controller;

  const _ModeButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isContinuous = controller.mode == PlaybackMode.continuous;

    return Tooltip(
      message: isContinuous ? 'Continuous mode' : 'Manual mode',
      child: Material(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: controller.toggleMode,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Icon(
              isContinuous ? Icons.repeat : Icons.pause_circle_outline,
              size: 20,
              color: Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget compact pour afficher les infos du mouvement actuel
class MovementInfoCard extends StatelessWidget {
  final PlaybackController controller;
  final Color accentColor;

  const MovementInfoCard({
    super.key,
    required this.controller,
    this.accentColor = AppTheme.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final movement = controller.currentMovement;
        if (movement == null) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Numéro et lettres
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${movement.number}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    movement.letters,
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (movement.coefficient > 1) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'x${movement.coefficient}',
                      style: TextStyle(
                        color: Colors.orange[800],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Directive
            Text(
              movement.directive,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),

            // Remarques
            if (movement.remarks != null) ...[
              const SizedBox(height: 6),
              Text(
                movement.remarks!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
