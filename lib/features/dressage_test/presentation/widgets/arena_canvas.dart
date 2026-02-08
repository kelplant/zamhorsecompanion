import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import '../../data/models/dressage_test.dart';
import '../../../../core/theme/app_theme.dart';

/// Widget qui dessine la carriere de dressage en vue de dessus
class ArenaCanvas extends StatelessWidget {
  final ArenaSize arenaSize;
  final Movement? currentMovement;
  final List<Movement> completedMovements;
  final bool showLetters;
  final bool showPath;
  final double horseProgress;

  const ArenaCanvas({
    super.key,
    required this.arenaSize,
    this.currentMovement,
    this.completedMovements = const [],
    this.showLetters = true,
    this.showPath = true,
    this.horseProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final aspectRatio = arenaSize.width / arenaSize.length;
        double width = constraints.maxWidth - 40;
        double height = width / aspectRatio;

        if (height > constraints.maxHeight - 60) {
          height = constraints.maxHeight - 60;
          width = height * aspectRatio;
        }

        return Center(
          child: SizedBox(
            width: width + 60,
            height: height + 60,
            child: CustomPaint(
              painter: ArenaPainter(
                arenaSize: arenaSize,
                currentMovement: currentMovement,
                completedMovements: completedMovements,
                showLetters: showLetters,
                showPath: showPath,
                horseProgress: horseProgress,
              ),
              size: Size(width + 60, height + 60),
            ),
          ),
        );
      },
    );
  }
}

class ArenaPainter extends CustomPainter {
  final ArenaSize arenaSize;
  final Movement? currentMovement;
  final List<Movement> completedMovements;
  final bool showLetters;
  final bool showPath;
  final double horseProgress;

  // Rayon des coins en metres (6m standard)
  double get cornerRadiusMeters => 6.0;

