import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/accent_choice.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_image.dart';
import '../../../core/widgets/pressable.dart';
import 'music_equalizer.dart';

class LaunchSpec {
  const LaunchSpec({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.assigned,
    required this.onTap,
    this.onLongPress,
    this.longPressHint,
    this.iconBytes,
    this.showEqualizer = false,
  });

  final String title;
  final String? subtitle;
  final String iconAsset;
  final bool assigned;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? longPressHint;
  final Uint8List? iconBytes;
  final bool showEqualizer;
}

enum LaunchTileStyle { hero, pilot, mini, vertical, dense }

/// One tile in the Home launch deck. Labels live inside the card so the whole
/// cell is a single large touch target.
class LaunchTile extends StatelessWidget {
  const LaunchTile({super.key, required this.spec, required this.style});

  final LaunchSpec spec;
  final LaunchTileStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final active = spec.showEqualizer;
    final placeholder = !spec.assigned;
    final brightness = Theme.of(context).brightness;

    final double chipSize;
    final double iconSize;
    final double radius;
    final double titleSize;
    final double? subtitleSize;
    final double gap;
    final bool horizontal;

    switch (style) {
      case LaunchTileStyle.hero:
        chipSize = 120 * l.scale;
        iconSize = 62 * l.scale;
        radius = 20;
        titleSize = l.sp(36);
        subtitleSize = l.sp(24);
        gap = l.dp(18);
        horizontal = false;
      case LaunchTileStyle.pilot:
        chipSize = 112 * l.scale;
        iconSize = 56 * l.scale;
        radius = 18;
        titleSize = l.sp(34);
        subtitleSize = l.sp(22);
        gap = l.dp(16);
        horizontal = true;
      case LaunchTileStyle.mini:
        chipSize = 68 * l.scale;
        iconSize = 34 * l.scale;
        radius = 16;
        titleSize = l.sp(28);
        subtitleSize = l.sp(20);
        gap = l.dp(12);
        horizontal = true;
      case LaunchTileStyle.vertical:
        chipSize = 72 * l.scale;
        iconSize = 38 * l.scale;
        radius = 16;
        titleSize = l.sp(26);
        subtitleSize = null;
        gap = l.dp(12);
        horizontal = false;
      case LaunchTileStyle.dense:
        chipSize = 66 * l.scale;
        iconSize = 36 * l.scale;
        radius = 16;
        titleSize = l.sp(24);
        subtitleSize = null;
        gap = l.dp(10);
        horizontal = false;
    }

    // Color anchors distinguish the main shortcuts at a glance. A playing
    // session takes precedence and uses the driver's chosen accent.
    final tint = switch (spec.iconAsset) {
      'assets/icons/navigation.svg' => AccentChoice.blue,
      'assets/icons/radio.svg' => AccentChoice.amber,
      'assets/icons/layout-grid.svg' => AccentChoice.violet,
      _ => null,
    };
    final glyph = tint?.accentFor(brightness) ?? colors.accent;
    final chipFill = Color.alphaBlend(
      glyph.withValues(alpha: 0.13),
      colors.surfaceStrong,
    );

    final semantics = StringBuffer(spec.title);
    if (spec.subtitle != null && spec.subtitle!.isNotEmpty) {
      semantics.write(', ${spec.subtitle}');
    }
    semantics.write('. Tap to open.');
    if (spec.onLongPress != null) {
      semantics.write(
        ' Long press to ${spec.longPressHint ?? 'change the app'}.',
      );
    }
    if (active) semantics.write(' Music playing.');

    final iconWidget = spec.iconBytes != null
        ? AppIconImage(bytes: spec.iconBytes, size: iconSize * 0.95)
        : AppIcon(
            spec.iconAsset,
            size: iconSize * 1.12,
            color: active
                ? colors.accentInk
                : (placeholder ? colors.inkMuted : glyph),
          );

    final chip = Container(
      width: chipSize,
      height: chipSize,
      decoration: BoxDecoration(
        color: active
            ? colors.accent
            : (placeholder || spec.iconBytes != null
                  ? colors.surfaceLayer
                  : chipFill),
        borderRadius: BorderRadius.circular(chipSize * 0.23),
      ),
      alignment: Alignment.center,
      child: iconWidget,
    );

    final titleText = Text(
      spec.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: titleSize,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
        height: 1.12,
        letterSpacing: l.sp(-0.3),
        color: active ? colors.accent : colors.ink,
      ),
    );

    final subText = spec.subtitle == null || subtitleSize == null
        ? null
        : Text(
            spec.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: horizontal ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: subtitleSize,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
              height: 1.2,
              color: placeholder ? colors.accent : colors.inkMuted,
            ),
          );

    final Widget body = horizontal
        ? Row(
            children: [
              chip,
              SizedBox(width: gap),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleText,
                    if (subText != null) ...[
                      SizedBox(height: l.dp(4)),
                      subText,
                    ],
                  ],
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              chip,
              SizedBox(height: gap),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: l.dp(8)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    titleText,
                    if (subText != null) ...[
                      SizedBox(height: l.dp(4)),
                      subText,
                    ],
                  ],
                ),
              ),
            ],
          );

    final padding = horizontal
        ? EdgeInsets.symmetric(horizontal: l.dp(16), vertical: l.dp(12))
        : EdgeInsets.symmetric(horizontal: l.dp(10), vertical: l.dp(14));

    final r = l.dp(radius);
    final inner = Container(
      padding: padding,
      decoration: placeholder
          ? BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(r),
            )
          : colors.raisedSurface(
              radius: r,
              borderWidth: l.dp(active ? 3 : 2.5),
              fill: active ? colors.accentSoft : null,
              stroke: active ? colors.accent : null,
            ),
      alignment: horizontal && !placeholder
          ? Alignment.centerLeft
          : Alignment.center,
      child: body,
    );

    final tileContent = Stack(
      children: [
        Positioned.fill(
          child: placeholder
              ? CustomPaint(
                  foregroundPainter: _DashedBorderPainter(
                    color: colors.accent.withValues(alpha: 0.52),
                    strokeWidth: l.dp(2),
                    radius: r,
                  ),
                  child: inner,
                )
              : inner,
        ),
        if (placeholder)
          Positioned(
            top: l.dp(10),
            right: l.dp(10),
            child: Container(
              width: l.dp(34),
              height: l.dp(34),
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AppIcon(
                'assets/icons/plus.svg',
                size: l.dp(20),
                color: colors.accentInk,
              ),
            ),
          ),
        if (active)
          Positioned(
            top: l.dp(14),
            right: l.dp(16),
            child: MusicEqualizer(compact: style != LaunchTileStyle.pilot),
          ),
      ],
    );

    return Pressable(
      onTap: spec.onTap,
      onLongPress: spec.onLongPress,
      semanticLabel: semantics.toString(),
      pressedScale: 0.97,
      child: tileContent,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  final Color color;
  final double strokeWidth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 12.0;
    const gap = 8.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}
