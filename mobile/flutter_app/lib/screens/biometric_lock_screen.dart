import 'dart:async';
import 'package:flutter/material.dart';
import '../services/biometric_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

/// Prompts fingerprint / face / device screen lock after OTP login on subsequent opens.
class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  static const _lime = Color(0xFFA6F060);
  static const _gold = Color(0xFFE0B45A);

  bool _checking = false;
  String? _statusError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_attemptUnlock());
    });
  }

  Future<void> _attemptUnlock() async {
    if (_checking || !mounted) return;
    setState(() {
      _checking = true;
      _statusError = null;
    });

    final state = AppStateScope.of(context);
    final canAuth = await BiometricService.canAuthenticate();
    if (!mounted) return;

    if (!canAuth) {
      // Device has no biometric/screen lock configured; allow session to resume.
      await state.unlockSession();
      return;
    }

    final ok = await BiometricService.authenticate(
      title: state.t('Unlock KSR Coconuts', 'KSR కోకోనట్స్ అన్‌లాక్ చేయండి'),
      subtitle: state.t(
        'Use fingerprint or screen lock to access your account',
        'మీ ఖాతాను తెరవడానికి ఫింగర్‌ప్రింట్ లేదా స్క్రీన్ లాక్ ఉపయోగించండి',
      ),
    );
    if (!mounted) return;

    if (ok) {
      unawaited(SoundService.success());
      await state.unlockSession();
    } else {
      unawaited(SoundService.error());
      setState(() {
        _checking = false;
        _statusError = state.t(
          'Authentication cancelled or failed. Try again or verify with SIM OTP.',
          'ధృవీకరణ రద్దు చేయబడింది లేదా విఫలమైంది. మళ్లీ ప్రయత్నించండి లేదా SIM OTP ఉపయోగించండి.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF062712),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/farm_orchard.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.30, 0.65, 1.0],
                  colors: [
                    const Color(0xFF062812).withValues(alpha: 0.42),
                    const Color(0xFF072E14).withValues(alpha: 0.88),
                    const Color(0xFF062711).withValues(alpha: 0.95),
                    const Color(0xFF041A0B).withValues(alpha: 0.98),
                  ],
                ),
              ),
            ),
          ),
          Particles(
            type: ParticleType.leaves,
            count: 10,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top Brand Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: _gold.withValues(alpha: 0.35),
                                    blurRadius: 14,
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
                            const SizedBox(width: 10),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'KSR',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                  ),
                                ),
                                Text(
                                  'COCONUTS™',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'FRESH FARM COCONUTS',
                          style: TextStyle(
                            color: Color(0xFFD5F5D8),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Coconut Buddy Mascot
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _lime.withValues(alpha: 0.38),
                                blurRadius: 22,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/coconut_buddy.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.eco_rounded, color: _lime, size: 54),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Glowing Emerald Biometric Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF104E24), Color(0xFF0A3718), Color(0xFF062510)],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: _lime.withValues(alpha: 0.65),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _lime.withValues(alpha: 0.16),
                                blurRadius: 22,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              KsrScanningRing(
                                size: 66,
                                scanning: _checking || _statusError == null,
                                child: const Icon(Icons.fingerprint_rounded, color: _lime, size: 34),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                state.customerName.isNotEmpty
                                    ? '${state.t('Welcome back', 'తిరిగి స్వాగతం')}, ${state.customerName} 👋'
                                    : state.t('Session Locked', 'సెషన్ లాక్ చేయబడింది'),
                                textAlign: TextAlign.center,
                                style: tt.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                state.t(
                                  'Verify with your fingerprint or phone screen lock to continue.',
                                  'కొనసాగడానికి మీ ఫింగర్‌ప్రింట్ లేదా ఫోన్ స్క్రీన్ లాక్‌తో ధృవీకరించండి.',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                              if (_statusError != null) ...[
                                const SizedBox(height: 12),
                                KsrShakeOnError(
                                  errorKey: _statusError,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4A251D).withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFFF8A80).withValues(alpha: 0.65),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.warning_rounded, color: Color(0xFFFF6E6E), size: 22),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            _statusError!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              PressScale(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: _checking
                                        ? null
                                        : () {
                                            SoundService.tap();
                                            _attemptUnlock();
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFD9F99D), _lime, Color(0xFF84CC16)],
                                        ),
                                        borderRadius: BorderRadius.circular(999),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _lime.withValues(alpha: 0.35),
                                            blurRadius: 14,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          if (_checking)
                                            const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Color(0xFF082E15),
                                              ),
                                            )
                                          else
                                            const Icon(Icons.lock_open_rounded,
                                                color: Color(0xFF082E15), size: 19),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _checking
                                                  ? state.t('Verifying...', 'ధృవీకరిస్తోంది...')
                                                  : state.t(
                                                      'Unlock with Fingerprint / Lock',
                                                      'ఫింగర్‌ప్రింట్ / లాక్‌తో అన్‌లాక్ చేయండి',
                                                    ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Color(0xFF082E15),
                                                fontWeight: FontWeight.w900,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.arrow_forward_rounded,
                                              color: Color(0xFF082E15), size: 17),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.2))),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      state.t('OR', 'లేదా'),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.2))),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    SoundService.tap();
                                    state.logout();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(color: _lime.withValues(alpha: 0.45)),
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: const Icon(Icons.sms_outlined, color: _lime, size: 18),
                                  label: Text(
                                    state.t(
                                      'Verify with SIM OTP Instead',
                                      'బదులుగా SIM OTP తో ధృవీకరించండి',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Bottom Coconut Buddy + KSR AI Buddy Pill
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipOval(
                              child: Image.asset(
                                'assets/images/coconut_buddy.png',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B3A19).withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _lime.withValues(alpha: 0.45)),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome_rounded, color: Color(0xFFFDE047), size: 13),
                                      SizedBox(width: 4),
                                      Text(
                                        'KSR AI Buddy',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Your smart coconut assistant',
                                    style: TextStyle(color: Color(0xFFD5F5D8), fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
