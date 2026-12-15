import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';

/// Passive panel surface. Kept as a thin compatibility wrapper over the Mica
/// tokens; new screens use [CockpitPanel] directly.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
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
    final decoration = showShadow
        ? colors.raisedSurface(
            radius: l.dp(radius),
            borderWidth: l.dp(1.25),
            fill: color,
            stroke: borderColor,
          )
        : colors.flatSurface(
            radius: l.dp(radius),
            borderWidth: l.dp(1.25),
            fill: color,
            stroke: borderColor,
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
