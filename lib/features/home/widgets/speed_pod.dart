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
        padding: EdgeInsets.symmetric(horizontal: l.dp(22), vertical: l.dp(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: l.dp(30),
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
                      horizontal: l.dp(11),
                      vertical: l.dp(4),
                    ),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(8)),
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
                            fontVariations: const [FontVariation('wght', 700)],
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
                          fontVariations: const [FontVariation('wght', 800)],
                          height: 0.84,
                          letterSpacing: -4.5,
                          color: colors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'km/h',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(21),
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          height: 1,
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
                            fontVariations: const [FontVariation('wght', 600)],
                            height: 1,
                            color: colors.inkMuted,
                          ),
                        ),
                        SizedBox(width: l.dp(12)),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              height: l.dp(8),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: throttle / 100),
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOut,
                                builder: (context, value, _) {
                                  return Container(
                                    alignment: Alignment.centerLeft,
                                    decoration: BoxDecoration(
                                      color: colors.borderStrong,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: FractionallySizedBox(
                                      widthFactor: value.clamp(0.0, 1.0),
                                      heightFactor: 1,
                                      child: DecoratedBox(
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
                        ),
                        SizedBox(width: l.dp(12)),
                        Text(
                          '${throttle.round()}%',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(22),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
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
