import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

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

      await controller.setVolume(0.0);
      controller.addListener(_onVideoTick);

      // Start video and audio in parallel without blocking each other
      unawaited(_playBootAudio());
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

    return Scaffold(
      backgroundColor: const Color(0xFF0B2419),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Seamless branded backdrop while first video frame decodes (prevents black screen)
          Image.asset(
            'assets/images/splash_screen.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0A2117), Color(0xFF143D2B)],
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
