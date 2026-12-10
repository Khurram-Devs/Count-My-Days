import 'package:material_ui/material_ui.dart';

import '../theme/still_palette.dart';

class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final BorderRadius radius = BorderRadius.circular(16);
    final BorderSide side = BorderSide(color: borderColor ?? palette.hairline);
    if (onTap != null) {
      return SizedBox(
        width: double.infinity,
        child: Material(
          color: color ?? palette.surface,
          shape: RoundedRectangleBorder(borderRadius: radius, side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: radius,
        border: Border.fromBorderSide(side),
      ),
      padding: padding,
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: color ?? palette.muted, letterSpacing: 1.5),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, indent: indent, endIndent: indent);
  }
}

class StatBlock extends StatelessWidget {
  const StatBlock({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
    this.align = CrossAxisAlignment.start,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: 26,
            height: 1.05,
            fontWeight: FontWeight.w500,
            fontVariations: const <FontVariation>[FontVariation('wght', 500)],
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: palette.muted,
            fontSize: 10,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
    if (onTap == null) {
      return content;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: content,
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.icon,
  });

  final String label;
  final Color? color;
  final Color? background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Color foreground = color ?? palette.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? palette.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: foreground, letterSpacing: 0.5, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

/// Horizontal page gutter shared by the shell header and every screen.
double pageGutter(BuildContext context) {
  final double width = MediaQuery.sizeOf(context).width;
  if (width < 640) {
    return 20;
  }
  if (width < 1020) {
    return 32;
  }
  return 48;
}

/// Centers page content and caps the measure on wide screens.
class PageContainer extends StatelessWidget {
  const PageContainer({
    super.key,
    required this.child,
    this.maxWidth = 1120,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final EdgeInsetsGeometry resolved =
        padding ??
        EdgeInsets.symmetric(horizontal: pageGutter(context), vertical: 8);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: resolved, child: child),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: palette.ink),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: palette.muted),
          ),
        ),
        if (action != null) ...<Widget>[const SizedBox(height: 18), action!],
      ],
    );
  }
}