  ArenaPainter({
    required this.arenaSize,
    this.currentMovement,
    this.completedMovements = const [],
    this.showLetters = true,
    this.showPath = true,
    this.horseProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 30.0;
    final arenaRect = Rect.fromLTWH(
      padding,
      padding,
      size.width - padding * 2,
      size.height - padding * 2,
    );

    _drawArenaGround(canvas, arenaRect);
    _drawArenaBorder(canvas, arenaRect);
    _drawCenterLine(canvas, arenaRect);

    if (showLetters) {
      _drawLetters(canvas, arenaRect);
    }

    for (final movement in completedMovements) {
      _drawMovementPath(canvas, arenaRect, movement, isCompleted: true);
    }

    if (currentMovement != null && showPath) {
      _drawMovementPath(canvas, arenaRect, currentMovement!, isCompleted: false);
      _drawHorse(canvas, arenaRect, currentMovement!);
    }
  }

  double _cornerRadiusPixels(Rect arenaRect) {
    // Corner radius is 6m, arena width is 20m
    // So corner radius is 6/20 = 0.3 of the arena width
    return (cornerRadiusMeters / arenaSize.width) * arenaRect.width;
  }

  void _drawArenaGround(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..color = AppTheme.arenaGround
      ..style = PaintingStyle.fill;

    final cornerRadius = _cornerRadiusPixels(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius)),
      paint,
    );
  }

  void _drawArenaBorder(Canvas canvas, Rect rect) {
    final cornerRadius = _cornerRadiusPixels(rect);

    final borderPaint = Paint()
      ..color = AppTheme.arenaBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius)),
      borderPaint,
    );

    final innerBorderPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final innerRect = rect.deflate(10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(math.max(0, cornerRadius - 5))),
      innerBorderPaint,
    );
  }

  void _drawCenterLine(Canvas canvas, Rect rect) {
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(rect.center.dx, rect.top + 10),
      Offset(rect.center.dx, rect.bottom - 10),
      linePaint,
    );
  }

  void _drawLetters(Canvas canvas, Rect arenaRect) {
    final letters = ArenaLetters.forSize(arenaSize);
    final textStyle = TextStyle(
      color: AppTheme.arenaBorder,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );

    letters.forEach((letter, normalizedPos) {
      final x = arenaRect.left + normalizedPos.dx * arenaRect.width;
      final y = arenaRect.top + normalizedPos.dy * arenaRect.height;

      double offsetX = 0;
      double offsetY = 0;

      if (normalizedPos.dx == 0) offsetX = -25;
      else if (normalizedPos.dx == 1) offsetX = 15;

      if (normalizedPos.dy == 0) offsetY = -25;
      else if (normalizedPos.dy == 1) offsetY = 15;

      if (normalizedPos.dx == 0.5 && normalizedPos.dy > 0.1 && normalizedPos.dy < 0.9) {
        final markerPaint = Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 4, markerPaint);
      }

      final textSpan = TextSpan(text: letter, style: textStyle);
      final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      textPainter.layout();

      final letterX = x + offsetX - textPainter.width / 2;
      final letterY = y + offsetY - textPainter.height / 2;

      if (offsetX != 0 || offsetY != 0) {
        final bgPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(letterX + textPainter.width / 2, letterY + textPainter.height / 2),
              width: textPainter.width + 8,
              height: textPainter.height + 4,
            ),
            const Radius.circular(4),
          ),
          bgPaint,
        );
      }

      textPainter.paint(canvas, Offset(letterX, letterY));
    });
  }

  /// Convertit un point normalise (0-1) en pixels
  Offset _toPixel(double x, double y, Rect arenaRect) {
    return Offset(
      arenaRect.left + x * arenaRect.width,
      arenaRect.top + y * arenaRect.height,
    );
  }

  /// Builds the complete path for a movement with proper curves and arcs
  /// Returns both the Path for drawing and a list of segments for animation
  _PathWithSegments _buildMovementPath(Rect arenaRect, Movement movement) {
    if (movement.path.length < 2) {
      return _PathWithSegments(Path(), []);
    }

    final path = Path();
    final segments = <_Segment>[];
    final points = movement.path;

    // First pass: identify circles (closed curve sequences)
    final circles = _detectCircles(points, arenaRect);

    // Track which points are part of circles
    final pointInCircle = <int, _CircleInfo>{};
    for (final circle in circles) {
      for (int i = circle.startIndex; i <= circle.endIndex; i++) {
        pointInCircle[i] = circle;
      }
    }

    int i = 0;
    Offset? currentPos;

    while (i < points.length) {
      final point = points[i];

      // Check if this point starts a circle
      if (pointInCircle.containsKey(i)) {
        final circle = pointInCircle[i]!;
        if (i == circle.startIndex) {
          // Draw the circle
          final centerPixel = _toPixel(circle.center.dx, circle.center.dy, arenaRect);

          // Add circle path
          path.addOval(Rect.fromCircle(center: centerPixel, radius: circle.radiusPixels));

          // Add circle segment for animation
          segments.add(_CircleSegment(
            center: centerPixel,
            radius: circle.radiusPixels,
            startAngle: circle.startAngle,
            clockwise: circle.clockwise,
          ));

          // Skip to end of circle
          i = circle.endIndex + 1;
          if (i < points.length) {
            currentPos = _toPixel(points[i].x, points[i].y, arenaRect);
            path.moveTo(currentPos.dx, currentPos.dy);
          }
          continue;
        }
      }

      if (i == 0) {
        // Starting point
        currentPos = _toPixel(point.x, point.y, arenaRect);
        path.moveTo(currentPos.dx, currentPos.dy);
        i++;
        continue;
      }

      final prevPoint = points[i - 1];
      final from = currentPos ?? _toPixel(prevPoint.x, prevPoint.y, arenaRect);
      final to = _toPixel(point.x, point.y, arenaRect);

      switch (point.type) {
        case PathPointType.move:
          path.moveTo(to.dx, to.dy);
          currentPos = to;
          break;

        case PathPointType.line:
        case PathPointType.halt:
          // Check if this is a corner transition
          final cornerArc = _getCornerArc(prevPoint, point, arenaRect);
          if (cornerArc != null) {
            // Draw corner arc following the track (outward, not inward)
            path.arcTo(
              cornerArc.rect,
              cornerArc.startAngle,
              cornerArc.sweepAngle,
              false,
            );
            segments.add(_ArcSegment(
              center: cornerArc.center,
              radius: cornerArc.radius,
              startAngle: cornerArc.startAngle,
              sweepAngle: cornerArc.sweepAngle,
            ));
          } else {
            path.lineTo(to.dx, to.dy);
            segments.add(_LineSegment(from: from, to: to));
          }
          currentPos = to;
          break;

        case PathPointType.curve:
          // For curves not part of a circle, use Catmull-Rom spline
          final curveSegment = _buildCurveSegment(points, i, arenaRect);
          if (curveSegment != null) {
            path.quadraticBezierTo(
              curveSegment.control.dx,
              curveSegment.control.dy,
              to.dx,
              to.dy,
            );
            segments.add(curveSegment);
          } else {
            path.lineTo(to.dx, to.dy);
            segments.add(_LineSegment(from: from, to: to));
          }
          currentPos = to;
          break;

        case PathPointType.circle:
          // Explicit circle marker - should be handled by circle detection
          path.lineTo(to.dx, to.dy);
          segments.add(_LineSegment(from: from, to: to));
          currentPos = to;
          break;
      }

      i++;
    }

    return _PathWithSegments(path, segments);
  }

  /// Detects circles in the path (sequences of curves forming a closed loop)
  List<_CircleInfo> _detectCircles(List<PathPoint> points, Rect arenaRect) {
    final circles = <_CircleInfo>[];

    int i = 0;
    while (i < points.length) {
      // Look for move point followed by curves that return to the same point
      if (i > 0 || points[i].type == PathPointType.move) {
        // Find sequence of consecutive curves
        int curveStart = i;
        if (points[i].type != PathPointType.curve) {
          curveStart = i + 1;
        }

        int curveEnd = curveStart;
        while (curveEnd < points.length && points[curveEnd].type == PathPointType.curve) {
          curveEnd++;
        }

        final curveCount = curveEnd - curveStart;

        // Need at least 3 curves to form a meaningful arc/circle
        if (curveCount >= 3) {
          // Get the point before the curves (the anchor point)
          final anchorIdx = curveStart > 0 ? curveStart - 1 : 0;
          final anchorPoint = Offset(points[anchorIdx].x, points[anchorIdx].y);
          final lastCurvePoint = Offset(points[curveEnd - 1].x, points[curveEnd - 1].y);

          // Check if it's a closed loop (returns near the start)
          final isClosed = (anchorPoint - lastCurvePoint).distance < 0.08;

          if (isClosed || curveCount >= 4) {
            // Collect all points in the potential circle
            final circlePoints = <Offset>[];
            for (int j = anchorIdx; j < curveEnd; j++) {
              circlePoints.add(Offset(points[j].x, points[j].y));
            }

            // Calculate circle properties
            final circle = _fitCircle(circlePoints, arenaRect);
            if (circle != null) {
              circles.add(_CircleInfo(
                startIndex: anchorIdx,
                endIndex: curveEnd - 1,
                center: circle.center,
                radiusPixels: circle.radiusPixels,
                startAngle: circle.startAngle,
                clockwise: circle.clockwise,
              ));
            }
          }

          i = curveEnd;
          continue;
        }
      }
      i++;
    }

    return circles;
  }

  /// Fits a circle to a set of points, ensuring it stays within arena bounds
  _CircleFit? _fitCircle(List<Offset> normalizedPoints, Rect arenaRect) {
    if (normalizedPoints.length < 3) return null;

    // Calculate centroid
    double sumX = 0, sumY = 0;
    for (final p in normalizedPoints) {
      sumX += p.dx;
      sumY += p.dy;
    }
    final centroidNorm = Offset(sumX / normalizedPoints.length, sumY / normalizedPoints.length);

    // Calculate average radius in normalized coordinates
    // Account for aspect ratio: x spans 20m, y spans 40m
    // So in real meters: dx_meters = dx_norm * 20, dy_meters = dy_norm * 40
    double sumRadius = 0;
    for (final p in normalizedPoints) {
      final dx = (p.dx - centroidNorm.dx) * arenaSize.width;  // in meters
      final dy = (p.dy - centroidNorm.dy) * arenaSize.length; // in meters
      sumRadius += math.sqrt(dx * dx + dy * dy);
    }
    final radiusMeters = sumRadius / normalizedPoints.length;

    // Convert center to pixels
    final centerPixel = _toPixel(centroidNorm.dx, centroidNorm.dy, arenaRect);

    // Convert radius to pixels (use width as reference since circles should be round)
    final radiusPixels = (radiusMeters / arenaSize.width) * arenaRect.width;

    // Clamp center to keep circle within arena bounds
    final minX = arenaRect.left + radiusPixels;
    final maxX = arenaRect.right - radiusPixels;
    final minY = arenaRect.top + radiusPixels;
    final maxY = arenaRect.bottom - radiusPixels;

    final clampedCenter = Offset(
      centerPixel.dx.clamp(minX, maxX),
      centerPixel.dy.clamp(minY, maxY),
    );

    // Calculate start angle from first point
    final firstPointPixel = _toPixel(normalizedPoints.first.dx, normalizedPoints.first.dy, arenaRect);
    final startAngle = math.atan2(
      firstPointPixel.dy - clampedCenter.dy,
      firstPointPixel.dx - clampedCenter.dx,
    );

    // Determine direction (clockwise or counterclockwise)
    // Use cross product of first two segments
    bool clockwise = true;
    if (normalizedPoints.length >= 3) {
      final p0 = normalizedPoints[0];
      final p1 = normalizedPoints[1];
      final p2 = normalizedPoints[2];
      final cross = (p1.dx - p0.dx) * (p2.dy - p1.dy) - (p1.dy - p0.dy) * (p2.dx - p1.dx);
      clockwise = cross > 0;
    }

    return _CircleFit(
      center: clampedCenter,
      radiusPixels: radiusPixels,
      startAngle: startAngle,
      clockwise: clockwise,
    );
  }

  /// Gets corner arc parameters if the movement goes through a corner
  _CornerArc? _getCornerArc(PathPoint from, PathPoint to, Rect arenaRect) {
    final cornerRadius = _cornerRadiusPixels(arenaRect);
    final cornerRadiusNorm = cornerRadiusMeters / arenaSize.width;
    final cornerRadiusNormY = cornerRadiusMeters / arenaSize.length;

    // Detect which edges the points are on
    final fromEdge = _getEdge(from.x, from.y, cornerRadiusNorm, cornerRadiusNormY);
    final toEdge = _getEdge(to.x, to.y, cornerRadiusNorm, cornerRadiusNormY);

    // Only create arc if transitioning between adjacent edges
    if (fromEdge == null || toEdge == null || fromEdge == toEdge) return null;
    if (!_areAdjacentEdges(fromEdge, toEdge)) return null;

    // Determine corner based on the edges involved
    _Corner? corner = _getCorner(fromEdge, toEdge);
    if (corner == null) return null;

    // Get corner center in pixels
    Offset arcCenter;
    switch (corner) {
      case _Corner.topLeft:
        arcCenter = Offset(arenaRect.left + cornerRadius, arenaRect.top + cornerRadius);
        break;
      case _Corner.topRight:
        arcCenter = Offset(arenaRect.right - cornerRadius, arenaRect.top + cornerRadius);
        break;
      case _Corner.bottomRight:
        arcCenter = Offset(arenaRect.right - cornerRadius, arenaRect.bottom - cornerRadius);
        break;
      case _Corner.bottomLeft:
        arcCenter = Offset(arenaRect.left + cornerRadius, arenaRect.bottom - cornerRadius);
        break;
    }

    // Calculate start and end angles
    final fromPixel = _toPixel(from.x, from.y, arenaRect);
    final toPixel = _toPixel(to.x, to.y, arenaRect);

    // Project points onto the corner arc
    final fromAngle = math.atan2(fromPixel.dy - arcCenter.dy, fromPixel.dx - arcCenter.dx);
    final toAngle = math.atan2(toPixel.dy - arcCenter.dy, toPixel.dx - arcCenter.dx);

    // Calculate sweep angle (always take the short path around the corner)
    double sweepAngle = toAngle - fromAngle;

    // Normalize to [-pi, pi]
    while (sweepAngle > math.pi) sweepAngle -= 2 * math.pi;
    while (sweepAngle < -math.pi) sweepAngle += 2 * math.pi;

    return _CornerArc(
      center: arcCenter,
      radius: cornerRadius,
      rect: Rect.fromCircle(center: arcCenter, radius: cornerRadius),
      startAngle: fromAngle,
      sweepAngle: sweepAngle,
    );
  }

  /// Determines which edge a point is on (if any)
  _Edge? _getEdge(double x, double y, double toleranceX, double toleranceY) {
    if (y < toleranceY) return _Edge.top;
    if (y > 1 - toleranceY) return _Edge.bottom;
    if (x < toleranceX) return _Edge.left;
    if (x > 1 - toleranceX) return _Edge.right;
    return null;
  }

  bool _areAdjacentEdges(_Edge a, _Edge b) {
    if (a == _Edge.top) return b == _Edge.left || b == _Edge.right;
    if (a == _Edge.bottom) return b == _Edge.left || b == _Edge.right;
    if (a == _Edge.left) return b == _Edge.top || b == _Edge.bottom;
    if (a == _Edge.right) return b == _Edge.top || b == _Edge.bottom;
    return false;
  }

  _Corner? _getCorner(_Edge from, _Edge to) {
    if ((from == _Edge.top && to == _Edge.left) || (from == _Edge.left && to == _Edge.top)) {
      return _Corner.topLeft;
    }
    if ((from == _Edge.top && to == _Edge.right) || (from == _Edge.right && to == _Edge.top)) {
      return _Corner.topRight;
    }
    if ((from == _Edge.bottom && to == _Edge.right) || (from == _Edge.right && to == _Edge.bottom)) {
      return _Corner.bottomRight;
    }
    if ((from == _Edge.bottom && to == _Edge.left) || (from == _Edge.left && to == _Edge.bottom)) {
      return _Corner.bottomLeft;
    }
    return null;
  }

  /// Builds a curve segment using surrounding points for Catmull-Rom interpolation
  _CurveSegment? _buildCurveSegment(List<PathPoint> points, int index, Rect arenaRect) {
    if (index < 1 || index >= points.length) return null;

    final from = _toPixel(points[index - 1].x, points[index - 1].y, arenaRect);
    final to = _toPixel(points[index].x, points[index].y, arenaRect);

    // Get surrounding points for smoother curves
    Offset? p0, p3;
    if (index >= 2) {
      p0 = _toPixel(points[index - 2].x, points[index - 2].y, arenaRect);
    }
    if (index < points.length - 1) {
      p3 = _toPixel(points[index + 1].x, points[index + 1].y, arenaRect);
    }

    // Calculate control point using Catmull-Rom tangents
    Offset control;
    if (p0 != null && p3 != null) {
      // Full Catmull-Rom: control point based on tangents
      final t1 = Offset((to.dx - p0.dx) / 6, (to.dy - p0.dy) / 6);
      final t2 = Offset((p3.dx - from.dx) / 6, (p3.dy - from.dx) / 6);
      control = Offset(
        (from.dx + t1.dx + to.dx - t2.dx) / 2,
        (from.dy + t1.dy + to.dy - t2.dy) / 2,
      );
    } else {
      // Fallback: simple midpoint with slight curve
      final mid = (from + to) / 2;
      final perpX = -(to.dy - from.dy);
      final perpY = to.dx - from.dx;
      final len = math.sqrt(perpX * perpX + perpY * perpY);
      if (len > 0.001) {
        final curvature = len * 0.15;
        control = Offset(mid.dx + perpX / len * curvature, mid.dy + perpY / len * curvature);
      } else {
        control = mid;
      }
    }

    return _CurveSegment(from: from, to: to, control: control);
  }

  /// Dessine le chemin d'un mouvement
  void _drawMovementPath(Canvas canvas, Rect arenaRect, Movement movement, {required bool isCompleted}) {
    if (movement.path.length < 2) return;

    final pathPaint = Paint()
      ..color = isCompleted ? Colors.grey.withOpacity(0.4) : AppTheme.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompleted ? 2 : 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pathWithSegments = _buildMovementPath(arenaRect, movement);
    canvas.drawPath(pathWithSegments.path, pathPaint);

    _drawPathMarkers(canvas, arenaRect, movement, isCompleted);
  }

  /// Dessine les marqueurs (depart, arret, etc.)
  void _drawPathMarkers(Canvas canvas, Rect arenaRect, Movement movement, bool isCompleted) {
    if (movement.path.isEmpty) return;

    // Marqueur de depart
    final start = movement.path.first;
    final startPos = _toPixel(start.x, start.y, arenaRect);

    final startPaint = Paint()
      ..color = isCompleted ? Colors.grey : AppTheme.primaryGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startPos, 10, startPaint);

    // Numero
    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: 11,
      fontWeight: FontWeight.bold,
    );
    final textSpan = TextSpan(text: '${movement.number}', style: textStyle);
    final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
    textPainter.layout();
    textPainter.paint(canvas, Offset(
      startPos.dx - textPainter.width / 2,
      startPos.dy - textPainter.height / 2,
    ));

    // Marqueurs d'arret
    for (final point in movement.path) {
      if (point.type == PathPointType.halt) {
        final pos = _toPixel(point.x, point.y, arenaRect);

        final haltPaint = Paint()
          ..color = isCompleted ? Colors.grey : AppTheme.primaryOrange
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pos, 6, haltPaint);

        // X pour l'arret
        final xPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawLine(Offset(pos.dx - 3, pos.dy - 3), Offset(pos.dx + 3, pos.dy + 3), xPaint);
        canvas.drawLine(Offset(pos.dx + 3, pos.dy - 3), Offset(pos.dx - 3, pos.dy + 3), xPaint);
      }
    }
  }

  /// Dessine le cheval a sa position sur le chemin
  void _drawHorse(Canvas canvas, Rect arenaRect, Movement movement) {
    if (movement.path.isEmpty || horseProgress <= 0) return;

    final pathWithSegments = _buildMovementPath(arenaRect, movement);
    final position = _getHorsePosition(pathWithSegments.segments, horseProgress);

    canvas.save();
    canvas.translate(position.offset.dx, position.offset.dy);
    canvas.rotate(position.angle + math.pi / 2);

    final horsePaint = Paint()
      ..color = AppTheme.primaryOrange
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 14, height: 22),
      horsePaint,
    );

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -15), width: 9, height: 11),
      horsePaint,
    );

    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 14, height: 22),
      outlinePaint,
    );

    canvas.restore();
  }

  /// Calcule la position du cheval sur le chemin using the actual rendered segments
  _HorsePosition _getHorsePosition(List<_Segment> segments, double progress) {
    if (segments.isEmpty) {
      return _HorsePosition(Offset.zero, 0);
    }

    // Calculate total path length
    double totalLength = 0;
    for (final seg in segments) {
      totalLength += seg.length;
    }

    if (totalLength == 0) {
      return segments.first.positionAt(0);
    }

    // Find position on path
    final targetDist = progress * totalLength;
    double accumulated = 0;

    for (final seg in segments) {
      if (accumulated + seg.length >= targetDist) {
        final t = (targetDist - accumulated) / seg.length;
        return seg.positionAt(t);
      }
      accumulated += seg.length;
    }

    return segments.last.positionAt(1.0);
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) {
    return oldDelegate.currentMovement != currentMovement ||
           oldDelegate.horseProgress != horseProgress ||
           oldDelegate.completedMovements.length != completedMovements.length;
  }
}

