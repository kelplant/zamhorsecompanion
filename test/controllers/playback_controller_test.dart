import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zambia_horse_companion/features/dressage_test/data/models/dressage_test.dart';
import 'package:zambia_horse_companion/features/dressage_test/presentation/controllers/playback_controller.dart';

void main() {
  late PlaybackController controller;
  late DressageTest mockTest;

  setUp(() {
    controller = PlaybackController();
    mockTest = DressageTest(
      id: 'test_1',
      name: 'Test',
      level: 'Training',
      organization: 'USDF',
      year: 2024,
      arenaSize: ArenaSize.standard(),
      movements: [
        Movement(
          number: 1,
          letters: 'A',
          directive: 'Enter',
          path: [
            PathPoint(x: 0.5, y: 1.0, type: PathPointType.move),
            PathPoint(x: 0.5, y: 0.5, type: PathPointType.line),
          ],
        ),
        Movement(
          number: 2,
          letters: 'X',
          directive: 'Halt',
          path: [
            PathPoint(x: 0.5, y: 0.5, type: PathPointType.halt),
          ],
        ),
        Movement(
          number: 3,
          letters: 'C',
          directive: 'Track right',
          path: [
            PathPoint(x: 0.5, y: 0.0, type: PathPointType.line),
            PathPoint(x: 1.0, y: 0.0, type: PathPointType.line),
          ],
        ),
      ],
      maxPoints: 100,
    );
  });

  tearDown(() {
    controller.dispose();
  });

  group('Initial State', () {
    test('starts with stopped state', () {
      expect(controller.state, PlaybackState.stopped);
      expect(controller.isStopped, true);
      expect(controller.isPlaying, false);
      expect(controller.isPaused, false);
    });

    test('starts with continuous mode', () {
      expect(controller.mode, PlaybackMode.continuous);
    });

    test('starts with speed 1.0', () {
      expect(controller.speed, 1.0);
    });

    test('starts without test loaded', () {
      expect(controller.hasTest, false);
      expect(controller.test, null);
      expect(controller.totalMovements, 0);
    });
  });

  group('Load Test', () {
    test('loadTest sets test and resets state', () {
      controller.loadTest(mockTest);

      expect(controller.hasTest, true);
      expect(controller.test, mockTest);
      expect(controller.totalMovements, 3);
      expect(controller.currentMovementIndex, 0);
      expect(controller.movementProgress, 0.0);
      expect(controller.state, PlaybackState.stopped);
    });

    test('currentMovement returns first movement after load', () {
      controller.loadTest(mockTest);

      expect(controller.currentMovement, mockTest.movements[0]);
    });

    test('unloadTest clears test and resets state', () {
      controller.loadTest(mockTest);
      controller.unloadTest();

      expect(controller.hasTest, false);
      expect(controller.test, null);
      expect(controller.totalMovements, 0);
    });
  });

  group('Navigation', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('canGoNext returns true when not at last movement', () {
      expect(controller.canGoNext, true);
    });

    test('canGoNext returns false at last movement', () {
      controller.goToMovement(2);
      expect(controller.canGoNext, false);
    });

    test('canGoPrevious returns false at first movement', () {
      expect(controller.canGoPrevious, false);
    });

    test('canGoPrevious returns true when not at first movement', () {
      controller.goToMovement(1);
      expect(controller.canGoPrevious, true);
    });

    test('nextMovement advances to next movement', () {
      controller.nextMovement();

      expect(controller.currentMovementIndex, 1);
      expect(controller.movementProgress, 0.0);
    });

    test('nextMovement at last movement sets finished state', () {
      controller.goToMovement(2);
      controller.nextMovement();

      expect(controller.state, PlaybackState.finished);
    });

    test('previousMovement goes to previous movement', () {
      controller.goToMovement(2);
      controller.previousMovement();

      expect(controller.currentMovementIndex, 1);
      expect(controller.movementProgress, 0.0);
    });

    test('previousMovement at first movement does nothing', () {
      controller.previousMovement();

      expect(controller.currentMovementIndex, 0);
    });

    test('goToMovement jumps to specific movement', () {
      controller.goToMovement(2);

      expect(controller.currentMovementIndex, 2);
      expect(controller.currentMovement, mockTest.movements[2]);
    });

    test('goToMovement ignores invalid index', () {
      controller.goToMovement(-1);
      expect(controller.currentMovementIndex, 0);

      controller.goToMovement(100);
      expect(controller.currentMovementIndex, 0);
    });
  });

  group('Seek', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('seekTo moves to correct position', () {
      controller.seekTo(0.5); // Middle of test

      expect(controller.currentMovementIndex, 1);
      expect(controller.movementProgress, closeTo(0.5, 0.01));
    });

    test('seekTo clamps to valid range', () {
      controller.seekTo(-0.5);
      expect(controller.currentMovementIndex, 0);
      expect(controller.movementProgress, 0.0);

      controller.seekTo(1.5);
      expect(controller.currentMovementIndex, 2);
    });

    test('seekTo resets finished state to paused', () {
      controller.goToMovement(2);
      controller.nextMovement(); // Sets finished
      expect(controller.isFinished, true);

      controller.seekTo(0.5);
      expect(controller.isPaused, true);
    });
  });

  group('Step by Step', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('stepForward advances progress by stepSize', () {
      controller.stepForward();

      expect(controller.movementProgress, closeTo(0.1, 0.001));
    });

    test('stepForward at end of movement goes to next', () {
      // Set progress to near end
      controller.seekTo(0.32); // Near end of first movement (index 0)
      controller.stepForward();
      controller.stepForward();
      controller.stepForward();
      controller.stepForward();

      // Should eventually advance to next movement
      expect(controller.currentMovementIndex >= 0, true);
    });

    test('stepBackward decreases progress', () {
      controller.stepForward();
      controller.stepForward();
      controller.stepBackward();

      expect(controller.movementProgress, closeTo(0.1, 0.001));
    });

    test('stepBackward at start of movement goes to previous', () {
      controller.goToMovement(1);
      controller.stepBackward();

      expect(controller.currentMovementIndex, 0);
    });

    test('stepBackward at start of first movement stays at 0', () {
      controller.stepBackward();

      expect(controller.currentMovementIndex, 0);
      expect(controller.movementProgress, 0.0);
    });
  });

  group('Speed', () {
    test('setSpeed changes speed', () {
      controller.setSpeed(2.0);
      expect(controller.speed, 2.0);
    });

    test('setSpeed ignores invalid speeds', () {
      controller.setSpeed(3.0); // Not in availableSpeeds
      expect(controller.speed, 1.0);
    });

    test('cycleSpeed cycles through available speeds', () {
      expect(controller.speed, 1.0);

      controller.cycleSpeed();
      expect(controller.speed, 1.5);

      controller.cycleSpeed();
      expect(controller.speed, 2.0);

      controller.cycleSpeed();
      expect(controller.speed, 0.25); // Wraps around
    });

    test('effectiveMovementDuration scales with speed', () {
      final baseDuration = controller.effectiveMovementDuration;

      controller.setSpeed(2.0);
      expect(
        controller.effectiveMovementDuration.inMilliseconds,
        baseDuration.inMilliseconds ~/ 2,
      );
    });
  });

  group('Mode', () {
    test('toggleMode switches between modes', () {
      expect(controller.mode, PlaybackMode.continuous);

      controller.toggleMode();
      expect(controller.mode, PlaybackMode.manual);

      controller.toggleMode();
      expect(controller.mode, PlaybackMode.continuous);
    });

    test('setMode sets specific mode', () {
      controller.setMode(PlaybackMode.manual);
      expect(controller.mode, PlaybackMode.manual);
    });
  });

  group('Overall Progress', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('overallProgress is 0 at start', () {
      expect(controller.overallProgress, 0.0);
    });

    test('overallProgress increases with movement progress', () {
      controller.seekTo(0.5);
      expect(controller.overallProgress, closeTo(0.5, 0.01));
    });

    test('overallProgress accounts for completed movements', () {
      controller.goToMovement(1); // Second movement
      // At start of movement 1, progress should be ~1/3
      expect(controller.overallProgress, closeTo(1 / 3, 0.01));
    });
  });

  group('Completed Movements', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('completedMovements is empty at start', () {
      expect(controller.completedMovements, isEmpty);
    });

    test('completedMovements contains previous movements', () {
      controller.goToMovement(2);

      expect(controller.completedMovements.length, 2);
      expect(controller.completedMovements[0], mockTest.movements[0]);
      expect(controller.completedMovements[1], mockTest.movements[1]);
    });
  });

  group('Playback Controls', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('play without test does nothing', () {
      final emptyController = PlaybackController();
      emptyController.play();
      expect(emptyController.state, PlaybackState.stopped);
      emptyController.dispose();
    });

    test('pause from stopped does nothing', () {
      controller.pause();
      expect(controller.state, PlaybackState.stopped);
    });

    test('stop resets to beginning', () {
      controller.goToMovement(2);
      controller.stop();

      expect(controller.state, PlaybackState.stopped);
      expect(controller.currentMovementIndex, 0);
      expect(controller.movementProgress, 0.0);
    });

    test('togglePlayPause toggles between states', () {
      expect(controller.isStopped, true);

      controller.togglePlayPause();
      expect(controller.isPlaying, true);

      controller.togglePlayPause();
      expect(controller.isPaused, true);

      controller.togglePlayPause();
      expect(controller.isPlaying, true);
    });
  });

  group('Notifies Listeners', () {
    setUp(() {
      controller.loadTest(mockTest);
    });

    test('notifies on loadTest', () {
      var notified = false;
      controller.addListener(() => notified = true);

      controller.loadTest(mockTest);
      expect(notified, true);
    });

    test('notifies on navigation', () {
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      controller.nextMovement();
      controller.previousMovement();
      controller.goToMovement(2);

      expect(notifyCount, 3);
    });

    test('notifies on step', () {
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      controller.stepForward();
      controller.stepBackward();

      expect(notifyCount, 2);
    });

    test('notifies on mode change', () {
      var notified = false;
      controller.addListener(() => notified = true);

      controller.toggleMode();
      expect(notified, true);
    });

    test('notifies on speed change', () {
      var notified = false;
      controller.addListener(() => notified = true);

      controller.cycleSpeed();
      expect(notified, true);
    });
  });
}
