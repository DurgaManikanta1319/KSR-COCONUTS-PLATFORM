import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final Animation<double> _bgScale;
  late final Animation<double> _fade;
  late final Animation<double> _progress;
  AudioPlayer? _bootPlayer;

  Future<void> _playBootSound() async {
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

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    _bgScale = Tween<double>(begin: 1.06, end: 1.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _progress = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.15, 1.0, curve: Curves.easeInOutCubic),
    );

    _introCtrl.forward();
    _playBootSound();
    Future.delayed(const Duration(milliseconds: 1850), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _introCtrl,
            builder: (context, child) {
              return Opacity(
                opacity: _fade.value,
                child: Transform.scale(
                  scale: _bgScale.value,
                  child: child,
                ),
              );
            },
            child: Image.asset(
              'assets/images/splash_screen.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            left: 56,
            right: 56,
            bottom: 42,
            child: SafeArea(
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progress.value,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFA7F45D),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Harvesting fresh farm catalog...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
