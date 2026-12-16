import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/brand_dots.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../features/home/obd_controller.dart';
import '../../features/home/telemetry_settings_controller.dart';
import '../../features/home/weather_controller.dart';
import 'lock_controller.dart';
import 'pin_pad.dart';

/// Full-screen cold-start gate. Two-column split: clock context on the left,
/// oversized keypad plinth on the right.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _busy = false;
  Timer? _tick;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _shake.dispose();
    super.dispose();
  }

  void _onDigit(String digit) {
    if (_busy || _pin.length >= 4) return;
    final lock = context.read<LockController>();
    if (lock.isCoolingDown) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) {
      setState(() => _busy = true);
      Future<void>.delayed(const Duration(milliseconds: 110), _submit);
    }
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    if (!mounted) return;
    final lock = context.read<LockController>();
    final success = await lock.unlock(_pin);
    if (!mounted) return;
    if (success) return;
    setState(() {
      _pin = '';
      _busy = false;
    });
    _shake.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final lock = context.watch<LockController>();
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(now);
    final date = DateFormat('EEEE, d MMMM', locale).format(now);
    final error = lock.isCoolingDown
        ? 'Too many attempts. Try again in ${lock.cooldownSecondsRemaining}s.'
        : lock.errorMessage;

    final temperature = _tryTemperature(context);
    final temperatureText = temperature == null
        ? null
        : '${temperature.round()}°C';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: homeBackground(
                  colors,
                  Theme.of(context).brightness,
                ),
              ),
            ),
            Positioned(
              top: -220,
              left: -180,
              child: IgnorePointer(
                child: Container(
                  width: 680,
                  height: 680,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        colors.accent.withValues(
                          alpha: Theme.of(context).brightness == Brightness.dark
                              ? 0.08
                              : 0.05,
                        ),
                        colors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: l.dp(40),
                  vertical: l.dp(32),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: l.dp(36)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                BrandDots(size: l.dp(10), gap: l.dp(7)),
                                SizedBox(width: l.dp(14)),
                                Text(
                                  'CarDash',
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: l.sp(28),
                                    fontWeight: FontWeight.w700,
                                    fontVariations: const [
                                      FontVariation('wght', 700),
                                    ],
                                    letterSpacing: l.sp(-0.4),
                                    color: colors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                time,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: l.sp(146),
                                  fontWeight: FontWeight.w800,
                                  fontVariations: const [
                                    FontVariation('wght', 800),
                                  ],
                                  height: 0.84,
                                  letterSpacing: l.sp(-6.2),
                                  color: colors.ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: l.dp(14)),
                            Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(30),
                                fontWeight: FontWeight.w600,
                                fontVariations: const [
                                  FontVariation('wght', 600),
                                ],
                                color: colors.inkMuted,
                              ),
                            ),
                            if (temperatureText != null) ...[
                              SizedBox(height: l.dp(12)),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: l.dp(15),
                                  vertical: l.dp(6),
                                ),
                                decoration: colors.flatSurface(
                                  radius: 999,
                                  borderWidth: l.dp(1.0),
                                  stroke: colors.borderStrong,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(
                                      'assets/icons/thermometer.svg',
                                      size: l.dp(22),
                                      color: colors.accent,
                                    ),

                                    SizedBox(width: l.dp(8)),
                                    Text(
                                      temperatureText,
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: l.sp(24),
                                        fontWeight: FontWeight.w700,
                                        fontVariations: const [
                                          FontVariation('wght', 700),
                                        ],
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
                            const Spacer(),
                            Text(
                              'PIN is requested once on cold start.',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(18),
                                fontWeight: FontWeight.w500,
                                fontVariations: const [
                                  FontVariation('wght', 500),
                                ],
                                color: colors.inkDim,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: l.dp(520),
                      child: CockpitPanel(
                        radius: 24,
                        padding: EdgeInsets.symmetric(
                          horizontal: l.dp(26),
                          vertical: l.dp(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Enter PIN',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: l.sp(30),
                                      fontWeight: FontWeight.w700,
                                      fontVariations: const [
                                        FontVariation('wght', 700),
                                      ],
                                      letterSpacing: l.sp(-0.5),
                                      color: colors.ink,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: l.dp(44),
                                  height: l.dp(44),
                                  decoration: BoxDecoration(
                                    color: colors.accentSoft,
                                    borderRadius: BorderRadius.circular(
                                      l.dp(12),
                                    ),
                                    border: Border.all(
                                      color: colors.accent.withValues(
                                        alpha: 0.2,
                                      ),
                                      width: l.dp(1.25),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: AppIcon(
                                    'assets/icons/lock.svg',
                                    size: l.dp(23),
                                    color: colors.accent,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: l.dp(18)),
                            Center(
                              child: AnimatedBuilder(
                                animation: _shake,
                                builder: (context, child) {
                                  final progress = _shake.value;
                                  final offset =
                                      math.sin(progress * math.pi * 6) *
                                      l.dp(9) *
                                      (1 - progress);
                                  return Transform.translate(
                                    offset: Offset(offset, 0),
                                    child: child,
                                  );
                                },
                                child: PinDots(
                                  length: 4,
                                  filled: _pin.length,
                                  error: error != null,
                                ),
                              ),
                            ),
                            SizedBox(height: l.dp(8)),
                            SizedBox(
                              height: l.dp(26),
                              child: Center(
                                child: _busy
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: l.dp(17),
                                            height: l.dp(17),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: colors.accent,
                                            ),
                                          ),
                                          SizedBox(width: l.dp(8)),
                                          Text(
                                            'Checking…',
                                            style: TextStyle(
                                              fontFamily: 'Manrope',
                                              fontSize: l.sp(17),
                                              fontWeight: FontWeight.w500,
                                              fontVariations: const [
                                                FontVariation('wght', 500),
                                              ],
                                              color: colors.inkMuted,
                                            ),
                                          ),
                                        ],
                                      )
                                    : error != null
                                    ? Text(
                                        error,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Manrope',
                                          fontSize: l.sp(17),
                                          fontWeight: FontWeight.w600,
                                          fontVariations: const [
                                            FontVariation('wght', 600),
                                          ],
                                          color: colors.danger,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                            SizedBox(height: l.dp(6)),
                            Expanded(
                              child: PinKeypad(
                                enabled: !_busy && !lock.isCoolingDown,
                                onDigit: _onDigit,
                                onBackspace: _onBackspace,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double? _tryTemperature(BuildContext context) {
    try {
      final telemetry = context.watch<TelemetrySettingsController>();
      if (!telemetry.temperatureEnabled) return null;
      final obd = context.watch<ObdController>();
      final weather = context.watch<WeatherController>();
      if (telemetry.temperatureUseObd && obd.ambientCelsius != null) {
        return obd.ambientCelsius;
      }
      if (weather.hasTemperature) return weather.temperatureCelsius;
    } catch (_) {
      return null;
    }
    return null;
  }
}
