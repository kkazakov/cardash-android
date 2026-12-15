import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/subpage_shell.dart';
import '../../data/models/app_entry.dart';
import '../../data/models/slot_type.dart';
import '../home/launcher_controller.dart';

/// Searchable App Deck: 3×4 large horizontal cards with On Home pills.
class AllAppsScreen extends StatefulWidget {
  const AllAppsScreen({super.key});

  @override
  State<AllAppsScreen> createState() => _AllAppsScreenState();
}

class _AllAppsScreenState extends State<AllAppsScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LauncherController>().loadApps(force: true);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final launcher = context.watch<LauncherController>();
    final query = _query.trim().toLowerCase();
    final apps = launcher.apps
        .where(
          (app) => query.isEmpty || app.label.toLowerCase().contains(query),
        )
        .toList(growable: false);

    return SubpageShell(
      title: 'Apps',
      subtitle: '${launcher.apps.length} installed',
      center: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: l.dp(340)),
        child: SizedBox(
          height: l.dp(58),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(21),
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
              color: colors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'Search apps…',
              hintStyle: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(21),
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                color: colors.inkDim,
              ),
              filled: true,
              fillColor: colors.surface,
              isDense: true,
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: l.dp(13)),
                child: AppIcon(
                  'assets/icons/search.svg',
                  size: l.dp(23),
                  color: colors.inkMuted,
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                minWidth: l.dp(46),
                minHeight: l.dp(23),
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: l.dp(22),
                        color: colors.inkMuted,
                      ),
                    ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: l.dp(16),
                vertical: l.dp(13),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(l.dp(14)),
                borderSide: BorderSide(
                  color: colors.borderStrong,
                  width: l.dp(1.25),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(l.dp(14)),
                borderSide: BorderSide(color: colors.accent, width: l.dp(1.5)),
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(context, launcher, apps),
    );
  }

  Widget _buildBody(
    BuildContext context,
    LauncherController launcher,
    List<AppEntry> apps,
  ) {
    final colors = context.colors;
    final l = context.layout;

    if (apps.isEmpty && launcher.isLoadingApps) {
      return Center(
        child: SizedBox(
          width: l.dp(32),
          height: l.dp(32),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: colors.accent,
          ),
        ),
      );
    }

    if (apps.isEmpty && launcher.appsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not read installed apps.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(24),
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
                color: colors.ink,
              ),
            ),
            SizedBox(height: l.dp(14)),
            CockpitButton(
              label: 'Try again',
              height: l.dp(60),
              fontSize: l.sp(21),
              onTap: () => launcher.loadApps(force: true),
            ),
          ],
        ),
      );
    }

    if (apps.isEmpty) {
      return Center(
        child: Text(
          'No apps match “${_query.trim()}”.',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: l.sp(22),
            fontWeight: FontWeight.w500,
            fontVariations: const [FontVariation('wght', 500)],
            color: colors.inkMuted,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 3;
        final gap = l.gap;
        final extent = (constraints.maxHeight - gap * 3) / 4;
        return GridView.builder(
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: extent > l.dp(136) ? extent : l.dp(136),
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
          ),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            final app = apps[index];
            return _AppDeckCard(
              app: app,
              onHome: _onHome(launcher, app),
              onTap: () => _launch(app),
              onLongPress: () => _addToHome(app),
            );
          },
        );
      },
    );
  }

  bool _onHome(LauncherController launcher, AppEntry app) {
    final assignment = app.toAssignment();
    if (launcher.isPinned(assignment)) return true;
    for (final slot in SlotType.values) {
      if (launcher.isSlotEnabled(slot) &&
          launcher.assignmentFor(slot) == assignment) {
        return true;
      }
    }
    return false;
  }

  Future<void> _addToHome(AppEntry app) async {
    final launcher = context.read<LauncherController>();
    final error = await launcher.addPinnedApp(app);
    if (!mounted) return;
    final message = error ?? '${app.label} added to Home';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _launch(AppEntry app) async {
    final launcher = context.read<LauncherController>();
    final error = await launcher.launchAppEntry(app);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _AppDeckCard extends StatelessWidget {
  const _AppDeckCard({
    required this.app,
    required this.onHome,
    required this.onTap,
    required this.onLongPress,
  });

  final AppEntry app;
  final bool onHome;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return CockpitPanel(
      raised: true,
      radius: 16,
      padding: EdgeInsets.symmetric(horizontal: l.dp(16), vertical: l.dp(10)),
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: '${app.label}. Tap to open. Long press to add to Home.',
      child: Row(
        children: [
          AppChip(size: l.dp(64), iconBytes: app.icon, seed: app.packageName),
          SizedBox(width: l.dp(14)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(24),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.12,
                    letterSpacing: l.sp(-0.3),
                    color: colors.ink,
                  ),
                ),
                if (onHome) ...[
                  SizedBox(height: l.dp(5)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: l.dp(9),
                      vertical: l.dp(2),
                    ),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(8)),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.25),
                        width: l.dp(1),
                      ),
                    ),
                    child: Text(
                      'On Home',
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(15),
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        height: 1.1,
                        color: colors.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
