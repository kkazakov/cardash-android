import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/data/models/media_playback.dart';
import 'package:cardash_launcher/data/models/system_status.dart';
import 'package:cardash_launcher/features/home/widgets/media_deck.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = true,
}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      home: Scaffold(
        body: Center(child: SizedBox(width: 500, height: 376, child: child)),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows separate title and artist', (tester) async {
    await _pump(
      tester,
      MediaDeck(
        volume: const VolumeInfo(index: 8, max: 15),
        onSetVolume: _ignoreVolume,
        onToggleMute: _ignore,
        isMusicPlaying: true,
        onPlayPause: _ignore,
        media: const MediaPlayback(
          hasAccess: true,
          hasSession: true,
          playing: true,
          title: 'Night Drive',
          artist: 'The Dashboard',
          durationMs: 240000,
          positionMs: 60000,
        ),
      ),
      dark: false,
    );

    expect(find.text('Night Drive'), findsWidgets);
    expect(find.text('The Dashboard'), findsWidgets);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('Nothing playing'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Nothing playing without a session', (tester) async {
    await _pump(
      tester,
      MediaDeck(
        volume: const VolumeInfo(index: 8, max: 15),
        onSetVolume: _ignoreVolume,
        onToggleMute: _ignore,
        isMusicPlaying: false,
        onPlayPause: _ignore,
        media: const MediaPlayback(),
      ),
    );
    expect(find.text('Nothing playing'), findsWidgets);
    expect(find.text('Open Music to start'), findsOneWidget);
  });

  testWidgets('fixed car volume disables the fader and explains why', (
    tester,
  ) async {
    await _pump(
      tester,
      MediaDeck(
        volume: const VolumeInfo(index: 100, max: 100, fixed: true),
        onSetVolume: _ignoreVolume,
        onToggleMute: _ignore,
        isMusicPlaying: false,
        onPlayPause: _ignore,
        media: const MediaPlayback(),
      ),
    );
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Volume is controlled by the car'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Mute'), findsNothing);
  });

  testWidgets('an unconfirmed level is marked with a question mark', (
    tester,
  ) async {
    await _pump(
      tester,
      MediaDeck(
        volume: const VolumeInfo(index: 5, max: 15),
        onSetVolume: _ignoreVolume,
        onToggleMute: _ignore,
        isMusicPlaying: false,
        onPlayPause: _ignore,
        media: const MediaPlayback(),
        unconfirmed: true,
      ),
    );
    expect(find.text('33%?'), findsOneWidget);
  });

  testWidgets('play/pause toggles and previous/next send media keys', (
    tester,
  ) async {
    var playing = false;
    var taps = 0;
    var previous = 0;
    var next = 0;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          return MediaDeck(
            volume: const VolumeInfo(index: 8, max: 15),
            onSetVolume: (_) {},
            onToggleMute: () {},
            isMusicPlaying: playing,
            media: const MediaPlayback(),
            onPlayPause: () {
              taps++;
              setState(() => playing = !playing);
            },
            onPrevious: () => previous++,
            onNext: () => next++,
          );
        },
      ),
    );

    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    expect(taps, 1);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Previous track'));
    await tester.tap(find.bySemanticsLabel('Next track'));
    expect(previous, 1);
    expect(next, 1);
  });

  testWidgets('step buttons, mute and volume diagnostics work', (tester) async {
    final volumes = <int>[];
    var mutes = 0;
    var diagnostics = 0;
    await _pump(
      tester,
      MediaDeck(
        volume: const VolumeInfo(index: 8, max: 15),
        onSetVolume: volumes.add,
        onToggleMute: () => mutes++,
        isMusicPlaying: false,
        onPlayPause: _ignore,
        media: const MediaPlayback(),
        onToggleDiagnostics: () => diagnostics++,
        diagnostics: 'raw 8/15',
      ),
    );
    expect(find.text('raw 8/15'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Volume down'));
    await tester.tap(find.bySemanticsLabel('Volume up'));
    expect(volumes, [7, 9]);
    await tester.tap(find.bySemanticsLabel('Mute'));
    expect(mutes, 1);
    await tester.longPress(find.text('Volume'));
    expect(diagnostics, 1);
  });
}

void _ignore() {}
void _ignoreVolume(int _) {}
