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
  bool _videoReady = false;
  bool _finishedTriggered = false;

  @override
  void initState() {
    super.initState();
    _initSplashMedia();
  }

  Future<void> _initSplashMedia() async {
    // Safety fallback in case video fails or takes too long on low-end devices
    _safetyTimer = Timer(const Duration(seconds: 7), _finishSplash);

    try {
      final controller = VideoPlayerController.asset(
        'assets/video/splash_mobile.mp4',
      );
      _videoCtrl = controller;

      // Prepare both video and mp3 audio before starting so they play in parallel
      final player = AudioPlayer();
      _bootPlayer = player;
      await Future.wait([
        controller.initialize(),
        player.setReleaseMode(ReleaseMode.release).catchError((_) {}),
        player.setSource(AssetSource('audio/login.mp3')).catchError((_) {}),
      ]);

      if (!mounted) return;

      await controller.setVolume(0.0);
      controller.addListener(_onVideoTick);

      // Start video and mp3 audio together in parallel
      await Future.wait([
        controller.play(),
        player.resume().catchError((_) {}),
      ]);

      player.onPlayerComplete.listen((_) {
        player.dispose();
        if (_bootPlayer == player) _bootPlayer = null;
      });

      if (mounted) {
        setState(() => _videoReady = true);
      }
    } catch (_) {
      // Fallback for headless tests or platforms without video codec support
      _safetyTimer?.cancel();
      _safetyTimer = Timer(const Duration(milliseconds: 500), _finishSplash);
    }
  }

  void _onVideoTick() {
    final ctrl = _videoCtrl;
    if (ctrl == null || !ctrl.value.isInitialized) return;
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
    final hasVideo = _videoReady && ctrl != null && ctrl.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: hasVideo
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: ctrl.value.size.width,
                  height: ctrl.value.size.height,
                  child: VideoPlayer(ctrl),
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
