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
    final batteryColor = status.batteryLevel <= 15 && !status.charging
        ? colors.danger
        : (status.charging ? colors.accent : colors.ink);
    final buttonHeight = l.dp(76);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: buttonHeight,
          padding: EdgeInsets.symmetric(horizontal: l.dp(22)),
          decoration: colors.flatSurface(
            radius: 999,
            borderWidth: l.dp(1.0),
            stroke: colors.borderStrong,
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
                  size: l.dp(28),
                  color: status.wifi ? colors.ink : colors.inkDim,
                ),
              ),
              if (showBattery) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: l.dp(14)),
                  child: Container(
                    width: l.dp(1),
                    height: l.dp(26),
                    color: colors.borderStrong,
                  ),
                ),
                _BatteryGlyph(
                  level: status.batteryLevel,
                  charging: status.charging,
                  color: batteryColor,
                ),
                SizedBox(width: l.dp(9)),
                Text(
                  '${status.batteryLevel}%',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(26),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1,
                    color: colors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (status.charging) ...[
                  SizedBox(width: l.dp(7)),
                  AppIcon(
                    'assets/icons/battery-charging.svg',
                    size: l.dp(22),
                    color: colors.accent,
                  ),
                ],
              ],
            ],
          ),
        ),
        if (onOpenSettings != null) ...[
          SizedBox(width: l.dp(10)),
          Pressable(
            onTap: onOpenSettings,
            semanticLabel: 'Settings',
            pressedScale: 0.96,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: buttonHeight,
                  padding: EdgeInsets.fromLTRB(l.dp(20), 0, l.dp(24), 0),
                  decoration: colors.raisedSurface(
                    radius: 999,
                    borderWidth: l.dp(1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: l.dp(36),
                        height: l.dp(36),
                        decoration: BoxDecoration(
                          color: colors.accentSoft,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          'assets/icons/settings.svg',
                          size: l.dp(20),
                          color: colors.accent,
                        ),
                      ),
                      SizedBox(width: l.dp(11)),
                      Text(
                        'Settings',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(25),
                          fontWeight: FontWeight.w700,
                          fontVariations: const [FontVariation('wght', 700)],
                          height: 1,
                          letterSpacing: l.sp(-0.3),
                          color: colors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showUpdateAvailable)
                  Positioned(
                    top: l.dp(2),
                    right: l.dp(6),
                    child: Container(
                      key: const Key('settings-update-dot'),
                      width: l.dp(16),
                      height: l.dp(16),
                      decoration: BoxDecoration(
                        color: colors.warning,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.surfaceStrong,
                          width: l.dp(2.5),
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
      width: l.dp(38),
      height: l.dp(20),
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
      ..strokeWidth = 2.0;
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
          const Radius.circular(2.5),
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
