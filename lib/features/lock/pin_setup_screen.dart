import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/brand_dots.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import 'lock_controller.dart';
import 'pin_pad.dart';

enum PinSetupMode { set, change, remove }

/// Set, change or remove the four-digit PIN on a standalone landscape route.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key, required this.mode});

  final PinSetupMode mode;

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  int _step = 0;
  String? _firstPin;
  String? _currentPin;
  bool _busy = false;
  String? _error;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  int get _stepCount {
    switch (widget.mode) {
      case PinSetupMode.set:
        return 2;
      case PinSetupMode.change:
        return 3;
      case PinSetupMode.remove:
        return 1;
    }
  }

  String get _title {
    switch (widget.mode) {
      case PinSetupMode.set:
        return _step == 0 ? 'Choose a PIN' : 'Confirm your PIN';
      case PinSetupMode.change:
        return switch (_step) {
          0 => 'Enter current PIN',
          1 => 'Choose a new PIN',
          _ => 'Confirm your new PIN',
        };
      case PinSetupMode.remove:
        return 'Enter current PIN';
    }
  }

  String get _description {
    switch (widget.mode) {
      case PinSetupMode.set:
        return _step == 0
            ? 'Four digits. You will be asked for this the next time CarDash starts.'
            : 'Enter the same four digits again.';
      case PinSetupMode.change:
        return switch (_step) {
          0 => 'Confirm your current PIN before choosing a new one.',
          1 => 'Four digits. The new PIN is used the next time CarDash starts.',
          _ => 'Enter the new four digits again.',
        };
      case PinSetupMode.remove:
        return 'Confirm your current PIN. PIN protection will be turned off.';
    }
  }

  void _onDigit(String digit) {
    if (_busy || _pin.length >= 4) return;
    final lock = context.read<LockController>();
    if (lock.isCoolingDown) return;
    setState(() {
      _error = null;
      _pin += digit;
    });
    if (_pin.length == 4) {
      setState(() => _busy = true);
      Future<void>.delayed(const Duration(milliseconds: 110), _advance);
    }
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _fail(String message) {
    setState(() {
      _pin = '';
      _busy = false;
      _error = message;
    });
    _shake.forward(from: 0);
  }

  Future<void> _advance() async {
    if (!mounted) return;
    final lock = context.read<LockController>();

    switch (widget.mode) {
      case PinSetupMode.set:
        if (_step == 0) {
          setState(() {
            _firstPin = _pin;
            _pin = '';
            _step = 1;
            _busy = false;
            _error = null;
          });
          return;
        }
        if (_pin != _firstPin) {
          _fail('PINs do not match.');
          return;
        }
        final error = await lock.setPin(_firstPin!);
        if (!mounted) return;
        if (error != null) {
          _fail(error);
          return;
        }
        Navigator.of(context).pop(true);

      case PinSetupMode.change:
        if (_step == 0) {
          final valid = await lock.verifyPin(_pin);
          if (!mounted) return;
          if (!valid) {
            _fail(lock.errorMessage ?? 'Current PIN is incorrect.');
            return;
          }
          setState(() {
            _currentPin = _pin;
            _pin = '';
            _step = 1;
            _busy = false;
            _error = null;
          });
          return;
        }
        if (_step == 1) {
          setState(() {
            _firstPin = _pin;
            _pin = '';
            _step = 2;
            _busy = false;
            _error = null;
          });
          return;
        }
        if (_pin != _firstPin) {
          _fail('PINs do not match.');
          return;
        }
        final error = await lock.changePin(
          currentPin: _currentPin!,
          newPin: _firstPin!,
        );
        if (!mounted) return;
        if (error != null) {
          _fail(error);
          return;
        }
        Navigator.of(context).pop(true);

      case PinSetupMode.remove:
        final error = await lock.removePin(_pin);
        if (!mounted) return;
        if (error != null) {
          _fail(error);
          return;
        }
        Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final lock = context.watch<LockController>();
    final error = lock.isCoolingDown
        ? 'Too many attempts. Try again in ${lock.cooldownSecondsRemaining}s.'
        : _error;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: homeBackground(colors, Theme.of(context).brightness),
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
                vertical: l.dp(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CockpitButton(
                        label: 'Back',
                        iconAsset: 'assets/icons/arrow-left.svg',
                        variant: CockpitButtonVariant.raised,
                        height: l.dp(56),
                        fontSize: l.sp(21),
                        radius: 999,
                        padding: EdgeInsets.symmetric(horizontal: l.dp(20)),
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      if (_stepCount > 1)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: l.dp(16),
                            vertical: l.dp(6),
                          ),
                          decoration: colors.flatSurface(
                            radius: 999,
                            borderWidth: l.dp(1.0),
                            stroke: colors.borderStrong,
                          ),

                          child: Text(
                            '${_step + 1} of $_stepCount',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(18),
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: l.dp(14)),
                  Expanded(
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
                                Text(
                                  _description,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: l.sp(28),
                                    fontWeight: FontWeight.w600,
                                    fontVariations: const [
                                      FontVariation('wght', 600),
                                    ],
                                    height: 1.3,
                                    letterSpacing: l.sp(-0.2),
                                    color: colors.ink,
                                  ),
                                ),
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
                                        _title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Manrope',
                                          fontSize: l.sp(30),
                                          fontWeight: FontWeight.w700,
                                          fontVariations: const [
                                            FontVariation('wght', 700),
                                          ],
                                          height: 1.05,
                                          letterSpacing: l.sp(-0.5),
                                          color: colors.ink,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: l.dp(10)),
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
                                                child:
                                                    CircularProgressIndicator(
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
