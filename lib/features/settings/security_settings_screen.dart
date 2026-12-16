import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/subpage_shell.dart';
import '../lock/lock_controller.dart';
import '../lock/pin_setup_screen.dart';
import 'settings_widgets.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final lock = context.watch<LockController>();
    final pinSet = lock.pinSet;

    return SubpageShell(
      title: 'Security',
      subtitle: 'Cold-start PIN',
      body: Align(
        alignment: Alignment.topCenter,
        child: CockpitPanel(
          padding: EdgeInsets.all(l.dp(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: l.dp(64),
                    height: l.dp(64),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.alphaBlend(
                            colors.accent.withValues(
                              alpha: colors.isDark ? 0.22 : 0.14,
                            ),
                            colors.accentSoft,
                          ),
                          colors.accentSoft,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(l.dp(18)),
                      border: Border.all(
                        color: colors.accent.withValues(
                          alpha: colors.isDark ? 0.30 : 0.22,
                        ),
                        width: l.dp(1.0),
                      ),
                    ),

                    alignment: Alignment.center,
                    child: AppIcon(
                      'assets/icons/lock.svg',
                      size: l.dp(34),
                      color: colors.accent,
                    ),
                  ),
                  SizedBox(width: l.dp(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PIN protection',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(28),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            letterSpacing: l.sp(-0.4),
                            color: colors.ink,
                          ),
                        ),
                        SizedBox(height: l.dp(3)),
                        Text(
                          pinSet ? 'On' : 'Off',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(19),
                            fontWeight: FontWeight.w600,
                            fontVariations: const [FontVariation('wght', 600)],
                            color: pinSet ? colors.accent : colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: l.dp(18)),
              const SettingsDivider(),
              SizedBox(height: l.dp(16)),
              Text(
                'The PIN is requested only when CarDash starts. '
                'It does not lock again when switching apps or turning the screen off.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(18),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  height: 1.4,
                  color: colors.inkMuted,
                ),
              ),
              if (lock.errorMessage != null) ...[
                SizedBox(height: l.dp(12)),
                Text(
                  lock.errorMessage!,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(17),
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    color: colors.danger,
                  ),
                ),
              ],
              SizedBox(height: l.dp(20)),
              Row(
                children: [
                  if (!pinSet)
                    CockpitButton(
                      label: 'Set PIN',
                      iconAsset: 'assets/icons/lock.svg',
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      onTap: () => _openPinSetup(context, PinSetupMode.set),
                    )
                  else ...[
                    CockpitButton(
                      label: 'Change PIN',
                      iconAsset: 'assets/icons/lock.svg',
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      onTap: () => _openPinSetup(context, PinSetupMode.change),
                    ),
                    SizedBox(width: l.dp(12)),
                    CockpitButton(
                      label: 'Remove PIN',
                      iconAsset: 'assets/icons/delete.svg',
                      variant: CockpitButtonVariant.danger,
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      onTap: () => _openPinSetup(context, PinSetupMode.remove),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPinSetup(BuildContext context, PinSetupMode mode) async {
    final result = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => PinSetupScreen(mode: mode)));
    if (result != true || !context.mounted) return;
    final message = switch (mode) {
      PinSetupMode.set =>
        'PIN set. It will be requested the next time CarDash starts.',
      PinSetupMode.change => 'PIN changed.',
      PinSetupMode.remove => 'PIN removed.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
