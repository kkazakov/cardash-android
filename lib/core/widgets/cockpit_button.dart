import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum CockpitButtonVariant { primary, raised, danger, ghost }

/// Large pill/rounded button used for every action that matters while driving.
class CockpitButton extends StatelessWidget {
  const CockpitButton({
    super.key,
    required this.label,
    this.onTap,
    this.iconAsset,
    this.icon,
    this.variant = CockpitButtonVariant.primary,
    this.height,
    this.minWidth,
    this.padding,
    this.fontSize,
    this.iconSize,
    this.expand = false,
    this.enabled = true,
    this.semanticLabel,
    this.radius = 16,
  });

  final String label;
  final VoidCallback? onTap;
  final String? iconAsset;
  final IconData? icon;
  final CockpitButtonVariant variant;
  final double? height;
  final double? minWidth;
  final EdgeInsetsGeometry? padding;
  final double? fontSize;
  final double? iconSize;
  final bool expand;
  final bool enabled;
  final String? semanticLabel;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final active = enabled && onTap != null;
    final Color fill;
    final Color fg;
    final Color stroke;
    switch (variant) {
      case CockpitButtonVariant.primary:
        fill = colors.accent;
        fg = colors.accentInk;
        stroke = colors.accent;
      case CockpitButtonVariant.raised:
        fill = colors.surfaceStrong;
        fg = colors.ink;
        stroke = colors.borderStrong;
      case CockpitButtonVariant.danger:
        fill = colors.dangerSoft;
        fg = colors.danger;
        stroke = colors.danger;
      case CockpitButtonVariant.ghost:
        fill = Colors.transparent;
        fg = colors.ink;
        stroke = colors.borderStrong;
    }
    final h = height ?? l.dp(78);
    final iconSz = iconSize ?? l.sp(28);
    final textSz = fontSize ?? l.sp(26);
    final decoration = variant == CockpitButtonVariant.raised
        ? colors.raisedSurface(radius: l.dp(radius), borderWidth: l.dp(2.5))
        : BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(l.dp(radius)),
            border: Border.all(color: stroke, width: l.dp(2.5)),
          );

    final content = Opacity(
      opacity: active ? 1 : 0.42,
      child: Container(
        height: h,
        constraints: minWidth == null
            ? null
            : BoxConstraints(minWidth: l.dp(minWidth!)),
        padding: padding ?? EdgeInsets.symmetric(horizontal: l.dp(26)),
        alignment: Alignment.center,
        decoration: decoration,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconAsset != null) ...[
              AppIcon(iconAsset!, size: iconSz, color: fg),
              SizedBox(width: l.dp(12)),
            ] else if (icon != null) ...[
              Icon(icon, size: iconSz, color: fg),
              SizedBox(width: l.dp(12)),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: textSz,
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  height: 1.1,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final button = active
        ? Pressable(
            onTap: onTap,
            semanticLabel: semanticLabel ?? label,
            pressedScale: 0.96,
            borderRadius: BorderRadius.circular(l.dp(radius)),
            child: content,
          )
        : content;
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