// Helper classes

enum _Edge { top, bottom, left, right }
enum _Corner { topLeft, topRight, bottomRight, bottomLeft }

class _PathWithSegments {
  final Path path;
  final List<_Segment> segments;
  _PathWithSegments(this.path, this.segments);
}

class _CircleInfo {
  final int startIndex;
  final int endIndex;
  final Offset center;
  final double radiusPixels;
  final double startAngle;
  final bool clockwise;

  _CircleInfo({
    required this.startIndex,
    required this.endIndex,
    required this.center,
    required this.radiusPixels,
    required this.startAngle,
    required this.clockwise,
  });
}

class _CircleFit {
  final Offset center;
  final double radiusPixels;
  final double startAngle;
  final bool clockwise;

  _CircleFit({
    required this.center,
    required this.radiusPixels,
    required this.startAngle,
    required this.clockwise,
  });
}

class _CornerArc {
  final Offset center;
  final double radius;
  final Rect rect;
  final double startAngle;
  final double sweepAngle;

  _CornerArc({
    required this.center,
    required this.radius,
    required this.rect,
    required this.startAngle,
    required this.sweepAngle,
  });
}

class _HorsePosition {
  final Offset offset;
  final double angle;
  _HorsePosition(this.offset, this.angle);
}

// Segment classes for path traversal

