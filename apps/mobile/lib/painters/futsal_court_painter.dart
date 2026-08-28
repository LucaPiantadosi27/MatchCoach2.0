import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/board_state.dart';
import '../providers/board_provider.dart';
import '../design_system/tokens/app_colors.dart';

class FutsalCourtPainter extends CustomPainter {
  final BoardState board;
  final String? selectedPlayerId;
  final String? selectedEquipmentId;
  final double playerRadiusNorm;
  final FieldViewMode viewMode;
  final bool showGrid;

  FutsalCourtPainter(
    this.board, {
    this.selectedPlayerId,
    this.selectedEquipmentId,
    this.playerRadiusNorm = 0.025,
    this.viewMode = FieldViewMode.full,
    this.showGrid = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawCourt(canvas, size);
    if (showGrid) _drawGrid(canvas, size);
    for (final path in board.paths) {
      _drawPath(canvas, size, path);
    }
    for (final equipment in board.equipment) {
      _drawEquipment(canvas, size, equipment);
    }
    for (final player in board.players) {
      _drawPlayer(canvas, size, player);
    }
  }

  void _drawCourt(Canvas canvas, Size size) {
    final pitchPaint = Paint()
      ..color = AppColors.brandSecondary
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, pitchPaint);

    final linePaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.85)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    switch (viewMode) {
      case FieldViewMode.full:
        _drawFullField(canvas, size, linePaint);
        break;
      case FieldViewMode.halfLeft:
        _drawHalfFieldLeft(canvas, size, linePaint);
        break;
      case FieldViewMode.halfRight:
        _drawHalfFieldRight(canvas, size, linePaint);
        break;
    }
  }

  void _drawFullField(Canvas canvas, Size size, Paint linePaint) {
    final w = size.width;
    final h = size.height;
    final padding = max(4.0, min(w, h) * 0.01);
    final scaleX = (w - 2 * padding) / w;
    final scaleY = (h - 2 * padding) / h;

    canvas.save();
    canvas.translate(padding, padding);
    canvas.scale(scaleX, scaleY);

    final rect = Offset.zero & size;

    // Outline
    canvas.drawRect(rect, linePaint);

    // Halfway line (orizzontale, campo futsal 20x40 -> linea in mezzo)
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), linePaint);

    // Center circle
    final center = Offset(w / 2, h / 2);
    final radius = h * 0.10;
    canvas.drawCircle(center, radius, linePaint);
    canvas.drawCircle(center, 3, linePaint..style = PaintingStyle.fill);

    // Penalty arcs
    final penaltyArcRadius = h * 0.35;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, h / 2), radius: penaltyArcRadius),
      -pi / 2,
      pi,
      false,
      linePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w, h / 2), radius: penaltyArcRadius),
      pi / 2,
      pi,
      false,
      linePaint,
    );

    // Goals
    final goalDepth = w * 0.010;
    final goalHeight = h * 0.15;
    final goalFill = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(-goalDepth, h * 0.425, goalDepth, goalHeight),
      goalFill,
    );
    canvas.drawRect(
      Rect.fromLTWH(-goalDepth, h * 0.425, goalDepth, goalHeight),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w, h * 0.425, goalDepth, goalHeight),
      goalFill,
    );
    canvas.drawRect(
      Rect.fromLTWH(w, h * 0.425, goalDepth, goalHeight),
      linePaint,
    );

    // Penalty spots
    final spot1 = w * 0.15;
    final spot2 = w * 0.25;
    canvas.drawCircle(Offset(spot1, h / 2), 3, linePaint..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(w - spot1, h / 2), 3, linePaint);
    canvas.drawCircle(Offset(spot2, h / 2), 3, linePaint);
    canvas.drawCircle(Offset(w - spot2, h / 2), 3, linePaint);

    // Corner arcs
    final cornerRadius = 25.0;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, 0), radius: cornerRadius),
      0,
      pi / 2,
      false,
      linePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w, 0), radius: cornerRadius),
      pi / 2,
      pi / 2,
      false,
      linePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, h), radius: cornerRadius),
      -pi / 2,
      pi / 2,
      false,
      linePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w, h), radius: cornerRadius),
      pi,
      pi / 2,
      false,
      linePaint,
    );

    canvas.restore();
  }

  void _drawHalfFieldLeft(Canvas canvas, Size size, Paint linePaint) {
    final w = size.width;
    final h = size.height;
    final padding = max(16.0, min(w, h) * 0.03);

    canvas.save();
    canvas.translate(padding, padding);

    final fieldWidth = w - 2 * padding;
    final fieldHeight = h - 2 * padding;

    canvas.drawRect(Rect.fromLTWH(0, 0, fieldWidth, fieldHeight), linePaint);
    canvas.drawLine(Offset(fieldWidth, 0), Offset(fieldWidth, fieldHeight), linePaint);

    final centerRadius = fieldHeight * 0.15;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(fieldWidth, fieldHeight / 2), radius: centerRadius),
      pi / 2,
      pi,
      false,
      linePaint,
    );

    final penaltyArcRadius = fieldHeight * 0.45;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, fieldHeight / 2), radius: penaltyArcRadius),
      -pi / 2,
      pi,
      false,
      linePaint,
    );

    final goalDepth = fieldWidth * 0.015;
    final goalHeight = fieldHeight * 0.2;
    canvas.drawRect(
      Rect.fromLTWH(-goalDepth, fieldHeight * 0.4, goalDepth, goalHeight),
      Paint()..color = AppColors.textPrimary.withValues(alpha: 0.6),
    );
    canvas.drawRect(
      Rect.fromLTWH(-goalDepth, fieldHeight * 0.4, goalDepth, goalHeight),
      linePaint,
    );

    canvas.drawCircle(Offset(fieldWidth * 0.2, fieldHeight / 2), 4, linePaint..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(fieldWidth * 0.35, fieldHeight / 2), 4, linePaint);

    final cornerRadius = 30.0;
    canvas.drawArc(Rect.fromCircle(center: Offset(0, 0), radius: cornerRadius), 0, pi / 2, false, linePaint);
    canvas.drawArc(Rect.fromCircle(center: Offset(0, fieldHeight), radius: cornerRadius), -pi / 2, pi / 2, false, linePaint);

    canvas.restore();
  }

  void _drawHalfFieldRight(Canvas canvas, Size size, Paint linePaint) {
    final w = size.width;
    final h = size.height;
    final padding = max(16.0, min(w, h) * 0.03);

    canvas.save();
    canvas.translate(padding, padding);

    final fieldWidth = w - 2 * padding;
    final fieldHeight = h - 2 * padding;

    canvas.drawRect(Rect.fromLTWH(0, 0, fieldWidth, fieldHeight), linePaint);
    canvas.drawLine(Offset(0, 0), Offset(0, fieldHeight), linePaint);

    final centerRadius = fieldHeight * 0.15;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, fieldHeight / 2), radius: centerRadius),
      -pi / 2,
      pi,
      false,
      linePaint,
    );

    final penaltyArcRadius = fieldHeight * 0.45;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(fieldWidth, fieldHeight / 2), radius: penaltyArcRadius),
      pi / 2,
      pi,
      false,
      linePaint,
    );

    final goalDepth = fieldWidth * 0.015;
    final goalHeight = fieldHeight * 0.2;
    canvas.drawRect(
      Rect.fromLTWH(fieldWidth, fieldHeight * 0.4, goalDepth, goalHeight),
      Paint()..color = AppColors.textPrimary.withValues(alpha: 0.6),
    );
    canvas.drawRect(
      Rect.fromLTWH(fieldWidth, fieldHeight * 0.4, goalDepth, goalHeight),
      linePaint,
    );

    canvas.drawCircle(Offset(fieldWidth * 0.8, fieldHeight / 2), 4, linePaint..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(fieldWidth * 0.65, fieldHeight / 2), 4, linePaint);

    final cornerRadius = 30.0;
    canvas.drawArc(Rect.fromCircle(center: Offset(fieldWidth, 0), radius: cornerRadius), pi / 2, pi / 2, false, linePaint);
    canvas.drawArc(Rect.fromCircle(center: Offset(fieldWidth, fieldHeight), radius: cornerRadius), pi, pi / 2, false, linePaint);

    canvas.restore();
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;
    const divisions = 10;
    final w = size.width;
    final h = size.height;

    for (int i = 1; i < divisions; i++) {
      final x = w * i / divisions;
      canvas.drawLine(Offset(x, 0), Offset(x, h), paint);
      final y = h * i / divisions;
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }
  }

  void _drawEquipment(Canvas canvas, Size size, EquipmentState e) {
    final center = Offset(e.x * size.width, e.y * size.height);
    final isSelected = e.id == selectedEquipmentId;
    final basePaint = Paint()
      ..color = isSelected ? AppColors.brandPrimary : AppColors.stateWarning
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.0 : 1.5;

    switch (e.type) {
      case EquipmentType.cone:
        final path = Path()
          ..moveTo(center.dx, center.dy - 10)
          ..lineTo(center.dx + 8, center.dy + 8)
          ..lineTo(center.dx - 8, center.dy + 8)
          ..close();
        canvas.drawPath(path, basePaint);
        canvas.drawPath(path, strokePaint);
        break;
      case EquipmentType.mannequin:
        canvas.drawCircle(center, 10, basePaint);
        canvas.drawCircle(center, 10, strokePaint);
        break;
      case EquipmentType.ball:
        canvas.drawCircle(center, 8, Paint()..color = AppColors.textPrimary);
        canvas.drawCircle(center, 8, strokePaint..color = AppColors.backgroundBase);
        break;
      case EquipmentType.goal:
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 24, height: 16),
          Paint()..color = AppColors.textPrimary.withValues(alpha: 0.5),
        );
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 24, height: 16),
          strokePaint..color = Colors.white,
        );
        break;
    }
  }

  void _drawPlayer(Canvas canvas, Size size, PlayerState p) {
    final center = Offset(p.x * size.width, p.y * size.height);
    final radius = playerRadiusNorm * size.width;
    final teamColor = p.team == 'A' ? const Color(0xFFE53935) : const Color(0xFF1E88E5);

    // Body
    final bodyPaint = Paint()
      ..color = teamColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bodyPaint);

    // Selection ring
    final isSelected = p.isSelected;
    final strokePaint = Paint()
      ..color = isSelected ? AppColors.brandPrimary : AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.0 : 2.0;
    canvas.drawCircle(center, radius, strokePaint);

    // Number
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${p.number}',
        style: TextStyle(
          color: Colors.white,
          fontSize: radius,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );

    // Rotation indicator
    final angle = p.rotation * pi / 180;
    final arrowEnd = center + Offset(cos(angle), sin(angle)) * radius * 1.4;
    canvas.drawLine(center, arrowEnd, Paint()..color = Colors.white..strokeWidth = 2.0);
  }

  void _drawPath(Canvas canvas, Size size, DrawingPath path) {
    if (path.points.length < 2) return;
    final paint = Paint()
      ..color = _colorFromString(path.color) ?? Colors.yellowAccent
      ..strokeWidth = (path.strokeWidth ?? 3.0)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final offsets = path.points
        .map((pt) => Offset(pt.x * size.width, pt.y * size.height))
        .toList();

    if (path.type == 'freehand') {
      canvas.drawPoints(PointMode.polygon, offsets, paint);
    } else {
      canvas.drawLine(offsets.first, offsets.last, paint);
      if (path.type == 'arrow' && path.points.length >= 2) {
        _drawArrowHead(canvas, offsets.first, offsets.last, paint);
      }
    }
  }

  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    const arrowLength = 12.0;
    const arrowAngle = pi / 6;
    final angle = atan2(end.dy - start.dy, end.dx - start.dx);
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - arrowLength * cos(angle - arrowAngle),
        end.dy - arrowLength * sin(angle - arrowAngle),
      )
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - arrowLength * cos(angle + arrowAngle),
        end.dy - arrowLength * sin(angle + arrowAngle),
      );
    canvas.drawPath(path, paint..strokeWidth = paint.strokeWidth);
  }

  Color? _colorFromString(String? color) {
    if (color == null || color.isEmpty) return null;
    try {
      return Color(int.parse(color, radix: 16) | 0xFF000000);
    } catch (_) {
      return null;
    }
  }

  @override
  bool shouldRepaint(covariant FutsalCourtPainter oldDelegate) {
    return true;
  }
}
