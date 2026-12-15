import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

/// Flat instruments and satin-finished touch surfaces share the same insets.
class CockpitPanel extends StatelessWidget {
  const CockpitPanel({
    super.key,
    required this.child,
    this.padding,
    this.radius = 20,
    this.color,
    this.borderColor,
    this.borderWidth = 2,
    this.raised = false,
    this.showShadow = true,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.pressedScale = 0.985,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final bool raised;
  final bool showShadow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final strokeWidth = l.dp(borderWidth);
    final r = l.dp(radius);
    final decoration = raised
        ? colors.raisedSurface(
            radius: r,
            borderWidth: strokeWidth,
            fill: color,
            stroke: borderColor,
            shadowed: showShadow,
          )
        : BoxDecoration(
            color: color ?? colors.surface,
            borderRadius: BorderRadius.circular(r),
            border: Border.all(
              color: borderColor ?? colors.border,
              width: strokeWidth,
            ),
          );
    final content = Container(
      padding: padding ?? EdgeInsets.all(l.dp(24)),
      decoration: decoration,
      child: child,
    );
    if (onTap == null && onLongPress == null) return content;
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      pressedScale: pressedScale,
      borderRadius: BorderRadius.circular(r),
      child: content,
    );
  }
}
