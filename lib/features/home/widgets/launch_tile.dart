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

  static const _fallbackTones = <AccentChoice>[
    AccentChoice.teal,
    AccentChoice.rose,
    AccentChoice.blue,
    AccentChoice.amber,
    AccentChoice.violet,
  ];

  AccentChoice? _categoryTone() {
    return switch (spec.iconAsset) {
      'assets/icons/navigation.svg' => AccentChoice.blue,
      'assets/icons/radio.svg' => AccentChoice.amber,
      'assets/icons/layout-grid.svg' => AccentChoice.violet,
      _ => null,
    };
  }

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
        chipSize = 104 * l.scale;
        iconSize = 50 * l.scale;
        radius = 22;
        titleSize = l.sp(32);
        subtitleSize = l.sp(21);
        gap = l.dp(14);
        horizontal = false;
      case LaunchTileStyle.pilot:
        chipSize = 94 * l.scale;
        iconSize = 44 * l.scale;
        radius = 20;
        titleSize = l.sp(30);
        subtitleSize = l.sp(20);
        gap = l.dp(14);
        horizontal = true;
      case LaunchTileStyle.mini:
        chipSize = 60 * l.scale;
        iconSize = 29 * l.scale;
        radius = 18;
        titleSize = l.sp(25);
        subtitleSize = l.sp(18);
        gap = l.dp(10);
        horizontal = true;
      case LaunchTileStyle.vertical:
        chipSize = 68 * l.scale;
        iconSize = 34 * l.scale;
        radius = 18;
        titleSize = l.sp(24);
        subtitleSize = null;
        gap = l.dp(10);
        horizontal = false;
      case LaunchTileStyle.dense:
        chipSize = 58 * l.scale;
        iconSize = 29 * l.scale;
        radius = 18;
        titleSize = l.sp(22);
        subtitleSize = null;
        gap = l.dp(8);
        horizontal = false;
    }

    // Fixed shortcuts carry a quiet color anchor so the deck scans quickly.
    // Playing music takes precedence and uses the driver's chosen accent.
    final category = _categoryTone();
    Color glyphColor;
    Color chipFill;
    if (active) {
      glyphColor = colors.accentInk;
      chipFill = colors.accent;
    } else if (placeholder) {
      glyphColor = colors.inkMuted;
      chipFill = colors.surfaceLayer;
    } else if (spec.iconBytes != null) {
      glyphColor = colors.ink;
      chipFill = colors.surfaceLayer;
    } else if (spec.iconAsset == 'assets/icons/music.svg') {
      glyphColor = colors.accent;
      chipFill = Color.alphaBlend(
        glyphColor.withValues(alpha: colors.isDark ? 0.16 : 0.12),
        colors.surfaceLayer,
      );
    } else {
      final tone =
          category ??
          _fallbackTones[spec.iconAsset.codeUnits.fold<int>(
                0,
                (sum, unit) => sum + unit,
              ) %
              _fallbackTones.length];
      glyphColor = tone.accentFor(brightness);
      chipFill = Color.alphaBlend(
        glyphColor.withValues(alpha: colors.isDark ? 0.16 : 0.12),
        colors.surfaceLayer,
      );
    }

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
        ? AppIconImage(bytes: spec.iconBytes, size: iconSize * 0.98)
        : AppIcon(spec.iconAsset, size: iconSize * 1.08, color: glyphColor);

    final chip = Container(
      width: chipSize,
      height: chipSize,
      decoration: BoxDecoration(
        color: chipFill,
        borderRadius: BorderRadius.circular(chipSize * 0.24),
      ),
      alignment: Alignment.center,
      child: iconWidget,
    );

    final labelAlignment = horizontal ? Alignment.centerLeft : Alignment.center;
    final labelTextAlign = horizontal ? TextAlign.start : TextAlign.center;
    final titleText = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: labelAlignment,
      child: Text(
        spec.title,
        maxLines: 1,
        softWrap: false,
        textAlign: labelTextAlign,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: titleSize,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation('wght', 700)],
          height: 1.12,
          letterSpacing: l.sp(-0.3),
          color: active ? colors.accent : colors.ink,
        ),
      ),
    );

    final subText = spec.subtitle == null || subtitleSize == null
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: labelAlignment,
            child: Text(
              spec.subtitle!,
              maxLines: 1,
              softWrap: false,
              textAlign: labelTextAlign,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: subtitleSize,
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                height: 1.2,
                color: placeholder ? colors.accent : colors.inkMuted,
              ),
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
                      SizedBox(height: l.dp(3)),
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
                      SizedBox(height: l.dp(3)),
                      subText,
                    ],
                  ],
                ),
              ),
            ],
          );

    final padding = horizontal
        ? EdgeInsets.symmetric(horizontal: l.dp(16), vertical: l.dp(10))
        : EdgeInsets.symmetric(horizontal: l.dp(10), vertical: l.dp(12));

    final r = l.dp(radius);
    final Container inner;
    if (placeholder) {
      inner = Container(
        padding: padding,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(r),
        ),
        alignment: Alignment.center,
        child: body,
      );
    } else {
      inner = Container(
        padding: padding,
        decoration: colors.raisedSurface(
          radius: r,
          borderWidth: l.dp(active ? 1.5 : 1.25),
          fill: active ? colors.accentSoft : null,
          stroke: active ? colors.accent : null,
          glow: active ? colors.accent : null,
        ),
        alignment: horizontal ? Alignment.centerLeft : Alignment.center,
        child: body,
      );
    }

    final tileContent = Stack(
      children: [
        Positioned.fill(
          child: placeholder
              ? CustomPaint(
                  foregroundPainter: _DashedBorderPainter(
                    color: colors.accent.withValues(alpha: 0.5),
                    strokeWidth: l.dp(1.25),
                    radius: r,
                  ),
                  child: inner,
                )
              : inner,
        ),
        if (placeholder)
          Positioned(
            top: l.dp(9),
            right: l.dp(9),
            child: Container(
              width: l.dp(28),
              height: l.dp(28),
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AppIcon(
                'assets/icons/plus.svg',
                size: l.dp(16),
                color: colors.accentInk,
              ),
            ),
          ),
        if (active)
          Positioned(
            top: l.dp(12),
            right: l.dp(14),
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
    const dash = 8.0;
    const gap = 6.0;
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
    return oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.color != color;
  }
}
