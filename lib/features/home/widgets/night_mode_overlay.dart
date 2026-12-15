import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/app_icon.dart';

/// Pure-black night screen with a very dim clock, date and temperature.
/// Tapping anywhere dismisses; brightness and wake locks are untouched.
class NightModeOverlay extends StatefulWidget {
  const NightModeOverlay({
    super.key,
    required this.onDismiss,
    this.temperatureText,
  });

  final VoidCallback onDismiss;
  final String? temperatureText;

  @override
  State<NightModeOverlay> createState() => _NightModeOverlayState();
}

class _NightModeOverlayState extends State<NightModeOverlay> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  void _scheduleTick() {
    _timer?.cancel();
    final now = DateTime.now();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    _timer = Timer(next.difference(now) + const Duration(milliseconds: 80), () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(_now);
    final date = DateFormat('EEEE, d MMMM', locale).format(_now);

    return Semantics(
      button: true,
      label: 'Exit night mode',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onDismiss,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            children: [
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: l.dp(40)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 216,
                            fontWeight: FontWeight.w300,
                            fontVariations: const [FontVariation('wght', 300)],
                            height: 0.96,
                            letterSpacing: -8,
                            color: Colors.white.withValues(alpha: 0.20),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          date,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 40 * LayoutScale.textScale,
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation('wght', 500)],
                            height: 1.1,
                            color: Colors.white.withValues(alpha: 0.13),
                          ),
                        ),
                        if (widget.temperatureText != null) ...[
                          const SizedBox(height: 18),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                'assets/icons/thermometer.svg',
                                size: 34,
                                color: Colors.white.withValues(alpha: 0.11),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                widget.temperatureText!,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 34 * LayoutScale.textScale,
                                  fontWeight: FontWeight.w600,
                                  fontVariations: const [
                                    FontVariation('wght', 600),
                                  ],
                                  color: Colors.white.withValues(alpha: 0.11),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: l.dp(36),
                child: Center(
                  child: Text(
                    'Tap anywhere to dismiss',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(24),
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
