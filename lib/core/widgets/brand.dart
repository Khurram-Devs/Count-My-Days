import 'package:material_ui/material_ui.dart';

import '../theme/still_palette.dart';

/// The Stillliving mark: three ink L strokes counted by one ember slash.
class TallyMark extends StatelessWidget {
  const TallyMark({
    super.key,
    this.size = 22,
    this.ink,
    this.accent,
    this.strokeScale = 1,
  });

  final double size;
  final Color? ink;
  final Color? accent;
  final double strokeScale;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _TallyPainter(
          ink: ink ?? palette.ink,
          accent: accent ?? palette.ember,
          strokeScale: strokeScale,
        ),
      ),
    );
  }
}

class _TallyPainter extends CustomPainter {
  const _TallyPainter({
    required this.ink,
    required this.accent,
    required this.strokeScale,
  });

  final Color ink;
  final Color accent;
  final double strokeScale;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide / 100;
    final Paint inkPaint = Paint()
      ..color = ink
      ..strokeWidth = 7.2 * unit * strokeScale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final Paint accentPaint = Paint()
      ..color = accent
      ..strokeWidth = 8 * unit * strokeScale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const List<double> stems = <double>[27, 50, 73];
    for (final double x in stems) {
      canvas.drawLine(
        Offset(x * unit, 21 * unit),
        Offset(x * unit, 72 * unit),
        inkPaint,
      );
      canvas.drawLine(
        Offset(x * unit, 72 * unit),
        Offset((x + 13) * unit, 72 * unit),
        inkPaint,
      );
    }
    canvas.drawLine(
      Offset(14 * unit, 84 * unit),
      Offset(86 * unit, 17 * unit),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(_TallyPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.accent != accent ||
        oldDelegate.strokeScale != strokeScale;
  }
}

class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 22, this.showMark = true});

  final double size;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showMark) ...<Widget>[
          TallyMark(size: size * 0.95),
          SizedBox(width: size * 0.36),
        ],
        Text(
          'Stillliving',
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: size,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.4,
            color: palette.ink,
          ),
        ),
      ],
    );
  }
}
