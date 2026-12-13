import 'dart:math' as math;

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

/// One square per day, laid out to fill the available rectangle.
class DayGridGeometry {
  const DayGridGeometry({
    required this.cell,
    required this.gap,
    required this.columns,
    required this.rows,
  });

  final double cell;
  final double gap;
  final int columns;
  final int rows;

  double get rowHeight => cell + gap;

  double get width => columns * (cell + gap) - gap;

  double get height => rows * rowHeight - gap;

  /// Fits [totalDays] into [width] by [height], choosing the column count that
  /// keeps squares as close to square as possible.
  static DayGridGeometry fit({
    required double width,
    required double height,
    required int totalDays,
    double gap = 1,
  }) {
    final int safeDays = totalDays < 1 ? 1 : totalDays;
    final double safeWidth = width < 40 ? 40 : width;
    final double safeHeight = height < 40 ? 40 : height;
    final int columns = math
        .sqrt(safeDays * (safeWidth / safeHeight))
        .ceil()
        .clamp(12, 420)
        .toInt();
    final int rows = (safeDays / columns).ceil();
    final double widthCell = (safeWidth - gap * (columns - 1)) / columns;
    final double heightCell = (safeHeight - gap * (rows - 1)) / rows;
    final double cell = math
        .min(widthCell, heightCell)
        .clamp(0.45, 18)
        .toDouble();
    return DayGridGeometry(
      cell: cell,
      gap: gap,
      columns: columns,
      rows: (safeDays / columns).ceil(),
    );
  }

  int? indexAtOffset(Offset offset, int totalDays) {
    if (offset.dx < 0 || offset.dy < 0) {
      return null;
    }
    final int column = (offset.dx / (cell + gap)).floor();
    final int row = (offset.dy / rowHeight).floor();
    if (column < 0 || column >= columns || row < 0 || row >= rows) {
      return null;
    }
    final int index = row * columns + column;
    return index < totalDays ? index : null;
  }

  Rect rectFor(int index) {
    final int row = index ~/ columns;
    final int column = index % columns;
    return Rect.fromLTWH(column * (cell + gap), row * rowHeight, cell, cell);
  }
}

/// Paints the static day squares. Hover is drawn by [DayHoverPainter] so a
/// pointer move never repaints the whole life.
class DayGridPainter extends CustomPainter {
  const DayGridPainter({
    required this.geometry,
    required this.totalDays,
    required this.daysLived,
    required this.countedDays,
    required this.notedDays,
    required this.milestoneDays,
    required this.palette,
  });

  final DayGridGeometry geometry;
  final int totalDays;
  final int daysLived;
  final Set<int> countedDays;
  final Set<int> notedDays;
  final Set<int> milestoneDays;
  final StillPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint fill = Paint()..style = PaintingStyle.fill;
    final double radius = (geometry.cell * 0.24).clamp(0.35, 2.6);
    final int todayIndex = daysLived < totalDays ? daysLived : -1;

    for (int index = 0; index < totalDays; index += 1) {
      final Rect rect = geometry.rectFor(index);
      fill.color = _colorFor(index, todayIndex);
      if (geometry.cell <= 2.4) {
        canvas.drawRect(rect, fill);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          fill,
        );
      }

      if (milestoneDays.contains(index) && index != todayIndex) {
        if (geometry.cell < 4.4) {
          fill.color = palette.gold;
          canvas.drawRect(rect, fill);
        } else {
          fill.color = palette.gold;
          canvas.drawCircle(
            rect.center,
            (geometry.cell * 0.26).clamp(0.7, 2.8),
            fill,
          );
        }
      }
    }
  }

  Color _colorFor(int index, int todayIndex) {
    if (index == todayIndex) {
      return palette.ember;
    }
    if (countedDays.contains(index)) {
      return palette.moss;
    }
    if (index < daysLived) {
      return notedDays.contains(index)
          ? palette.ink
          : palette.ink.withValues(alpha: 0.62);
    }
    return palette.hairline.withValues(alpha: palette.isDark ? 0.55 : 0.7);
  }

  @override
  bool shouldRepaint(DayGridPainter oldDelegate) {
    return oldDelegate.geometry.cell != geometry.cell ||
        oldDelegate.geometry.gap != geometry.gap ||
        oldDelegate.geometry.columns != geometry.columns ||
        oldDelegate.geometry.rows != geometry.rows ||
        oldDelegate.totalDays != totalDays ||
        oldDelegate.daysLived != daysLived ||
        oldDelegate.palette != palette ||
        !setEquals(oldDelegate.countedDays, countedDays) ||
        !setEquals(oldDelegate.notedDays, notedDays) ||
        !setEquals(oldDelegate.milestoneDays, milestoneDays);
  }
}

/// The hovered day, enlarged above its neighbours.
class DayHoverPainter extends CustomPainter {
  const DayHoverPainter({
    required this.geometry,
    required this.index,
    required this.daysLived,
    required this.countedDays,
    required this.notedDays,
    required this.milestoneDays,
    required this.palette,
  });

  final DayGridGeometry geometry;
  final int? index;
  final int daysLived;
  final Set<int> countedDays;
  final Set<int> notedDays;
  final Set<int> milestoneDays;
  final StillPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final int? hover = index;
    if (hover == null) {
      return;
    }
    final Rect base = geometry.rectFor(hover);
    final double side = math.max(10, geometry.cell * 1.9);
    final Rect popped = Rect.fromCenter(
      center: base.center,
      width: side,
      height: side,
    );
    final Paint fill = Paint()..style = PaintingStyle.fill;

    fill.color = palette.paper.withValues(alpha: 0.92);
    canvas.drawCircle(base.center, side * 0.95, fill);

    if (hover == daysLived) {
      fill.color = palette.ember;
    } else if (countedDays.contains(hover)) {
      fill.color = palette.moss;
    } else if (milestoneDays.contains(hover)) {
      fill.color = palette.gold;
    } else if (hover < daysLived) {
      fill.color = palette.ink;
    } else {
      fill.color = palette.hairline;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(popped, const Radius.circular(2)),
      fill,
    );

    final Paint outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = palette.gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(popped.inflate(0.6), const Radius.circular(2.6)),
      outline,
    );
  }

  @override
  bool shouldRepaint(DayHoverPainter oldDelegate) {
    return oldDelegate.index != index ||
        oldDelegate.geometry.cell != geometry.cell ||
        oldDelegate.geometry.columns != geometry.columns ||
        oldDelegate.daysLived != daysLived ||
        oldDelegate.palette != palette ||
        !setEquals(oldDelegate.countedDays, countedDays) ||
        !setEquals(oldDelegate.notedDays, notedDays) ||
        !setEquals(oldDelegate.milestoneDays, milestoneDays);
  }
}
