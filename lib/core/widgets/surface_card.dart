import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';

/// Passive panel surface. Kept as a thin compatibility wrapper over the new
/// design tokens; new screens use [CockpitPanel] directly.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.radius = 30,
    this.color,
    this.borderColor,
    this.showShadow = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final bool showShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final decoration = BoxDecoration(
      color: color ?? colors.surface,
      borderRadius: BorderRadius.circular(l.dp(radius)),
      border: Border.all(color: borderColor ?? colors.border, width: l.dp(2)),
      boxShadow: showShadow
          ? [
              BoxShadow(
                color: colors.shadow.withValues(alpha: isDark ? 0.24 : 0.045),
                blurRadius: l.dp(24),
                offset: Offset(0, l.dp(10)),
              ),
            ]
          : null,
    );

    final content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(l.dp(radius)),
        child: content,
      ),
    );
  }
}
