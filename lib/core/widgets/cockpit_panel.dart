import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

/// Architectural cockpit panel: passive plinths stay calm with a 1 dp hairline
/// and satin vertical depth; raised touch surfaces add a crisp top-edge
/// specular rim, grounded depth shadow and optional accent halo.
class CockpitPanel extends StatelessWidget {
  const CockpitPanel({
    super.key,
    required this.child,
    this.padding,
    this.radius = 20,
    this.color,
    this.borderColor,
    this.borderWidth = 1.0,
    this.raised = false,
    this.showShadow = true,
    this.glowColor,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.pressedScale = 0.982,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final bool raised;
  final bool showShadow;
  final Color? glowColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final r = l.dp(radius);
    final strokeWidth = l.dp(borderWidth);
    final decoration = raised
        ? colors.raisedSurface(
            radius: r,
            borderWidth: strokeWidth,
            fill: color,
            stroke: borderColor,
            shadowed: showShadow,
            glow: glowColor,
          )
        : colors.flatSurface(
            radius: r,
            borderWidth: strokeWidth,
            fill: color,
            stroke: borderColor,
          );
    final rimColor = glowColor != null
        ? glowColor!.withValues(alpha: colors.isDark ? 0.55 : 0.4)
        : colors.topHighlight;
    final inner = Padding(
      padding: padding ?? EdgeInsets.all(l.dp(20)),
      child: child,
    );
    final content = Container(
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: raised
          ? Stack(
              fit: StackFit.passthrough,
              children: [
                inner,
                Positioned(
                  top: 0,
                  left: r * 0.65,
                  right: r * 0.65,
                  height: 1,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            rimColor.withValues(alpha: 0),
                            rimColor,
                            rimColor.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : inner,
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
