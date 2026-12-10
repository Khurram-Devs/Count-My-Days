import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/still_palette.dart';

/// Shared layout maths for painting and hit-testing the week grid.
class LifeGridGeometry {
  const LifeGridGeometry({
    required this.cell,
    required this.gap,
    required this.gutter,
    required this.rows,
  });

  final double cell;
  final double gap;
  final double gutter;
  final int rows;

  double get rowHeight => cell + gap;

  double get width => gutter + 52 * (cell + gap) - gap;

  double get height => rows * rowHeight - gap;

  int? indexAtOffset(Offset offset) {
    if (offset.dx < gutter || offset.dy < 0) {
      return null;
    }
    final int column = ((offset.dx - gutter) / (cell + gap)).floor();
    final int row = (offset.dy / rowHeight).floor();
    if (column < 0 || column >= 52 || row < 0 || row >= rows) {
      return null;
    }
    return row * 52 + column;
  }

  Rect rectFor(int index) {
    final int row = index ~/ 52;
    final int column = index % 52;
    return Rect.fromLTWH(
      gutter + column * (cell + gap),
      row * rowHeight,
      cell,
      cell,
    );
  }
}

class LifeGridPainter extends CustomPainter {
  const LifeGridPainter({
    required this.geometry,
    required this.totalWeeks,
    required this.currentWeek,
    required this.milestoneWeeks,
    required this.palette,
    required this.hoverIndex,
  });

  final LifeGridGeometry geometry;
  final int totalWeeks;
  final int currentWeek;
  final Set<int> milestoneWeeks;
  final StillPalette palette;
  final int? hoverIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final double radius = (geometry.cell * 0.28).clamp(0.6, 2.2);
    final int shown = totalWeeks.clamp(0, geometry.rows * 52);

    for (int index = 0; index < shown; index += 1) {
      final Rect rect = geometry.rectFor(index);
      final RRect rounded = RRect.fromRectAndRadius(
        rect,
        Radius.circular(radius),
      );

      if (index == currentWeek) {
        fill.color = palette.ember;
        canvas.drawRRect(rounded, fill);
      } else if (index < currentWeek) {
        fill.color = palette.ink;
        canvas.drawRRect(rounded, fill);
      } else {
        fill.color = palette.hairline.withValues(
          alpha: palette.isDark ? 0.55 : 0.7,
        );
        canvas.drawRRect(rounded, fill);
      }

      if (milestoneWeeks.contains(index)) {
        if (geometry.cell < 5) {
          fill.color = palette.gold;
          canvas.drawRRect(rounded, fill);
        } else {
          fill.color = palette.gold;
          canvas.drawCircle(
            rect.center,
            (geometry.cell * 0.24).clamp(1, 2.6),
            fill,
          );
        }
      }
    }

    final int? hover = hoverIndex;
    if (hover != null && hover >= 0 && hover < shown) {
      final Paint outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = palette.gold;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          geometry.rectFor(hover).inflate(1),
          Radius.circular(radius + 1),
        ),
        outline,
      );
    }

    _paintYearLabels(canvas);
  }

  void _paintYearLabels(Canvas canvas) {
    if (geometry.gutter < 16) {
      return;
    }
    for (int row = 0; row < geometry.rows; row += 10) {
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: '$row',
          style: TextStyle(
            fontFamily: 'Instrument Sans',
            fontSize: 9,
            height: 1,
            fontWeight: FontWeight.w500,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            color: palette.muted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(
          geometry.gutter - painter.width - 7,
          row * geometry.rowHeight + (geometry.cell - painter.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(LifeGridPainter oldDelegate) {
    return oldDelegate.geometry.cell != geometry.cell ||
        oldDelegate.geometry.gap != geometry.gap ||
        oldDelegate.geometry.gutter != geometry.gutter ||
        oldDelegate.geometry.rows != geometry.rows ||
        oldDelegate.totalWeeks != totalWeeks ||
        oldDelegate.currentWeek != currentWeek ||
        oldDelegate.hoverIndex != hoverIndex ||
        oldDelegate.palette != palette ||
        !setEquals(oldDelegate.milestoneWeeks, milestoneWeeks);
  }
}