abstract class _Segment {
  double get length;
  _HorsePosition positionAt(double t);
}

class _LineSegment extends _Segment {
  final Offset from;
  final Offset to;

  _LineSegment({required this.from, required this.to});

  @override
  double get length => (to - from).distance;

  double get angle => math.atan2(to.dy - from.dy, to.dx - from.dx);

  @override
  _HorsePosition positionAt(double t) {
    final pos = Offset(
      from.dx + (to.dx - from.dx) * t,
      from.dy + (to.dy - from.dy) * t,
    );
    return _HorsePosition(pos, angle);
  }
}

class _CurveSegment extends _Segment {
  final Offset from;
  final Offset to;
  final Offset control;

  _CurveSegment({required this.from, required this.to, required this.control});

  @override
  double get length {
    // Approximate bezier length with line segments
    double len = 0;
    Offset prev = from;
    for (int i = 1; i <= 10; i++) {
      final t = i / 10;
      final curr = _bezierPoint(t);
      len += (curr - prev).distance;
      prev = curr;
    }
    return len;
  }

  Offset _bezierPoint(double t) {
    final mt = 1 - t;
    return Offset(
      mt * mt * from.dx + 2 * mt * t * control.dx + t * t * to.dx,
      mt * mt * from.dy + 2 * mt * t * control.dy + t * t * to.dy,
    );
  }

