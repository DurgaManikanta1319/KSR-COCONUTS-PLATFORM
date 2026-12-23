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
      body: CyberLeafSparkleBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.78),
                          width: 1.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.34),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _lime.withValues(alpha: 0.42),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _lime.withValues(alpha: 0.14),
                              border: Border.all(
                                color: _lime.withValues(alpha: 0.65),
                                width: 1.4,
                              ),
                            ),
                            child: const Icon(
                              Icons.fingerprint_rounded,
                              color: _lime,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            state.customerName.isNotEmpty
                                ? '${state.t('Welcome back', 'తిరిగి స్వాగతం')}, ${state.customerName}'
                                : state.t('Session Locked', 'సెషన్ లాక్ చేయబడింది'),
                            textAlign: TextAlign.center,
                            style: tt.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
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
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                          if (_statusError != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _statusError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFF8A80),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          PressScale(
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _checking
                                    ? null
                                    : () {
                                        SoundService.tap();
                                        _attemptUnlock();
                                      },
                                icon: _checking
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.lock_open_rounded),
                                label: Text(
                                  _checking
                                      ? state.t('Verifying...', 'ధృవీకరిస్తోంది...')
                                      : state.t(
                                          'Unlock with Fingerprint / Lock',
                                          'ఫింగర్‌ప్రింట్ / లాక్‌తో అన్‌లాక్ చేయండి',
                                        ),
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E9A5D),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: _lime.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              SoundService.tap();
                              state.logout();
                            },
                            child: Text(
                              state.t(
                                'Verify with SIM OTP Instead',
                                'బదులుగా SIM OTP తో ధృవీకరించండి',
                              ),
                              style: const TextStyle(
                                color: _lime,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
