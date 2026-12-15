import 'dart:typed_data';

import 'package:flutter/material.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
        radius = 30;
        titleSize = l.sp(36);
        subtitleSize = l.sp(24);
        gap = l.dp(18);
        horizontal = false;
      case LaunchTileStyle.pilot:
        chipSize = 112 * l.scale;
        iconSize = 56 * l.scale;
        radius = 28;
        titleSize = l.sp(34);
        subtitleSize = l.sp(22);
        gap = l.dp(16);
        horizontal = true;
      case LaunchTileStyle.mini:
        chipSize = 68 * l.scale;
        iconSize = 34 * l.scale;
        radius = 24;
        titleSize = l.sp(28);
        subtitleSize = l.sp(20);
        gap = l.dp(12);
        horizontal = true;
      case LaunchTileStyle.vertical:
        chipSize = 72 * l.scale;
        iconSize = 38 * l.scale;
        radius = 24;
        titleSize = l.sp(26);
        subtitleSize = null;
        gap = l.dp(12);
        horizontal = false;
      case LaunchTileStyle.dense:
        chipSize = 66 * l.scale;
        iconSize = 36 * l.scale;
        radius = 24;
        titleSize = l.sp(24);
        subtitleSize = null;
        gap = l.dp(10);
        horizontal = false;
    }

    final surfaceFill = active
        ? colors.accentSoft
        : (placeholder ? colors.surface : colors.surfaceStrong);
    final strokeColor = active
        ? colors.accent
        : (placeholder
              ? colors.accent.withValues(alpha: 0.42)
              : colors.borderStrong);
    final strokeWidth = l.dp(active ? 3 : 2.5);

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
            size: iconSize,
            color: active
                ? colors.accentInk
                : (placeholder ? colors.inkMuted : colors.ink),
          );

    final chip = Container(
      width: chipSize,
      height: chipSize,
      decoration: BoxDecoration(
        color: active ? colors.accent : colors.surfaceLayer,
        borderRadius: BorderRadius.circular(chipSize * 0.27),
        border: Border.all(
          color: active ? colors.accent : colors.border,
          width: l.dp(1.5),
        ),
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
        fontWeight: FontWeight.w800,
        fontVariations: const [FontVariation('wght', 800)],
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
              color: placeholder || active ? colors.accent : colors.inkMuted,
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

    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: placeholder ? null : surfaceFill,
        gradient: (placeholder || !active)
            ? (placeholder
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: isDark ? 0.05 : 0.0),
                          surfaceFill,
                        ),
                        surfaceFill,
                      ],
                    ))
            : null,
        borderRadius: BorderRadius.circular(l.dp(radius)),
        border: placeholder
            ? null
            : Border.all(color: strokeColor, width: strokeWidth),
        boxShadow: placeholder
            ? null
            : [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: isDark ? 0.30 : 0.08),
                  blurRadius: l.dp(16),
                  offset: Offset(0, l.dp(5)),
                ),
              ],
      ),
      alignment: horizontal ? Alignment.centerLeft : Alignment.center,
      child: body,
    );

    final tileContent = Stack(
      children: [
        Positioned.fill(
          child: placeholder
              ? CustomPaint(
                  painter: _DashedBorderPainter(
                    color: strokeColor,
                    strokeWidth: strokeWidth,
                    radius: l.dp(radius),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(l.dp(radius)),
                    ),
                    alignment: Alignment.center,
                    padding: padding,
                    child: body,
                  ),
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
