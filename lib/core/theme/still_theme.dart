import 'package:material_ui/material_ui.dart';

import 'still_palette.dart';

/// Quiet editorial theme: warm paper, ink type, a single ember accent.
abstract final class StillTheme {
  static ThemeData light() => _build(StillPalette.light);

  static ThemeData dark() => _build(StillPalette.dark);

  static ThemeData _build(StillPalette palette) {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: palette.ember,
      brightness: palette.brightness,
    );
    final ColorScheme scheme = base.copyWith(
      primary: palette.ember,
      onPrimary: palette.onEmber,
      primaryContainer: palette.emberSoft,
      onPrimaryContainer: palette.ink,
      secondary: palette.moss,
      onSecondary: palette.onEmber,
      secondaryContainer: palette.surface,
      onSecondaryContainer: palette.ink,
      surface: palette.paper,
      onSurface: palette.ink,
      onSurfaceVariant: palette.muted,
      outline: palette.hairline,
      outlineVariant: palette.hairline,
      error: palette.danger,
      onError: palette.onEmber,
      surfaceContainerLowest: palette.paper,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surface,
      surfaceContainerHighest: palette.surface,
    );

    final TextTheme textTheme = _textTheme(palette)
        .apply(bodyColor: palette.ink, displayColor: palette.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.paper,
      canvasColor: palette.paper,
      dividerColor: palette.hairline,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashColor: palette.emberSoft.withValues(alpha: 0.5),
      highlightColor: Colors.transparent,
      hoverColor: palette.ink.withValues(alpha: 0.035),
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.paper,
        foregroundColor: palette.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        toolbarHeight: 64,
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.ember,
          foregroundColor: palette.onEmber,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(
            fontFamily: 'Instrument Sans',
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: BorderSide(color: palette.hairline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.ember,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: palette.muted,
          highlightColor: palette.emberSoft,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((
            Set<WidgetState> states,
          ) {
            return states.contains(WidgetState.selected)
                ? palette.emberSoft
                : Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((
            Set<WidgetState> states,
          ) {
            return states.contains(WidgetState.selected)
                ? palette.ember
                : palette.ink;
          }),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: palette.hairline),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelMedium),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.muted),
        labelStyle: textTheme.bodyMedium?.copyWith(color: palette.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.ember, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.danger, width: 1.4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.ember,
        inactiveTrackColor: palette.hairline,
        thumbColor: palette.ember,
        overlayColor: palette.emberSoft,
        trackHeight: 2,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        showValueIndicator: ShowValueIndicator.never,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.onEmber;
          }
          return palette.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.ember;
          }
          return palette.hairline;
        }),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.ember;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(palette.onEmber),
        side: BorderSide(color: palette.muted, width: 1.2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surface,
        selectedColor: palette.emberSoft,
        disabledColor: palette.surface,
        side: BorderSide(color: palette.hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: textTheme.labelMedium?.copyWith(color: palette.ink),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: palette.ember,
        ),
        checkmarkColor: palette.ember,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.emberSoft,
        height: 72,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? palette.ink : palette.muted,
            letterSpacing: 0.6,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? palette.ember : palette.muted,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.paper,
        indicatorColor: palette.emberSoft,
        selectedIconTheme: IconThemeData(color: palette.ember, size: 22),
        unselectedIconTheme: IconThemeData(color: palette.muted, size: 22),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: palette.ink,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: palette.muted,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.paper,
        modalBackgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: textTheme.headlineMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: palette.paper),
        actionTextColor: palette.ember,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: palette.paper),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        waitDuration: const Duration(milliseconds: 500),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(
          palette.muted.withValues(alpha: 0.35),
        ),
        radius: const Radius.circular(999),
        thickness: const WidgetStatePropertyAll<double>(6),
      ),
      listTileTheme: ListTileThemeData(
        textColor: palette.ink,
        iconColor: palette.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.ember,
        linearTrackColor: palette.hairline,
        linearMinHeight: 2,
      ),
    );
  }

  static TextTheme _textTheme(StillPalette palette) {
    TextStyle serif(
      double size,
      double height,
      double weight, {
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: 'Fraunces',
        fontSize: size,
        height: height,
        letterSpacing: letterSpacing,
        fontWeight: _weight(weight),
        fontVariations: <FontVariation>[FontVariation('wght', weight)],
        color: palette.ink,
      );
    }

    TextStyle sans(
      double size,
      double height,
      double weight, {
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: 'Instrument Sans',
        fontSize: size,
        height: height,
        letterSpacing: letterSpacing,
        fontWeight: _weight(weight),
        fontVariations: <FontVariation>[FontVariation('wght', weight)],
        color: palette.ink,
      );
    }

    return TextTheme(
      displayLarge: serif(64, 1.02, 400, letterSpacing: -1.8),
      displayMedium: serif(50, 1.04, 400, letterSpacing: -1.2),
      displaySmall: serif(38, 1.08, 400, letterSpacing: -0.6),
      headlineLarge: serif(30, 1.12, 450, letterSpacing: -0.3),
      headlineMedium: serif(24, 1.16, 500),
      headlineSmall: serif(20, 1.2, 500),
      titleLarge: sans(20, 1.25, 600, letterSpacing: -0.1),
      titleMedium: sans(16, 1.3, 600),
      titleSmall: sans(14, 1.3, 600),
      bodyLarge: sans(16, 1.6, 400),
      bodyMedium: sans(14, 1.55, 400),
      bodySmall: sans(12, 1.5, 400),
      labelLarge: sans(14, 1.2, 600, letterSpacing: 0.1),
      labelMedium: sans(12, 1.2, 600, letterSpacing: 0.3),
      labelSmall: sans(11, 1.2, 600, letterSpacing: 1.3),
    );
  }

  static FontWeight _weight(double value) {
    if (value <= 350) {
      return FontWeight.w300;
    }
    if (value <= 450) {
      return FontWeight.w400;
    }
    if (value <= 550) {
      return FontWeight.w500;
    }
    if (value <= 650) {
      return FontWeight.w600;
    }
    return FontWeight.w700;
  }
}
