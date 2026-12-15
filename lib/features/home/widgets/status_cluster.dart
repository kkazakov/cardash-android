import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/system_status.dart';

/// Top-right status pill (Wi-Fi + battery) and the standalone Settings button.
class StatusCluster extends StatelessWidget {
  const StatusCluster({
    super.key,
    required this.status,
    this.showBattery = true,
    this.onOpenSettings,
    this.showUpdateAvailable = false,
  });

  final SystemStatus status;
  final bool showBattery;
  final VoidCallback? onOpenSettings;
  final bool showUpdateAvailable;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final batteryColor = status.batteryLevel <= 15 && !status.charging
        ? colors.danger
        : (status.charging ? colors.accent : colors.ink);
    final buttonHeight = l.dp(84);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: buttonHeight,
          padding: EdgeInsets.symmetric(horizontal: l.dp(26)),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(l.dp(26)),
            border: Border.all(color: colors.borderStrong, width: l.dp(2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: status.wifi ? 'Wi-Fi connected' : 'Wi-Fi disconnected',
                child: AppIcon(
                  status.wifi
                      ? 'assets/icons/wifi.svg'
                      : 'assets/icons/wifi-off.svg',
                  size: l.dp(32),
                  color: status.wifi ? colors.ink : colors.inkDim,
                ),
              ),
              if (showBattery) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                  child: Container(
                    width: l.dp(2),
                    height: l.dp(32),
                    color: colors.borderStrong,
                  ),
                ),
                _BatteryGlyph(
                  level: status.batteryLevel,
                  charging: status.charging,
                  color: batteryColor,
                ),
                SizedBox(width: l.dp(11)),
                Text(
                  '${status.batteryLevel}%',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(30),
                    fontWeight: FontWeight.w800,
                    fontVariations: const [FontVariation('wght', 800)],
                    height: 1,
                    color: colors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (status.charging) ...[
                  SizedBox(width: l.dp(8)),
                  AppIcon(
                    'assets/icons/battery-charging.svg',
                    size: l.dp(26),
                    color: colors.accent,
                  ),
                ],
              ],
            ],
          ),
        ),
        if (onOpenSettings != null) ...[
          SizedBox(width: l.dp(14)),
          Pressable(
            onTap: onOpenSettings,
            semanticLabel: 'Settings',
            pressedScale: 0.96,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: buttonHeight,
                  padding: EdgeInsets.fromLTRB(l.dp(24), 0, l.dp(28), 0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: isDark ? 0.06 : 0.0),
                          colors.surfaceStrong,
                        ),
                        colors.surfaceStrong,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(l.dp(26)),
                    border: Border.all(
                      color: colors.borderBright,
                      width: l.dp(2.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(
                          alpha: isDark ? 0.32 : 0.09,
                        ),
                        blurRadius: l.dp(16),
                        offset: Offset(0, l.dp(5)),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        'assets/icons/settings.svg',
                        size: l.dp(36),
                        color: colors.ink,
                      ),
                      SizedBox(width: l.dp(12)),
                      Text(
                        'Settings',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(30),
                          fontWeight: FontWeight.w800,
                          fontVariations: const [FontVariation('wght', 800)],
                          height: 1,
                          color: colors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showUpdateAvailable)
                  Positioned(
                    top: l.dp(-3),
                    right: l.dp(-3),
                    child: Container(
                      key: const Key('settings-update-dot'),
                      width: l.dp(20),
                      height: l.dp(20),
                      decoration: BoxDecoration(
                        color: colors.warning,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.surfaceStrong,
                          width: l.dp(3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _BatteryGlyph extends StatelessWidget {
  const _BatteryGlyph({
    required this.level,
    required this.charging,
    required this.color,
  });

  final int level;
  final bool charging;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    return SizedBox(
      width: l.dp(44),
      height: l.dp(24),
      child: CustomPaint(
        painter: _BatteryPainter(
          level: level,
          color: color,
          charging: charging,
        ),
      ),
    );
  }
}

class _BatteryPainter extends CustomPainter {
  _BatteryPainter({
    required this.level,
    required this.color,
    required this.charging,
  });

  final int level;
  final Color color;
  final bool charging;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Rect.fromLTWH(0, 1, size.width - 6, size.height - 2);
    final radius = Radius.circular(body.height * 0.28);
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final cap = Paint()..color = color;

    canvas.drawRRect(RRect.fromRectAndRadius(body, radius), outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width - 4.5,
          size.height * 0.32,
          4,
          size.height * 0.36,
        ),
        const Radius.circular(1.5),
      ),
      cap,
    );

    final inset = body.deflate(4);
    final fillWidth = inset.width * (level.clamp(0, 100) / 100);
    if (fillWidth > 0) {
      final fill = Paint()..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(inset.left, inset.top, fillWidth, inset.height),
          const Radius.circular(3),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BatteryPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.color != color ||
        oldDelegate.charging != charging;
  }
}
