import 'package:flutter/material.dart';
import '../../data/models/dressage_test.dart';

/// États de lecture possibles
enum PlaybackState {
  stopped,  // Arrêté (au début)
  playing,  // En lecture
  paused,   // En pause
  finished, // Terminé (fin de la reprise)
}

/// Mode de lecture
enum PlaybackMode {
  continuous,  // Enchaîne les mouvements automatiquement
  manual,      // S'arrête après chaque mouvement
}

/// Moteur de lecture pour les reprises de dressage
///
/// Gère l'animation, les contrôles step-by-step, la vitesse,
/// et la navigation dans la reprise.
class PlaybackController extends ChangeNotifier {
  // Test chargé
  DressageTest? _test;
  DressageTest? get test => _test;

  // État de lecture
  PlaybackState _state = PlaybackState.stopped;
  PlaybackState get state => _state;

  // Mode de lecture
  PlaybackMode _mode = PlaybackMode.continuous;
  PlaybackMode get mode => _mode;

  // Index du mouvement actuel (0-based)
  int _currentMovementIndex = 0;
  int get currentMovementIndex => _currentMovementIndex;

  // Progression dans le mouvement actuel (0.0 à 1.0)
  double _movementProgress = 0.0;
  double get movementProgress => _movementProgress;

  // Vitesse de lecture (multiplicateur)
  double _speed = 1.0;
  double get speed => _speed;
  static const List<double> availableSpeeds = [0.25, 0.5, 1.0, 1.5, 2.0];

  // Durée de base pour un mouvement (en ms)
  static const int baseMovementDurationMs = 3000;

  // Animation controller (géré en externe par le widget)
  AnimationController? _animationController;

  // Getters pratiques
  bool get isPlaying => _state == PlaybackState.playing;
  bool get isPaused => _state == PlaybackState.paused;
  bool get isStopped => _state == PlaybackState.stopped;
  bool get isFinished => _state == PlaybackState.finished;

  bool get hasTest => _test != null;
  int get totalMovements => _test?.movements.length ?? 0;

  bool get canGoNext => _currentMovementIndex < totalMovements - 1;
  bool get canGoPrevious => _currentMovementIndex > 0;

  Movement? get currentMovement =>
      _test != null && _currentMovementIndex < _test!.movements.length
          ? _test!.movements[_currentMovementIndex]
          : null;

  List<Movement> get completedMovements =>
      _test?.movements.take(_currentMovementIndex).toList() ?? [];

  /// Progression globale dans la reprise (0.0 à 1.0)
  double get overallProgress {
    if (totalMovements == 0) return 0.0;
    return (_currentMovementIndex + _movementProgress) / totalMovements;
  }

  /// Durée effective d'un mouvement selon la vitesse
  Duration get effectiveMovementDuration =>
      Duration(milliseconds: (baseMovementDurationMs / _speed).round());

  // ============================================================
  // INITIALISATION
  // ============================================================

  /// Attache l'AnimationController (appelé depuis le widget)
  void attachAnimationController(AnimationController controller) {
    _animationController = controller;
    _animationController!.addListener(_onAnimationTick);
    _animationController!.addStatusListener(_onAnimationStatusChange);
    _updateAnimationDuration();
  }

  /// Détache l'AnimationController
  void detachAnimationController() {
    _animationController?.removeListener(_onAnimationTick);
    _animationController?.removeStatusListener(_onAnimationStatusChange);
    _animationController = null;
  }

  /// Charge une reprise
  void loadTest(DressageTest test) {
    _test = test;
    _currentMovementIndex = 0;
    _movementProgress = 0.0;
    _state = PlaybackState.stopped;
    _animationController?.reset();
    notifyListeners();
  }

  /// Décharge la reprise
  void unloadTest() {
    _test = null;
    _currentMovementIndex = 0;
    _movementProgress = 0.0;
    _state = PlaybackState.stopped;
    _animationController?.reset();
    notifyListeners();
  }

  // ============================================================
  // CONTRÔLES DE LECTURE
  // ============================================================

  /// Démarre ou reprend la lecture
  void play() {
    if (!hasTest) return;

    if (_state == PlaybackState.finished) {
      // Recommencer depuis le début
      _currentMovementIndex = 0;
      _movementProgress = 0.0;
      _animationController?.reset();
    }

    _state = PlaybackState.playing;
    _animationController?.forward();
    notifyListeners();
  }

  /// Met en pause
  void pause() {
    if (_state != PlaybackState.playing) return;

    _state = PlaybackState.paused;
    _animationController?.stop();
    notifyListeners();
  }

  /// Bascule play/pause
  void togglePlayPause() {
    if (isPlaying) {
      pause();
    } else {
      play();
    }
  }

