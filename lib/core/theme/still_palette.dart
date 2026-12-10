import 'package:material_ui/material_ui.dart';

/// Stillliving's hand-picked palette, exposed as a theme extension so widgets
/// never hard-code brand colours.
@immutable
class StillPalette extends ThemeExtension<StillPalette> {
  const StillPalette({
    required this.brightness,
    required this.paper,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.ember,
    required this.onEmber,
    required this.emberSoft,
    required this.moss,
    required this.gold,
    required this.danger,
  });

  static const StillPalette light = StillPalette(
    brightness: Brightness.light,
    paper: Color(0xFFF6F0E5),
    surface: Color(0xFFFFFBF4),
    ink: Color(0xFF1C1A17),
    muted: Color(0xFF6E675B),
    hairline: Color(0xFFE5DAC8),
    ember: Color(0xFFA94B2F),
    onEmber: Color(0xFFFFFBF4),
    emberSoft: Color(0xFFF2DCD2),
    moss: Color(0xFF5F6F57),
    gold: Color(0xFFB58B45),
    danger: Color(0xFF9E3B32),
  );

  static const StillPalette dark = StillPalette(
    brightness: Brightness.dark,
    paper: Color(0xFF12100E),
    surface: Color(0xFF1C1916),
    ink: Color(0xFFF3ECDF),
    muted: Color(0xFFA89E8D),
    hairline: Color(0xFF302A22),
    ember: Color(0xFFE18962),
    onEmber: Color(0xFF1C1916),
    emberSoft: Color(0xFF3A241B),
    moss: Color(0xFF95A585),
    gold: Color(0xFFD6B36C),
    danger: Color(0xFFE08A80),
  );

  final Brightness brightness;
  final Color paper;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color hairline;
  final Color ember;
  final Color onEmber;
  final Color emberSoft;
  final Color moss;
  final Color gold;
  final Color danger;

  bool get isDark => brightness == Brightness.dark;

  static StillPalette of(BuildContext context) {
    final StillPalette? palette = Theme.of(context).extension<StillPalette>();
    assert(palette != null, 'StillPalette is missing from the theme.');
    return palette!;
  }

  @override
  StillPalette copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? hairline,
    Color? ember,
    Color? onEmber,
    Color? emberSoft,
    Color? moss,
    Color? gold,
    Color? danger,
  }) {
    return StillPalette(
      brightness: brightness ?? this.brightness,
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      ember: ember ?? this.ember,
      onEmber: onEmber ?? this.onEmber,
      emberSoft: emberSoft ?? this.emberSoft,
      moss: moss ?? this.moss,
      gold: gold ?? this.gold,
      danger: danger ?? this.danger,
    );
  }

  @override
  StillPalette lerp(ThemeExtension<StillPalette>? other, double t) {
    if (other is! StillPalette) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return StillPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      paper: mix(paper, other.paper),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      hairline: mix(hairline, other.hairline),
      ember: mix(ember, other.ember),
      onEmber: mix(onEmber, other.onEmber),
      emberSoft: mix(emberSoft, other.emberSoft),
      moss: mix(moss, other.moss),
      gold: mix(gold, other.gold),
      danger: mix(danger, other.danger),
    );
  }
}

extension StillPaletteContext on BuildContext {
  StillPalette get still => StillPalette.of(this);
}
