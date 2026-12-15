import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/cockpit_panel.dart';

/// Digital speed readout with an OBD-II throttle bar or GPS caption.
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
                    height: l.dp(32),
                    padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(10)),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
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
                              fontVariations: const [
                                FontVariation('wght', 800),
                              ],
                              height: 1.2,
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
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
                        fontSize: l.sp(100),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1,
                        letterSpacing: l.sp(-4),
                        color: colors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'km/h',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(22),
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        height: 1.2,
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: l.dp(30),
              child: isGps
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Live speed from device GPS',
                        maxLines: 1,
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