  /// Arrête et revient au début
  void stop() {
    _state = PlaybackState.stopped;
    _currentMovementIndex = 0;
    _movementProgress = 0.0;
    _animationController?.reset();
    notifyListeners();
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  /// Passe au mouvement suivant
  void nextMovement() {
    if (!canGoNext) {
      _state = PlaybackState.finished;
      notifyListeners();
      return;
    }

    _currentMovementIndex++;
    _movementProgress = 0.0;
    _animationController?.reset();

    if (_state == PlaybackState.playing) {
      _animationController?.forward();
    }

    notifyListeners();
  }

  /// Revient au mouvement précédent
  void previousMovement() {
    if (!canGoPrevious) return;

    _currentMovementIndex--;
    _movementProgress = 0.0;
    _animationController?.reset();

    if (_state == PlaybackState.playing) {
      _animationController?.forward();
    }

    notifyListeners();
  }

  /// Va à un mouvement spécifique
  void goToMovement(int index) {
    if (_test == null || index < 0 || index >= totalMovements) return;

    final wasPlaying = isPlaying;

    _currentMovementIndex = index;
    _movementProgress = 0.0;
    _animationController?.reset();

    if (_state == PlaybackState.finished) {
      _state = PlaybackState.paused;
    }

    if (wasPlaying) {
      _animationController?.forward();
    }

    notifyListeners();
  }

  /// Seek - va à une position globale (0.0 à 1.0)
  void seekTo(double position) {
    if (!hasTest || totalMovements == 0) return;

    position = position.clamp(0.0, 0.9999);

    final totalProgress = position * totalMovements;
    final newIndex = totalProgress.floor();
    final newMovementProgress = totalProgress - newIndex;

    _currentMovementIndex = newIndex.clamp(0, totalMovements - 1);
    _movementProgress = newMovementProgress;

    _animationController?.value = _movementProgress;

    if (_state == PlaybackState.finished) {
      _state = PlaybackState.paused;
    }

    notifyListeners();
  }

  // ============================================================
  // STEP BY STEP
  // ============================================================

  /// Taille d'un pas (fraction du mouvement)
  static const double stepSize = 0.1; // 10% du mouvement

  /// Avance d'un pas
  void stepForward() {
    if (!hasTest) return;

    // Mettre en pause si en lecture
    if (isPlaying) {
      pause();
    }

    final newProgress = _movementProgress + stepSize;

    if (newProgress >= 1.0) {
      // Passer au mouvement suivant
      if (canGoNext) {
        _currentMovementIndex++;
        _movementProgress = 0.0;
        _animationController?.reset();
      } else {
        _movementProgress = 1.0;
        _state = PlaybackState.finished;
        _animationController?.value = 1.0;
      }
    } else {
      _movementProgress = newProgress;
      _animationController?.value = _movementProgress;
    }

    notifyListeners();
  }

  /// Recule d'un pas
  void stepBackward() {
    if (!hasTest) return;

    // Mettre en pause si en lecture
    if (isPlaying) {
      pause();
    }

    final newProgress = _movementProgress - stepSize;

    if (newProgress < 0.0) {
      // Revenir au mouvement précédent
      if (canGoPrevious) {
        _currentMovementIndex--;
        _movementProgress = 1.0 - stepSize;
        _animationController?.value = _movementProgress;
      } else {
        _movementProgress = 0.0;
        _animationController?.value = 0.0;
      }
    } else {
      _movementProgress = newProgress;
      _animationController?.value = _movementProgress;
    }

    if (_state == PlaybackState.finished) {
      _state = PlaybackState.paused;
    }

    notifyListeners();
  }

  // ============================================================
  // VITESSE
  // ============================================================

  /// Change la vitesse de lecture
  void setSpeed(double newSpeed) {
    if (!availableSpeeds.contains(newSpeed)) return;

    _speed = newSpeed;
    _updateAnimationDuration();
    notifyListeners();
  }

  /// Passe à la vitesse suivante (cycle)
  void cycleSpeed() {
    final currentIndex = availableSpeeds.indexOf(_speed);
    final nextIndex = (currentIndex + 1) % availableSpeeds.length;
    setSpeed(availableSpeeds[nextIndex]);
  }

  void _updateAnimationDuration() {
    if (_animationController == null) return;

    final wasPlaying = isPlaying;
    final currentValue = _animationController!.value;

    _animationController!.duration = effectiveMovementDuration;

    if (wasPlaying) {
      _animationController!.forward(from: currentValue);
    }
  }

  // ============================================================
  // MODE DE LECTURE
  // ============================================================

  /// Change le mode de lecture
  void setMode(PlaybackMode newMode) {
    _mode = newMode;
    notifyListeners();
  }

  /// Bascule entre continu et manuel
  void toggleMode() {
    _mode = _mode == PlaybackMode.continuous
        ? PlaybackMode.manual
        : PlaybackMode.continuous;
    notifyListeners();
  }

  // ============================================================
  // CALLBACKS ANIMATION
  // ============================================================

  void _onAnimationTick() {
    if (_animationController == null) return;
    _movementProgress = _animationController!.value;
    notifyListeners();
  }

  void _onAnimationStatusChange(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _onMovementComplete();
    }
  }

  void _onMovementComplete() {
    if (_mode == PlaybackMode.continuous) {
      // Mode continu : passer au suivant automatiquement
      if (canGoNext) {
        _currentMovementIndex++;
        _movementProgress = 0.0;
        _animationController?.reset();
        _animationController?.forward();
        notifyListeners();
      } else {
        _state = PlaybackState.finished;
        notifyListeners();
      }
    } else {
      // Mode manuel : pause à la fin de chaque mouvement
      _state = PlaybackState.paused;
      notifyListeners();
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    detachAnimationController();
    super.dispose();
  }
}
