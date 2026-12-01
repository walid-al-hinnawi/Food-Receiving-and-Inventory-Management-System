import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/widgets/brand_lockup.dart';
import '../../../l10n/app_localizations_context.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 600;

          return Stack(
            fit: StackFit.expand,
            children: [
              const _GrillVideo(),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x52000000),
                      Color(0x10000000),
                      Color(0xC9000000),
                    ],
                    stops: [0, 0.38, 1],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [Color(0x70000000), Colors.transparent],
                    stops: [0, 0.85],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 24 : 64,
                    vertical: isCompact ? 20 : 32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BrandLockup(logoHeight: 48),
                      const Spacer(),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.welcomeEyebrow,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: const Color(0xFFFFC46B),
                                letterSpacing: 2.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              context.l10n.welcomeHeadline,
                              style:
                                  (isCompact
                                          ? theme.textTheme.headlineLarge
                                          : theme.textTheme.displayMedium)
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        height: 1.02,
                                        letterSpacing: -1.5,
                                      ),
                            ),
                            const SizedBox(height: 18),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: Text(
                                context.l10n.welcomeDescription,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            FilledButton.icon(
                              onPressed: () => context.go('/login?welcome=1'),
                              icon: Icon(
                                Directionality.of(context) == TextDirection.rtl
                                    ? Icons.arrow_back_rounded
                                    : Icons.arrow_forward_rounded,
                              ),
                              label: Text(context.l10n.enterWorkspace),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFC76830),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 18,
                                ),
                                textStyle: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isCompact ? 24 : 32),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.welcomeCapabilities,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.72),
                                letterSpacing: 1.3,
                              ),
                            ),
                          ),
                          if (!isCompact)
                            Text(
                              context.l10n.videoCredit,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GrillVideo extends StatefulWidget {
  const _GrillVideo();

  @override
  State<_GrillVideo> createState() => _GrillVideoState();
}

class _GrillVideoState extends State<_GrillVideo> {
  static const _videoUrl =
      'https://videos.pexels.com/video-files/33461237/'
      '14237071_1920_1080_25fps.mp4';

  Player? _player;
  VideoController? _controller;
  bool _videoReady = false;
  bool _videoFailed = false;

  @override
  void initState() {
    super.initState();
    _startVideo();
  }

  Future<void> _startVideo() async {
    try {
      MediaKit.ensureInitialized();
      final player = Player(
        configuration: const PlayerConfiguration(muted: true),
      );
      _player = player;
      _controller = VideoController(player);
      await player.setPlaylistMode(PlaylistMode.single);
      await player.open(Media(_videoUrl));
      if (mounted) setState(() => _videoReady = true);
    } catch (error) {
      debugPrint('Welcome video could not be played: $error');
      if (mounted) setState(() => _videoFailed = true);
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/branding/welcome_grill_poster.jpg',
          fit: BoxFit.cover,
        ),
        if (_videoReady && _controller != null)
          Video(
            controller: _controller!,
            fit: BoxFit.cover,
            controls: NoVideoControls,
            wakelock: false,
          ),
        if (_videoFailed)
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: 12,
            child: Text(
              context.l10n.videoPreviewUnavailable,
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
