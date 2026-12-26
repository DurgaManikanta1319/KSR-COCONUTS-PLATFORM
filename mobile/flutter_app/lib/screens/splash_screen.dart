import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _videoCtrl;
  AudioPlayer? _bootPlayer;
  Timer? _safetyTimer;
  bool _videoFrameReady = false;
  bool _finishedTriggered = false;

  @override
  void initState() {
    super.initState();
    _initSplashMedia();
  }

  Future<void> _playBootAudio() async {
    try {
      final player = AudioPlayer();
      _bootPlayer = player;
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource('audio/login.mp3'));
      player.onPlayerComplete.listen((_) {
        player.dispose();
        if (_bootPlayer == player) _bootPlayer = null;
      });
    } catch (_) {
      // Ignore audio errors on unsupported platforms or tests
    }
  }

  Future<void> _initSplashMedia() async {
    // Hard safety timeout so the user is never stuck on splash
    _safetyTimer = Timer(const Duration(seconds: 7), _finishSplash);

    try {
      final controller = VideoPlayerController.asset(
        'assets/video/splash_mobile.mp4',
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _videoCtrl = controller;

      // Never wait indefinitely if a device codec stalls during init
      await controller.initialize().timeout(const Duration(milliseconds: 2800));
      if (!mounted) return;

      if (controller.value.hasError ||
          controller.value.size.width <= 0 ||
          controller.value.size.height <= 0) {
        _finishSplash();
        return;
      }

      await controller.setVolume(1.0);
      controller.addListener(_onVideoTick);

      // Play the splash video with its own audio track
      await controller.play();

      if (mounted && controller.value.isPlaying) {
        setState(() => _videoFrameReady = true);
      }
    } catch (_) {
      // Fallback if video codec fails, times out, or runs in headless tests
      _safetyTimer?.cancel();
      _safetyTimer = Timer(const Duration(milliseconds: 450), _finishSplash);
    }
  }

  void _onVideoTick() {
    final ctrl = _videoCtrl;
    if (ctrl == null || !mounted) return;

    if (ctrl.value.hasError) {
      _finishSplash();
      return;
    }

    if (!ctrl.value.isInitialized) return;

    // Reveal video only once valid dimensions & playback position exist
    if (!_videoFrameReady &&
        ctrl.value.size.width > 0 &&
        ctrl.value.size.height > 0 &&
        ctrl.value.position > Duration.zero) {
      setState(() => _videoFrameReady = true);
    }

    final dur = ctrl.value.duration;
    final pos = ctrl.value.position;
    if (dur > Duration.zero &&
        (ctrl.value.isCompleted ||
            pos >= dur - const Duration(milliseconds: 80))) {
      _finishSplash();
    }
  }

  void _finishSplash() {
    if (_finishedTriggered || !mounted) return;
    _finishedTriggered = true;
    _safetyTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();
    _videoCtrl?.removeListener(_onVideoTick);
    _videoCtrl?.dispose();
    _bootPlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _videoCtrl;
    final canRenderVideo = _videoFrameReady &&
        ctrl != null &&
        ctrl.value.isInitialized &&
        !ctrl.value.hasError &&
        ctrl.value.size.width > 0 &&
        ctrl.value.size.height > 0;

    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF05220F),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Clean deep-emerald radial & linear gradient (no busy photo clutter)
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF041A0B),
                    Color(0xFF0A3B1B),
                    Color(0xFF0E4D24),
                    Color(0xFF04180A),
                  ],
                ),
              ),
            ),
          ),
          // Soft emerald-gold center halo
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.14),
                    radius: 0.78,
                    colors: [
                      const Color(0xFFA3E635).withValues(alpha: 0.16),
                      const Color(0xFFFDE047).withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Floating leaves + golden particles
          const Particles(
            type: ParticleType.sparkles,
            count: 14,
            child: SizedBox.expand(),
          ),
          Particles(
            type: ParticleType.leaves,
            count: 10,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: reducedMotion ? 1.0 : 0.72, end: 1.0),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutBack,
                      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                      child: KsrShimmerSweep(
                        borderRadius: BorderRadius.circular(32),
                        duration: const Duration(milliseconds: 2000),
                        child: Container(
                          width: 136,
                          height: 136,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFA3E635).withValues(alpha: 0.45),
                                blurRadius: 30,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      duration: const Duration(milliseconds: 600),
                      child: const Text(
                        'KSR Coconuts™',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 340),
                      duration: const Duration(milliseconds: 520),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 68,
                            height: 1.4,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Color(0xFFA3E635)],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(Icons.eco_rounded, color: Color(0xFFA3E635), size: 18),
                          ),
                          Container(
                            width: 68,
                            height: 1.4,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFA3E635), Colors.transparent],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 440),
                      duration: const Duration(milliseconds: 520),
                      child: const Text(
                        'Fresh Farm Coconuts',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFE2F5E6),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const KsrBuddyAvatar(
                      role: KsrBuddyRole.ai,
                      mood: KsrBuddyMood.wink,
                      size: 56,
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(
                      width: 34,
                      height: 34,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA3E635)),
                        backgroundColor: Color(0x33FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Loading fresh coconuts...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Full-bleed video cross-fades in only after first frame is ready
          if (canRenderVideo)
            AnimatedOpacity(
              opacity: _videoFrameReady ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 180),
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: ctrl.value.size.width,
                    height: ctrl.value.size.height,
                    child: VideoPlayer(ctrl),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
