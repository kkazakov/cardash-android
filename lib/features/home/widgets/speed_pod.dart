import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/cockpit_panel.dart';

/// Instrument speed pod: clean central readout and optional throttle bar
/// (OBD-II). GPS mode shows the same readout without a redundant caption.
class SpeedPod extends StatelessWidget {
  const SpeedPod({
    super.key,
    required this.speedKmh,
    required this.source,
    this.throttlePercent,
    this.isGps = false,
  });

  final double? speedKmh;
  final String source;
  final double? throttlePercent;
  final bool isGps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final speedText = speedKmh == null ? '—' : speedKmh!.round().toString();
    final throttle = (throttlePercent ?? 0).clamp(0.0, 100.0);
    final semanticSpeed = speedKmh == null
        ? 'Speed unavailable'
        : '${speedKmh!.round()} kilometers per hour from $source';

    return Semantics(
      container: true,
      label: semanticSpeed,
      child: CockpitPanel(
        radius: 22,
        padding: EdgeInsets.symmetric(horizontal: l.dp(22), vertical: l.dp(14)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (speedKmh != null)
              Positioned(
                top: -l.dp(40),
                left: 0,
                right: 0,
                height: l.dp(190),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.72,
                        colors: [
                          colors.accent.withValues(
                            alpha: colors.isDark ? 0.085 : 0.055,
                          ),
                          colors.accent.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: l.dp(32),
                  child: Row(
                    children: [
                      Text(
                        'Speed',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(19),
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          height: 1,
                          color: colors.inkMuted,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: l.dp(12),
                          vertical: l.dp(5),
                        ),
                        decoration: BoxDecoration(
                          color: colors.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.accent.withValues(
                              alpha: colors.isDark ? 0.28 : 0.20,
                            ),
                            width: l.dp(1.0),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: l.dp(7),
                              height: l.dp(7),
                              decoration: BoxDecoration(
                                color: colors.accent,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.accent.withValues(alpha: 0.6),
                                    blurRadius: l.dp(6),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: l.dp(7)),
                            Text(
                              source,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(16),
                                fontWeight: FontWeight.w700,
                                fontVariations: const [
                                  FontVariation('wght', 700),
                                ],
                                height: 1,
                                color: colors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            speedText,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 100,
                              fontWeight: FontWeight.w800,
                              fontVariations: const [
                                FontVariation('wght', 800),
                              ],
                              height: 0.84,
                              letterSpacing: -4.8,
                              color: colors.ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'km/h',
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(20),
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              height: 1,
                              letterSpacing: 0.4,
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: l.dp(28),
                  child: isGps
                      ? const SizedBox.shrink()
                      : Row(
                          children: [
                            Text(
                              'Throttle',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(19),
                                fontWeight: FontWeight.w600,
                                fontVariations: const [
                                  FontVariation('wght', 600),
                                ],
                                height: 1,
                                color: colors.inkMuted,
                              ),
                            ),
                            SizedBox(width: l.dp(12)),
                            Expanded(
                              child: SizedBox(
                                height: l.dp(10),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: throttle / 100),
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeOut,
                                  builder: (context, value, _) {
                                    return CustomPaint(
                                      painter: _SegmentedThrottlePainter(
                                        progress: value.clamp(0.0, 1.0),
                                        activeColor: colors.accent,
                                        inactiveColor: colors.surfaceLayer,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: l.dp(12)),
                            Text(
                              '${throttle.round()}%',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(22),
                                fontWeight: FontWeight.w700,
                                fontVariations: const [
                                  FontVariation('wght', 700),
                                ],
                                height: 1,
                                color: colors.ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedThrottlePainter extends CustomPainter {
  const _SegmentedThrottlePainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    const segments = 16;
    const gap = 3.0;
    final segWidth = (size.width - gap * (segments - 1)) / segments;
    if (segWidth <= 0) return;
    final radius = Radius.circular(size.height / 2);
    final exactLit = progress * segments;

    final inactivePaint = Paint()..color = inactiveColor;
    final activePaint = Paint()..color = activeColor;

    for (var i = 0; i < segments; i++) {
      final left = i * (segWidth + gap);
      final rect = Rect.fromLTWH(left, 0, segWidth, size.height);
      final rrect = RRect.fromRectAndRadius(rect, radius);
      final fillFraction = (exactLit - i).clamp(0.0, 1.0);
      if (fillFraction <= 0) {
        canvas.drawRRect(rrect, inactivePaint);
      } else if (fillFraction >= 1) {
        canvas.drawRRect(rrect, activePaint);
      } else {
        canvas.drawRRect(rrect, inactivePaint);
        final partial = Paint()
          ..color = Color.lerp(inactiveColor, activeColor, fillFraction)!;
        canvas.drawRRect(rrect, partial);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedThrottlePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}
