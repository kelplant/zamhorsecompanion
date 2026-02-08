import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:zambia_horse_companion/features/dressage_test/data/models/dressage_test.dart';

void main() {
  group('DressageTest', () {
    test('fromJson parses valid JSON correctly', () {
      final json = {
        'id': 'test_1',
        'name': 'Training Level Test 1',
        'level': 'Training Level',
        'organization': 'USDF',
        'year': 2024,
        'arenaSize': {'width': 20.0, 'length': 40.0},
        'movements': [
          {
            'number': 1,
            'letters': 'A',
            'directive': 'Enter working trot',
            'remarks': 'Straightness',
            'coefficient': 1,
            'maxPoints': 10,
            'path': [
              {'x': 0.5, 'y': 1.0, 'type': 'move', 'gait': 'workingTrot'},
              {'x': 0.5, 'y': 0.5, 'type': 'line', 'gait': 'workingTrot'},
            ],
          },
        ],
        'maxPoints': 100,
      };

      final test = DressageTest.fromJson(json);

      expect(test.id, 'test_1');
      expect(test.name, 'Training Level Test 1');
      expect(test.level, 'Training Level');
      expect(test.organization, 'USDF');
      expect(test.year, 2024);
      expect(test.arenaSize.width, 20.0);
      expect(test.arenaSize.length, 40.0);
      expect(test.movements.length, 1);
      expect(test.maxPoints, 100);
    });

    test('toJson produces valid JSON', () {
      final test = DressageTest(
        id: 'test_1',
        name: 'Test',
        level: 'Level',
        organization: 'Org',
        year: 2024,
        arenaSize: ArenaSize.standard(),
        movements: [],
        maxPoints: 100,
      );

      final json = test.toJson();

      expect(json['id'], 'test_1');
      expect(json['name'], 'Test');
      expect(json['maxPoints'], 100);
    });
  });

  group('ArenaSize', () {
    test('standard creates 20x40 arena', () {
      final arena = ArenaSize.standard();
      expect(arena.width, 20);
      expect(arena.length, 40);
      expect(arena.isStandard, true);
      expect(arena.isLarge, false);
    });

    test('large creates 20x60 arena', () {
      final arena = ArenaSize.large();
      expect(arena.width, 20);
      expect(arena.length, 60);
      expect(arena.isStandard, false);
      expect(arena.isLarge, true);
    });

    test('fromJson parses correctly', () {
      final json = {'width': 20.0, 'length': 60.0};
      final arena = ArenaSize.fromJson(json);
      expect(arena.isLarge, true);
    });
  });

  group('Movement', () {
    test('fromJson parses all fields correctly', () {
      final json = {
        'number': 5,
        'letters': 'C-X',
        'directive': 'Half circle right 10m',
        'remarks': 'Bend and balance',
        'coefficient': 2,
        'maxPoints': 10,
        'path': [
          {'x': 0.5, 'y': 0.0, 'type': 'line', 'gait': 'workingTrot'},
        ],
      };

      final movement = Movement.fromJson(json);

      expect(movement.number, 5);
      expect(movement.letters, 'C-X');
      expect(movement.directive, 'Half circle right 10m');
      expect(movement.remarks, 'Bend and balance');
      expect(movement.coefficient, 2);
      expect(movement.maxPoints, 10);
      expect(movement.path.length, 1);
    });

    test('fromJson uses defaults for optional fields', () {
      final json = {
        'number': 1,
        'letters': 'A',
        'directive': 'Enter',
        'path': [],
      };

      final movement = Movement.fromJson(json);

      expect(movement.coefficient, 1);
      expect(movement.maxPoints, 10);
      expect(movement.remarks, null);
    });
  });

  group('PathPoint', () {
    test('fromJson parses all path point types', () {
      for (final type in PathPointType.values) {
        final json = {
          'x': 0.5,
          'y': 0.5,
          'type': type.name,
        };

        final point = PathPoint.fromJson(json);
        expect(point.type, type);
      }
    });

    test('fromJson parses gait correctly', () {
      final json = {
        'x': 0.5,
        'y': 0.5,
        'type': 'line',
        'gait': 'workingCanter',
      };

      final point = PathPoint.fromJson(json);
      expect(point.gait, Gait.workingCanter);
    });

    test('toOffset converts normalized coordinates', () {
      final point = PathPoint(x: 0.5, y: 0.25, type: PathPointType.line);
      final offset = point.toOffset(const Size(100, 200));

      expect(offset.dx, 50);
      expect(offset.dy, 50);
    });
  });

  group('ArenaLetters', () {
    test('standard arena has 11 letters', () {
      expect(ArenaLetters.standard.length, 11);
      expect(ArenaLetters.standard.containsKey('A'), true);
      expect(ArenaLetters.standard.containsKey('X'), true);
      expect(ArenaLetters.standard.containsKey('C'), true);
    });

    test('large arena has additional letters', () {
      expect(ArenaLetters.large.length, 17);
      expect(ArenaLetters.large.containsKey('V'), true);
      expect(ArenaLetters.large.containsKey('S'), true);
      expect(ArenaLetters.large.containsKey('P'), true);
      expect(ArenaLetters.large.containsKey('R'), true);
    });

    test('forSize returns correct letters', () {
      expect(ArenaLetters.forSize(ArenaSize.standard()), ArenaLetters.standard);
      expect(ArenaLetters.forSize(ArenaSize.large()), ArenaLetters.large);
    });
  });
}
