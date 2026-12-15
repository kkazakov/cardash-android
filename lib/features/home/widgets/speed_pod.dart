import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/cockpit_panel.dart';

/// Instrument speed pod: open-bottom arc gauge, huge central readout and
/// optional throttle gain bar (OBD-II) or GPS caption.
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
    final progress = speedKmh == null
        ? 0.0
        : (speedKmh! / 150.0).clamp(0.05, 0.95);
    final throttle = (throttlePercent ?? 0).clamp(0.0, 100.0);
    final semanticSpeed = speedKmh == null
        ? 'Speed unavailable'
        : '${speedKmh!.round()} kilometers per hour from $source';

    return Semantics(
      container: true,
      label: semanticSpeed,
      child: CockpitPanel(
        padding: EdgeInsets.symmetric(horizontal: l.dp(26), vertical: l.dp(16)),
        child: Column(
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
                      fontSize: l.sp(22),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      height: 1,
                      color: colors.inkMuted,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: l.dp(16),
                      vertical: l.dp(6),
                    ),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(10)),
                      border: Border.all(
                        color: colors.accentSoft,
                        width: l.dp(2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: l.dp(10),
                          height: l.dp(10),
                          decoration: BoxDecoration(
                            color: colors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: l.dp(9)),
                        Text(
                          source,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(20),
                            fontWeight: FontWeight.w800,
                            fontVariations: const [FontVariation('wght', 800)],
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
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: 380,
                    height: 178,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(380, 178),
                          painter: _SpeedArcPainter(
                            progress: progress,
                            trackColor: colors.borderStrong,
                            tickColor: colors.inkDim,
                            activeColor: colors.accent,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 196,
                                height: 86,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    speedText,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 100,
                                      fontWeight: FontWeight.w800,
                                      fontVariations: const [
                                        FontVariation('wght', 800),
                                      ],
                                      height: 0.82,
                                      letterSpacing: -4,
                                      color: colors.ink,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'km/h',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  fontVariations: const [
                                    FontVariation('wght', 700),
                                  ],
                                  height: 1,
                                  color: colors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: l.dp(30),
              child: isGps
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Live speed from device GPS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(22),
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          height: 1,
                          color: colors.inkMuted,
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Text(
                          'Throttle',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(22),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            height: 1,
                            color: colors.inkMuted,
                          ),
                        ),
                        SizedBox(width: l.dp(14)),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: throttle / 100),
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOut,
                              builder: (context, value, _) {
                                return Container(
                                  height: l.dp(13),
                                  color: colors.surfaceLayer,
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: value.clamp(0.0, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: colors.accent,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: l.dp(14)),
                        Text(
                          '${throttle.round()}%',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(26),
                            fontWeight: FontWeight.w800,
                            fontVariations: const [FontVariation('wght', 800)],
                            height: 1,
                            color: colors.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeedArcPainter extends CustomPainter {
  _SpeedArcPainter({
    required this.progress,
    required this.trackColor,
    required this.tickColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color tickColor;
  final Color activeColor;

  // The dial is painted in a fixed viewBox, then scaled by the pod's FittedBox.
  // Leave the center clear for three digits, including the inner graduations.
  static const _center = Offset(190, 112);
  static const _start = 150 * math.pi / 180;
  static const _sweep = 240 * math.pi / 180;
  static final _dial = Rect.fromCenter(
    center: _center,
    width: 264,
    height: 202,
  );
  static final _ticks = _graduations();

  static Offset _point(double angle, [double inset = 0]) =>
      _center +
      Offset(
        (_dial.width / 2 - inset) * math.cos(angle),
        (_dial.height / 2 - inset) * math.sin(angle),
      );

  static Path _graduations() {
    final path = Path();
    for (var i = 0; i <= 30; i++) {
      final angle = _start + _sweep * i / 30;
      final outer = _point(angle, 13);
      final inner = _point(angle, i % 5 == 0 ? 24 : 18);
      path.moveTo(outer.dx, outer.dy);
      path.lineTo(inner.dx, inner.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = tickColor
      ..strokeWidth = 2;
    canvas.drawPath(_ticks, paint);
    paint
      ..color = trackColor
      ..strokeWidth = 10;
    canvas.drawArc(_dial, _start, _sweep, false, paint);
    if (progress == 0) return;
    final sweep = _sweep * progress;
    paint.color = activeColor;
    canvas.drawArc(_dial, _start, sweep, false, paint);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(_point(_start + sweep), 9, paint);
  }

  @override
  bool shouldRepaint(covariant _SpeedArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.tickColor != tickColor ||
        oldDelegate.activeColor != activeColor;
  }
}
