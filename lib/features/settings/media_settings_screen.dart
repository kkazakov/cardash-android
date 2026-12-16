import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/subpage_shell.dart';
import '../home/system_controller.dart';
import 'settings_widgets.dart';

class MediaSettingsScreen extends StatelessWidget {
  const MediaSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final system = context.watch<SystemController>();
    final granted = system.hasMediaAccess;
    final media = system.media;
    final session = media.hasAccess && media.hasSession
        ? [
            if (media.title != null && media.title!.trim().isNotEmpty)
              media.title!.trim(),
            if (media.artist != null && media.artist!.trim().isNotEmpty)
              media.artist!.trim(),
            if (media.packageName != null && media.packageName!.isNotEmpty)
              media.packageName!,
          ].join(' · ')
        : (granted ? 'No active media session' : 'Access not granted');

    return SubpageShell(
      title: 'Media',
      subtitle: 'Now playing access',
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
                      'assets/icons/music.svg',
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
                          'Now playing access',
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
                          'Title and progress only; never notification content.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(18),
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation('wght', 500)],
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: l.dp(12)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: l.dp(15),
                      vertical: l.dp(7),
                    ),
                    decoration: BoxDecoration(
                      color: granted ? colors.accentSoft : colors.surfaceLayer,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: granted
                            ? colors.accent.withValues(alpha: 0.30)
                            : colors.borderStrong,
                        width: l.dp(1.0),
                      ),
                    ),

                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          granted
                              ? 'assets/icons/check.svg'
                              : 'assets/icons/info.svg',
                          size: l.dp(19),
                          color: granted ? colors.accent : colors.inkMuted,
                        ),
                        SizedBox(width: l.dp(7)),
                        Text(
                          granted ? 'Allowed' : 'Not granted',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(17),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            color: granted ? colors.accent : colors.inkMuted,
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
                'Active session',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(17),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(height: l.dp(4)),
              Text(
                session,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(24),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  letterSpacing: l.sp(-0.3),
                  color: colors.ink,
                ),
              ),
              SizedBox(height: l.dp(18)),
              Row(
                children: [
                  CockpitButton(
                    label: granted ? 'Open access settings' : 'Grant access',
                    iconAsset: 'assets/icons/music.svg',
                    height: l.dp(60),
                    fontSize: l.sp(21),
                    onTap: () async {
                      final opened = await system.openMediaAccessSettings();
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not open notification access settings.',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
