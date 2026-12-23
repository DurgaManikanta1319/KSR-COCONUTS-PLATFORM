import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const kLime = Color(0xFFA6F060), kDeep = Color(0xFF103524), kGold = Color(0xFFE0B45A);

/// Sounds: tap, send, digit, success, error, logout.
class Sfx {
  static final _players = <String, AudioPlayer>{};
  static Future<void> play(String name) async {
    try {
      final p = _players.putIfAbsent(name, AudioPlayer.new);
      await p.stop();
      await p.play(AssetSource('sfx/$name.wav'));
    } catch (_) {} // a sound must never block sign-in
  }
}

/// Live falling leaves. Wrap a screen: LeafBackground(child: ...)
class LeafBackground extends StatefulWidget {
  const LeafBackground({super.key, required this.child});
  final Widget child;
  @override
  State<LeafBackground> createState() => _LeafState();
}

class _LeafState extends State<LeafBackground> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Stack(children: [
        const Positioned.fill(child: ColoredBox(color: kDeep)),
        if (!MediaQuery.of(context).disableAnimations)
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Leaves(_c)))),
        widget.child,
      ]);
}

void _leaf(Canvas c, Offset at, double angle, double size, Color color) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(angle);
  c.drawPath(
      Path()
        ..moveTo(-size, 0)
        ..quadraticBezierTo(0, -size * .55, size, 0)
        ..quadraticBezierTo(0, size * .55, -size, 0),
      Paint()..color = color);
  c.restore();
}

class _Leaves extends CustomPainter {
  _Leaves(this.a) : super(repaint: a);
  final Animation<double> a;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Random(7);
    for (var i = 0; i < 18; i++) {
      final x = r.nextDouble() * s.width, start = r.nextDouble(), size = 8 + r.nextDouble() * 10;
      final y = ((start + a.value) % 1) * (s.height + 60) - 30;
      final sway = sin(a.value * 2 * pi * 2 + i);
      _leaf(canvas, Offset(x + sway * 24, y), sway + i, size, kLime.withOpacity(.22));
    }
  }
  @override
  bool shouldRepaint(_Leaves old) => false;
}

/// Four OTP boxes: pop on each digit, shake and buzz when wrong.
class OtpBoxes extends StatefulWidget {
  const OtpBoxes({super.key, required this.onVerify, required this.onSuccess});
  final Future<bool> Function(String code) onVerify;
  final VoidCallback onSuccess;
  @override
  State<OtpBoxes> createState() => _OtpState();
}

class _OtpState extends State<OtpBoxes> with SingleTickerProviderStateMixin {
  final _text = TextEditingController();
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  bool _busy = false, _ok = false, _bad = false;

  Future<void> _changed(String v) async {
    Sfx.play('digit');
    HapticFeedback.selectionClick();
    setState(() => _bad = false);
    if (v.length < 4 || _busy) return;
    setState(() => _busy = true);
    var ok = false;
    try { ok = await widget.onVerify(v); } catch (_) {}
    if (!mounted) return;
    setState(() { _ok = ok; _bad = !ok; _busy = false; });
    if (ok) {
      await showResult(context, title: 'Login successful', sound: 'success', icon: Icons.check_rounded);
      if (mounted) widget.onSuccess();
    } else {
      Sfx.play('error');
      HapticFeedback.heavyImpact();
      await _shake.forward(from: 0);
      if (mounted) _text.clear();
    }
  }

  @override
  void dispose() { _text.dispose(); _shake.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(
              offset: Offset(sin(_shake.value * pi * 6) * 12 * (1 - _shake.value), 0), child: child),
          child: Stack(children: [
            ValueListenableBuilder(
              valueListenable: _text,
              builder: (_, value, __) => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                for (var i = 0; i < 4; i++)
                  AnimatedScale(
                    scale: value.text.length == i ? 1.08 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200 + i * 90),
                      width: 56, height: 64, alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _ok ? kLime.withOpacity(.25) : Colors.black26,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(width: 1.5, color: _bad ? Colors.redAccent
                            : _ok || value.text.length >= i ? kLime : Colors.white24),
                      ),
                      child: Text(i < value.text.length ? value.text[i] : '',
                          style: const TextStyle(color: Colors.white, fontSize: 26)),
                    ),
                  ),
              ]),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: _text, autofocus: true, maxLength: 4, readOnly: _busy || _ok,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: _changed,
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(height: 3, child: _busy ? const LinearProgressIndicator(color: kLime) : null),
      ]);
}

/// Full-screen animated result: ring sweeps, icon bounces, leaves burst.
Future<void> showResult(BuildContext context,
    {required String title, required String sound, required IconData icon}) async {
  Sfx.play(sound);
  HapticFeedback.mediumImpact();
  final nav = Navigator.of(context, rootNavigator: true);
  final route = PageRouteBuilder<void>(
    opaque: false,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    pageBuilder: (_, __, ___) => PopScope(
      canPop: false,
      child: Material(
        color: kDeep.withOpacity(.96),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1300),
          builder: (_, t, __) => CustomPaint(
            painter: _Burst(t),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Transform.scale(
                    scale: Curves.elasticOut.transform(t),
                    child: Icon(icon, size: 72, color: kLime)),
                const SizedBox(height: 72),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ),
    ),
  );
  nav.push(route);
  await Future.delayed(const Duration(milliseconds: 1600));
  if (route.isActive) nav.removeRoute(route);
}

class _Burst extends CustomPainter {
  _Burst(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final mid = Offset(s.width / 2, s.height / 2 - 64);
    final e = Curves.easeOutCubic.transform(t);
    c.drawArc(Rect.fromCircle(center: mid, radius: 62), -pi / 2, 2 * pi * e, false,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = kLime);
    for (var i = 0; i < 16; i++) {
      final a = i * pi / 8;
      _leaf(c, mid + Offset(cos(a), sin(a)) * (70 + 120 * e), a + e * 3, 10,
          (i.isEven ? kLime : kGold).withOpacity(1 - t));
    }
  }
  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}

/// Animated "Logout?" dialog, then the signed-out animation.
Future<void> confirmLogout(BuildContext context, Future<void> Function() signOut) async {
  Sfx.play('tap');
  final yes = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cancel logout',
    transitionDuration: const Duration(milliseconds: 350),
    transitionBuilder: (_, a, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: a, child: child)),
    pageBuilder: (ctx, _, __) => AlertDialog(
      title: const Text('Logout?'),
      content: const Text('You will need to verify via SIM OTP on your next sign in.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
      ],
    ),
  );
  if (yes != true || !context.mounted) {
    Sfx.play('tap');
    return;
  }
  await showResult(context, title: 'Logged out', sound: 'logout', icon: Icons.logout_rounded);
  if (context.mounted) await signOut();
}
