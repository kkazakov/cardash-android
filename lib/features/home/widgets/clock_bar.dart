import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/app_icon.dart';

/// Hero clock with date and the optional temperature tag.
class ClockBar extends StatefulWidget {
  const ClockBar({
    super.key,
    this.temperatureText,
    this.temperatureSemanticLabel,
    this.temperatureAlert = false,
  });

  final String? temperatureText;
  final String? temperatureSemanticLabel;
  final bool temperatureAlert;

  @override
  State<ClockBar> createState() => _ClockBarState();
}

class _ClockBarState extends State<ClockBar> {
  late DateTime _now = DateTime.now();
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
    final colors = context.colors;
    final l = context.layout;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(_now);
    final date = DateFormat('EEEE, d MMM', locale).format(_now);
    final alert = widget.temperatureAlert;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          time,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: l.sp(84),
            fontWeight: FontWeight.w800,
            fontVariations: const [FontVariation('wght', 800)],
            height: 0.86,
            letterSpacing: l.sp(-3.6),
            color: colors.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(width: l.dp(20)),
        Container(
          width: l.dp(1.5),
          height: l.dp(46),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.borderStrong.withValues(alpha: 0),
                colors.borderStrong,
                colors.borderStrong.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        SizedBox(width: l.dp(18)),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              date,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(22),
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
                height: 1.1,
                letterSpacing: l.sp(-0.2),
                color: colors.inkMuted,
              ),
            ),
            if (widget.temperatureText != null) ...[
              SizedBox(height: l.dp(7)),
              Semantics(
                label:
                    widget.temperatureSemanticLabel ?? widget.temperatureText,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: l.dp(13),
                    vertical: l.dp(4),
                  ),
                  decoration: BoxDecoration(
                    color: alert ? colors.dangerSoft : colors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: alert ? colors.danger : colors.borderStrong,
                      width: l.dp(1.0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        'assets/icons/thermometer.svg',
                        size: l.dp(17),
                        color: alert ? colors.danger : colors.accent,
                      ),
                      SizedBox(width: l.dp(6)),
                      Text(
                        widget.temperatureText!,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(19),
                          fontWeight: FontWeight.w700,
                          fontVariations: const [FontVariation('wght', 700)],
                          height: 1.05,
                          color: alert ? colors.danger : colors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
