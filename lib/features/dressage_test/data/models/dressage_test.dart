import 'dart:ui';

/// Représente un test/reprise de dressage complet
class DressageTest {
  final String id;
  final String name;
  final String level;
  final String organization; // USDF, BE, FEI, etc.
  final int year;
  final ArenaSize arenaSize;
  final List<Movement> movements;
  final int maxPoints;

  const DressageTest({
    required this.id,
    required this.name,
    required this.level,
    required this.organization,
    required this.year,
    required this.arenaSize,
    required this.movements,
    required this.maxPoints,
  });

  factory DressageTest.fromJson(Map<String, dynamic> json) {
    return DressageTest(
      id: json['id'] as String,
      name: json['name'] as String,
      level: json['level'] as String,
      organization: json['organization'] as String,
      year: json['year'] as int,
      arenaSize: ArenaSize.fromJson(json['arenaSize'] as Map<String, dynamic>),
      movements: (json['movements'] as List<dynamic>)
          .map((m) => Movement.fromJson(m as Map<String, dynamic>))
          .toList(),
      maxPoints: json['maxPoints'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'organization': organization,
      'year': year,
      'arenaSize': arenaSize.toJson(),
      'movements': movements.map((m) => m.toJson()).toList(),
      'maxPoints': maxPoints,
    };
  }
}

/// Taille de la carrière (standard 20x40 ou grande 20x60)
class ArenaSize {
  final double width;  // en mètres
  final double length; // en mètres

  const ArenaSize({
    required this.width,
    required this.length,
  });

  factory ArenaSize.standard() => const ArenaSize(width: 20, length: 40);
  factory ArenaSize.large() => const ArenaSize(width: 20, length: 60);

  factory ArenaSize.fromJson(Map<String, dynamic> json) {
    return ArenaSize(
      width: (json['width'] as num).toDouble(),
      length: (json['length'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'width': width, 'length': length};

  bool get isStandard => width == 20 && length == 40;
  bool get isLarge => width == 20 && length == 60;
}

/// Un mouvement individuel dans la reprise
class Movement {
  final int number;
  final String letters;        // Lettres où le mouvement commence (ex: "A", "C-X", "M-X-K")
  final String directive;      // Ce que le cavalier doit faire
  final String? remarks;       // Remarques/conseils optionnels
  final int coefficient;       // Coefficient multiplicateur (généralement 1 ou 2)
  final int maxPoints;         // Points max (généralement 10)
  final List<PathPoint> path;  // Tracé du mouvement sur la carrière

  const Movement({
    required this.number,
    required this.letters,
    required this.directive,
    this.remarks,
    this.coefficient = 1,
    this.maxPoints = 10,
    required this.path,
  });

  factory Movement.fromJson(Map<String, dynamic> json) {
    return Movement(
      number: json['number'] as int,
      letters: json['letters'] as String,
      directive: json['directive'] as String,
      remarks: json['remarks'] as String?,
      coefficient: json['coefficient'] as int? ?? 1,
      maxPoints: json['maxPoints'] as int? ?? 10,
      path: (json['path'] as List<dynamic>)
          .map((p) => PathPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'letters': letters,
      'directive': directive,
      'remarks': remarks,
      'coefficient': coefficient,
      'maxPoints': maxPoints,
      'path': path.map((p) => p.toJson()).toList(),
    };
  }
}

/// Un point sur le tracé du mouvement
class PathPoint {
  final double x;          // Position X (0-1, relatif à la largeur)
  final double y;          // Position Y (0-1, relatif à la longueur)
  final PathPointType type; // Type de point (ligne droite, courbe, arrêt)
  final Gait? gait;        // Allure à ce point

  const PathPoint({
    required this.x,
    required this.y,
    required this.type,
    this.gait,
  });

  factory PathPoint.fromJson(Map<String, dynamic> json) {
    return PathPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      type: PathPointType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PathPointType.line,
      ),
      gait: json['gait'] != null
          ? Gait.values.firstWhere(
              (e) => e.name == json['gait'],
              orElse: () => Gait.walk,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'type': type.name,
      'gait': gait?.name,
    };
  }

  Offset toOffset(Size arenaSize) {
    return Offset(x * arenaSize.width, y * arenaSize.height);
  }
}

enum PathPointType {
  move,   // Déplacement sans tracer
  line,   // Ligne droite
  curve,  // Courbe
  halt,   // Arrêt
  circle, // Cercle ou volte
}

enum Gait {
  halt,           // Arrêt
  walk,           // Pas
  mediumWalk,     // Pas moyen
  freeWalk,       // Pas allongé rênes longues
  collectedWalk,  // Pas rassemblé
  extendedWalk,   // Pas allongé
  trot,           // Trot
  workingTrot,    // Trot de travail
  collectedTrot,  // Trot rassemblé
  mediumTrot,     // Trot moyen
  extendedTrot,   // Trot allongé
  lengthenTrot,   // Trot allongé (lengthening)
  canter,         // Galop
  workingCanter,  // Galop de travail
  collectedCanter,// Galop rassemblé
  mediumCanter,   // Galop moyen
  extendedCanter, // Galop allongé
  lengthenCanter, // Galop allongé (lengthening)
  rein_back,      // Reculer
}

/// Lettres de la carrière standard
class ArenaLetters {
  // Carrière standard 20x40
  static const Map<String, Offset> standard = {
    'A': Offset(0.5, 1.0),     // Entrée
    'K': Offset(0.0, 0.85),
    'E': Offset(0.0, 0.5),
    'H': Offset(0.0, 0.15),
    'C': Offset(0.5, 0.0),     // Face au jury
    'M': Offset(1.0, 0.15),
    'B': Offset(1.0, 0.5),
    'F': Offset(1.0, 0.85),
    'X': Offset(0.5, 0.5),     // Centre
    'D': Offset(0.5, 0.85),    // Sur la ligne du milieu
    'G': Offset(0.5, 0.15),    // Sur la ligne du milieu
  };

  // Carrière grande 20x60 (lettres supplémentaires)
  static const Map<String, Offset> large = {
    'A': Offset(0.5, 1.0),
    'K': Offset(0.0, 0.9),
    'V': Offset(0.0, 0.7),
    'E': Offset(0.0, 0.5),
    'S': Offset(0.0, 0.3),
    'H': Offset(0.0, 0.1),
    'C': Offset(0.5, 0.0),
    'M': Offset(1.0, 0.1),
    'R': Offset(1.0, 0.3),
    'B': Offset(1.0, 0.5),
    'P': Offset(1.0, 0.7),
    'F': Offset(1.0, 0.9),
    'X': Offset(0.5, 0.5),
    'D': Offset(0.5, 0.9),
    'L': Offset(0.5, 0.7),
    'I': Offset(0.5, 0.3),
    'G': Offset(0.5, 0.1),
  };

  static Map<String, Offset> forSize(ArenaSize size) {
    return size.isLarge ? large : standard;
  }
}