  Offset _bezierTangent(double t) {
    final mt = 1 - t;
    return Offset(
      2 * mt * (control.dx - from.dx) + 2 * t * (to.dx - control.dx),
      2 * mt * (control.dy - from.dy) + 2 * t * (to.dy - control.dy),
    );
  }

  @override
  _HorsePosition positionAt(double t) {
    final pos = _bezierPoint(t);
    final tangent = _bezierTangent(t);
    final angle = math.atan2(tangent.dy, tangent.dx);
    return _HorsePosition(pos, angle);
  }
}

class _ArcSegment extends _Segment {
  final Offset center;
  final double radius;
  final double startAngle;
  final double sweepAngle;

  _ArcSegment({
    required this.center,
    required this.radius,
    required this.startAngle,
    required this.sweepAngle,
  });

  @override
  double get length => radius * sweepAngle.abs();

  @override
  _HorsePosition positionAt(double t) {
    final angle = startAngle + sweepAngle * t;
    final pos = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    // Tangent is perpendicular to radius
    final tangentAngle = angle + (sweepAngle > 0 ? math.pi / 2 : -math.pi / 2);
    return _HorsePosition(pos, tangentAngle);
  }
}

class _CircleSegment extends _Segment {
  final Offset center;
  final double radius;
  final double startAngle;
  final bool clockwise;

  _CircleSegment({
    required this.center,
    required this.radius,
    required this.startAngle,
    required this.clockwise,
  });

  @override
  double get length => 2 * math.pi * radius;

  @override
  _HorsePosition positionAt(double t) {
    // Full circle traversal
    final sweepAngle = clockwise ? 2 * math.pi : -2 * math.pi;
    final angle = startAngle + sweepAngle * t;
    final pos = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    // Tangent is perpendicular to radius
    final tangentAngle = angle + (clockwise ? math.pi / 2 : -math.pi / 2);
    return _HorsePosition(pos, tangentAngle);
  }
}
