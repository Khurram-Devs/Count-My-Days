import 'package:material_ui/material_ui.dart';

import '../../core/models/mood.dart';
import '../../core/theme/still_palette.dart';

/// Mood colours are a supporting cue; every chip and pill also carries a label.
Color moodColor(StillPalette palette, Mood mood) {
  switch (mood) {
    case Mood.low:
      return palette.muted;
    case Mood.tender:
      return palette.gold;
    case Mood.steady:
      return palette.moss;
    case Mood.good:
      return palette.ember;
    case Mood.bright:
      return Color.lerp(palette.ember, palette.gold, 0.4) ?? palette.ember;
  }
}

class MoodDot extends StatelessWidget {
  const MoodDot({super.key, required this.mood, this.size = 7});

  final Mood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: moodColor(context.still, mood),
        shape: BoxShape.circle,
      ),
    );
  }
}
