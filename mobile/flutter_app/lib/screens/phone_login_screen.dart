import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/sms_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';

/// KSR Coconuts™ Sign-In & SIM OTP Verification matching the 4-screen animated UI
/// with live cyber-net, falling leaves, sparkles, and WAV SFX.
class PhoneLoginScreen extends StatefulWidget {
  final VoidCallback? onVerified;
  final Duration otpTtl;
  final Duration resendCooldown;
  final String emergencyCode;
  final String Function()? otpGenerator;

  const PhoneLoginScreen({
    super.key,
    this.onVerified,
    this.otpTtl = const Duration(minutes: 2),
    this.resendCooldown = const Duration(seconds: 30),
    this.emergencyCode = '998915',
    this.otpGenerator,
  });

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen>
    with TickerProviderStateMixin {
  static const _forestDark = Color(0xFF154B1B);
  static const _forestMid = Color(0xFF2B6E30);
  static const _lime = Color(0xFF2E8B3D);
  static const _gold = Color(0xFFB7791F);
  static const int _maxOtpAttempts = 3;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emergencyCodeCtrl = TextEditingController();
  final List<TextEditingController> _otpCtrls =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _otpFocus = List.generate(4, (_) => FocusNode());

  late final AnimationController _shakeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  String? _generatedOtp;
  DateTime? _otpExpiresAt;
  bool _sending = false;
  bool _verifying = false;
  bool _otpStep = false;
  bool _emergencyMode = false;
  bool _otpInvalid = false;
  bool _loginSuccess = false;
  int _failedAttempts = 0;
  int _resendRemaining = 0;
  Timer? _resendTimer;
  String? _errorText;
  String _formattedPhone = '';
  int _hoveredBox = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppStateScope.of(context);
      if (state.customerName.isNotEmpty) _nameCtrl.text = state.customerName;
      if (state.customerPhone.isNotEmpty) {
        _phoneCtrl.text = state.customerPhone.replaceFirst(RegExp(r'^\+91'), '');
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emergencyCodeCtrl.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    _shakeCtrl.dispose();
    super.dispose();
  }

  bool _isValidIndianMobile(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits);
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    final secs = widget.resendCooldown.inSeconds;
    if (secs <= 0) {
      _resendRemaining = 0;
      return;
    }
    setState(() => _resendRemaining = secs);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _resendRemaining <= 1) {
        t.cancel();
        if (mounted) setState(() => _resendRemaining = 0);
      } else {
        setState(() => _resendRemaining--);
      }
    });
  }

  String _normalizeIndianPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.startsWith('91') && digits.length == 12) return '+$digits';
    return raw.trim();
  }

  String get _currentOtp => _otpCtrls.map((c) => c.text.trim()).join();

  Future<void> _sendSimOtp() async {
    if (_sending || (_otpStep && _resendRemaining > 0)) return;
    unawaited(SoundService.tap());

    final state = AppStateScope.of(context);
    final name = _nameCtrl.text.trim();
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (name.length < 2 || !_isValidIndianMobile(digits)) {
      unawaited(SoundService.error());
      setState(() {
        _errorText = state.t(
          'Enter your full name and a valid 10-digit Indian mobile number (6–9).',
          'దయచేసి మీ పేరు మరియు సరైన 10 అంకెల మొబైల్ నంబర్ (6–9) నమోదు చేయండి.',
        );
      });
      return;
    }

    setState(() {
      _sending = true;
      _errorText = null;
      _otpInvalid = false;
    });

    final otp = widget.otpGenerator != null
        ? widget.otpGenerator!()
        : (1000 + math.Random.secure().nextInt(9000)).toString();
    final formattedPhone = _normalizeIndianPhone(_phoneCtrl.text);

    final message =
        'KSR Coconuts: Hi $name, $otp is your login OTP, valid for 2 minutes. '
        'Never share it. Farm fresh from Ethakota.';

    bool smsSent = false;
    try {
      smsSent = await SmsService.sendDirectSms(
        rawPhone: formattedPhone,
        message: message,
      );
    } catch (_) {
      smsSent = false;
    }

    if (!mounted) return;

    if (!smsSent) {
      setState(() {
        _sending = false;
        _errorText = state.t(
          'Could not send SIM verification SMS. Check SIM/network or SMS permission and try again.',
          'SIM ద్వారా OTP పంపలేకపోయాము. దయచేసి నెట్‌వర్క్ లేదా SMS అనుమతిని తనిఖీ చేయండి.',
        );
      });
      return;
    }

    unawaited(SoundService.otpSent());
    _startResendCooldown();

    setState(() {
      _sending = false;
      _generatedOtp = otp;
      _otpExpiresAt = DateTime.now().add(widget.otpTtl);
      _formattedPhone = formattedPhone;
      _otpStep = true;
      _failedAttempts = 0;
      for (final c in _otpCtrls) {
        c.clear();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocus.first.requestFocus();
    });
  }

  void _onOtpBoxChanged(int index, String value) {
    setState(() {
      _otpInvalid = false;
      _errorText = null;
    });

    if (value.isNotEmpty) {
      unawaited(SoundService.digit());
    }

    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (var i = 0; i < 4; i++) {
        _otpCtrls[i].text = i < digits.length ? digits[i] : '';
      }
      if (digits.length >= 4) {
        _otpFocus.last.unfocus();
        unawaited(_verifyAndLogin());
      }
      return;
    }

    if (value.isNotEmpty && index < 3) {
      _otpFocus[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocus[index - 1].requestFocus();
    }

    if (_currentOtp.length == 4) {
      unawaited(_verifyAndLogin());
    }
  }

  Future<void> _verifyAndLogin() async {
    if (_verifying) return;
    final state = AppStateScope.of(context);
    final entered = _currentOtp;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    if (entered.length < 4) {
      unawaited(SoundService.error());
      setState(() {
        _otpInvalid = true;
        _errorText = state.t('Enter all 4 digits.', 'మొత్తం 4 అంకెలు నమోదు చేయండి.');
      });
      if (!reducedMotion) unawaited(_shakeCtrl.forward(from: 0));
      return;
    }

    setState(() {
      _verifying = true;
      _otpInvalid = false;
      _errorText = null;
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final isExpired =
        _otpExpiresAt != null && DateTime.now().isAfter(_otpExpiresAt!);

    if (isExpired) {
      unawaited(SoundService.error());
      setState(() {
        _verifying = false;
        _otpInvalid = true;
        _generatedOtp = null;
        _errorText = state.t(
          'Verification code expired. Please tap Resend OTP.',
          'OTP గడువు ముగిసింది. దయచేసి Resend OTP నొక్కండి.',
        );
      });
      if (!reducedMotion) unawaited(_shakeCtrl.forward(from: 0));
      return;
    }

    if (_generatedOtp == null || entered != _generatedOtp) {
      unawaited(SoundService.error());
      _failedAttempts++;
      final lockedOut = _failedAttempts >= _maxOtpAttempts;
      setState(() {
        _verifying = false;
        _otpInvalid = true;
        if (lockedOut) {
          _generatedOtp = null;
          _errorText = state.t(
            'Too many wrong attempts. Please tap Resend OTP for a new code.',
            'చాలా తప్పు ప్రయత్నాలు. కొత్త కోడ్ కోసం Resend OTP నొక్కండి.',
          );
        } else {
          _errorText = state.t(
            'Incorrect verification code (${_maxOtpAttempts - _failedAttempts} attempts left).',
            'తప్పు OTP కోడ్ (${_maxOtpAttempts - _failedAttempts} ప్రయత్నాలు మిగిలాయి).',
          );
        }
      });
      if (!reducedMotion) unawaited(_shakeCtrl.forward(from: 0));
      return;
    }

    _generatedOtp = null;
    _resendTimer?.cancel();
    final formattedPhone = _normalizeIndianPhone(_phoneCtrl.text);
    await state.loginWithPhone(
      name: _nameCtrl.text.trim(),
      phone: formattedPhone,
    );
    unawaited(SoundService.success());
    if (!mounted) return;

    setState(() {
      _verifying = false;
      _loginSuccess = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (widget.onVerified != null) {
      widget.onVerified!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _verifyEmergencyLogin() async {
    if (_verifying) return;
    unawaited(SoundService.tap());

    final state = AppStateScope.of(context);
    final name = _nameCtrl.text.trim();
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    final code = _emergencyCodeCtrl.text.trim();

    if (name.length < 2 || !_isValidIndianMobile(digits)) {
      unawaited(SoundService.error());
      setState(() {
        _errorText = state.t(
          'Enter your full name and a valid 10-digit Indian mobile number (6–9).',
          'దయచేసి మీ పేరు మరియు సరైన 10 అంకెల మొబైల్ నంబర్ నమోదు చేయండి.',
        );
      });
      return;
    }

    if (code != widget.emergencyCode) {
      unawaited(SoundService.error());
      setState(() {
        _errorText = state.t(
          'Invalid Emergency Farm Code. Contact +91 9989152333 for assistance.',
          'తప్పు అత్యవసర కోడ్. సహాయం కోసం +91 9989152333 కు కాల్ చేయండి.',
        );
      });
      return;
    }

    setState(() {
      _verifying = true;
      _errorText = null;
    });

    await state.loginEmergency(
      name: name,
      phone: _normalizeIndianPhone(_phoneCtrl.text),
    );
    unawaited(SoundService.success());
    if (!mounted) return;

    setState(() {
      _verifying = false;
      _loginSuccess = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (widget.onVerified != null) {
      widget.onVerified!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tt = Theme.of(context).textTheme;
    final screenH = MediaQuery.sizeOf(context).height;
    final logoSize = (screenH * 0.16).clamp(96.0, 128.0);

    return Scaffold(
      backgroundColor: const Color(0xFFE8FAED),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Bright tropical mint sky gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFECFAEF),
                  Color(0xFFC9F1D5),
                  Color(0xFFE6F8EB),
                ],
              ),
            ),
          ),
          // Sunlit coconut orchard bottom strip with smooth top fade
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: screenH * 0.24,
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black],
                stops: [0.0, 0.45],
              ).createShader(rect),
              blendMode: BlendMode.dstIn,
              child: Image.asset(
                'assets/images/farm_orchard.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          // Top-left & top-right tropical palm leaves
          Positioned(
            left: -22,
            top: -12,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: 0.45,
                child: Icon(
                  Icons.park_rounded,
                  size: 130,
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.22),
                ),
              ),
            ),
          ),
          Positioned(
            right: -24,
            top: -10,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.45,
                child: Icon(
                  Icons.park_rounded,
                  size: 138,
                  color: const Color(0xFF1B5E20).withValues(alpha: 0.20),
                ),
              ),
            ),
          ),
          // Floating tropical leaves
          const Particles(
            type: ParticleType.leaves,
            count: 14,
            child: SizedBox.expand(),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar: optional back + frosted white SFX pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: [
                      if (widget.onVerified == null &&
                          Navigator.of(context).canPop() &&
                          !_loginSuccess)
                        PressScale(
                          child: IconButton.filledTonal(
                            onPressed: () {
                              unawaited(SoundService.tap());
                              Navigator.of(context).pop(false);
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.85),
                              foregroundColor: _forestDark,
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                      const Spacer(),
                      PressScale(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => state.toggleSoundEffects(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF1B5E20).withValues(alpha: 0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  state.soundEffectsEnabled
                                      ? Icons.volume_up_rounded
                                      : Icons.volume_off_rounded,
                                  size: 14,
                                  color: _forestDark,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  state.soundEffectsEnabled
                                      ? state.t('SFX On', 'సౌండ్ ఆన్')
                                      : state.t('SFX Off', 'సౌండ్ ఆఫ్'),
                                  style: const TextStyle(
                                    color: _forestDark,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Rounded-square KSR Coconuts emblem with scale-in & soft green glow
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.82, end: 1.0),
                            duration: const Duration(milliseconds: 520),
                            curve: Curves.easeOutBack,
                            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                            child: Container(
                              width: logoSize,
                              height: logoSize,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00C853).withValues(alpha: 0.26),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Image.asset(
                                    'assets/images/app_icon.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _loginSuccess
                                ? _buildSuccessView(state, tt)
                                : (_otpStep
                                    ? _buildOtpStep(state, tt)
                                    : _buildPhoneStep(state, tt)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleGoogleQuickSignIn(dynamic state) async {
    unawaited(SoundService.tap());
    final nameCtrl = TextEditingController(
      text: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : 'KSR Member',
    );
    final phoneCtrl = TextEditingController(
      text: _phoneCtrl.text.trim(),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Text('G ', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4285F4), fontSize: 20)),
            const SizedBox(width: 6),
            Expanded(child: Text(state.t('Continue with Google', 'Google తో కొనసాగండి'))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: state.t('Your Name', 'మీ పేరు')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: InputDecoration(
                labelText: state.t('10-digit Mobile Number', '10-అంకెల మొబైల్ నంబర్'),
                prefixText: '+91 ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.t('Cancel', 'రద్దు'))),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().length < 2 || !_isValidIndianMobile(phoneCtrl.text)) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(state.t('Sign In', 'సైన్ ఇన్')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _nameCtrl.text = nameCtrl.text.trim();
    _phoneCtrl.text = phoneCtrl.text.trim();
    await _sendSimOtp();
  }

  Widget _buildPhoneStep(dynamic state, TextTheme tt) {
    return Column(
      key: const ValueKey('phone_step'),
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.eco_rounded, color: Color(0xFF4CAF50), size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  state.t('Welcome to\nKSR Coconuts', 'KSR కోకోనట్స్ కు\nస్వాగతం'),
                  textAlign: TextAlign.center,
                  style: tt.headlineMedium?.copyWith(
                    color: _forestDark,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.eco_rounded, color: Color(0xFF4CAF50), size: 20),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: const Duration(milliseconds: 200),
          child: Text(
            state.t(
              'Sign in with your mobile number',
              'మీ మొబైల్ నంబర్‌తో లాగిన్ అవ్వండి',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _forestDark.withValues(alpha: 0.78),
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFF81C784).withValues(alpha: 0.75),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00C853).withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              KsrBuddyGuideCard(
                role: KsrBuddyRole.ai,
                mood: KsrBuddyMood.wave,
                message: state.t(
                  'Enter your name & 10-digit mobile — I\'ll send your SIM OTP! 🥥👋',
                  'మీ పేరు & 10 అంకెల మొబైల్ నంబర్ ఇవ్వండి — నేను SIM OTP పంపుతాను! 🥥👋',
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 260),
                child: TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: _forestDark, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.94),
                    hintText: state.t('Full name', 'పూర్తి పేరు'),
                    hintStyle: TextStyle(color: _forestDark.withValues(alpha: 0.45)),
                    prefixIcon: const Icon(Icons.person_outline_rounded, color: _forestDark),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: _forestMid.withValues(alpha: 0.24)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: const BorderSide(color: Color(0xFF1B7A2B), width: 2.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 340),
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: const TextStyle(
                    color: _forestDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.94),
                    hintText: state.t('10-digit mobile number', '10-అంకెల మొబైల్ నంబర్'),
                    hintStyle: TextStyle(color: _forestDark.withValues(alpha: 0.45)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.phone_outlined, color: _forestDark, size: 20),
                          SizedBox(width: 8),
                          Text(
                            '+91',
                            style: TextStyle(
                              color: _forestDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: _forestMid.withValues(alpha: 0.24)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: const BorderSide(color: Color(0xFF1B7A2B), width: 2.0),
                    ),
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    _errorText!,
                    style: const TextStyle(
                      color: Color(0xFFB71C1C),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (_emergencyMode) ...[
                TextField(
                  controller: _emergencyCodeCtrl,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: const TextStyle(
                    color: _forestDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.94),
                    hintText: state.t(
                      '6-digit Emergency Farm Code',
                      '6-అంకెల అత్యవసర కోడ్',
                    ),
                    hintStyle: TextStyle(
                      color: _forestDark.withValues(alpha: 0.45),
                      letterSpacing: 0,
                    ),
                    prefixIcon: const Icon(
                      Icons.emergency_share_rounded,
                      color: _gold,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: _gold.withValues(alpha: 0.55)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: const BorderSide(color: _gold, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.t(
                    'Emergency access lets you browse & call. UPI payments still require SIM OTP.',
                    'అత్యవసర లాగిన్ బ్రౌజ్ & కాల్ అనుమతిస్తుంది. UPI చెల్లింపులకు SIM OTP అవసరం.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _gold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _gradientActionButton(
                  loading: _verifying,
                  label: state.t('Verify Emergency Access', 'అత్యవసర లాగిన్ చేయండి'),
                  onPressed: _verifying ? null : _verifyEmergencyLogin,
                ),
              ] else ...[
                KsrPulseGlow(
                  child: KsrShimmerSweep(
                    borderRadius: BorderRadius.circular(999),
                    child: _gradientActionButton(
                      loading: _sending,
                      label: _sending
                          ? state.t('Sending OTP...', 'OTP పంపుతోంది...')
                          : state.t('Send OTP', 'OTP పంపండి'),
                      onPressed: _sending ? null : _sendSimOtp,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: Divider(color: _forestDark.withValues(alpha: 0.16))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        state.t('or', 'లేదా'),
                        style: TextStyle(
                          color: _forestDark.withValues(alpha: 0.65),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: _forestDark.withValues(alpha: 0.16))),
                  ],
                ),
                const SizedBox(height: 12),
                PressScale(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _sending ? null : () => _handleGoogleQuickSignIn(state),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _forestMid.withValues(alpha: 0.14)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'G',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF4285F4),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              state.t('Continue with Google', 'Google తో కొనసాగండి'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF1F2937),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(dynamic state, TextTheme tt) {
    return Column(
      key: const ValueKey('otp_step'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          state.t('Enter verification code', 'ధృవీకరణ కోడ్ నమోదు చేయండి'),
          textAlign: TextAlign.center,
          style: tt.headlineMedium?.copyWith(
            color: _forestDark,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(color: _forestDark.withValues(alpha: 0.78), fontSize: 13.5),
            children: [
              TextSpan(text: state.t('Code sent to ', 'కోడ్ పంపబడింది ')),
              TextSpan(
                text: _formattedPhone,
                style: const TextStyle(color: _forestMid, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white,
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B5E20).withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (context, child) {
                  final t = _shakeCtrl.value;
                  final dx = _shakeCtrl.isAnimating
                      ? math.sin(t * math.pi * 6) * 10 * (1 - t)
                      : 0.0;
                  return Transform.translate(offset: Offset(dx, 0), child: child);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final hasDigit = _otpCtrls[i].text.isNotEmpty;
                    final hovered = _hoveredBox == i;
                    final borderColor = _otpInvalid
                        ? Colors.redAccent
                        : (hasDigit || hovered
                            ? const Color(0xFF35C978)
                            : const Color(0xFF073B25).withValues(alpha: 0.35));

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: MouseRegion(
                        onEnter: (_) => setState(() => _hoveredBox = i),
                        onExit: (_) => setState(() => _hoveredBox = -1),
                        child: AnimatedScale(
                          scale: hasDigit ? 1.06 : (hovered ? 1.03 : 1.0),
                          duration: const Duration(milliseconds: 140),
                          curve: Curves.easeOutBack,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 56,
                            height: 62,
                            decoration: BoxDecoration(
                              color: hasDigit
                                  ? const Color(0xFFD8EEDC)
                                  : const Color(0xFFF3F9E9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: borderColor,
                                width: _otpInvalid || hasDigit ? 2.0 : 1.4,
                              ),
                              boxShadow: hasDigit || _otpInvalid
                                  ? [
                                      BoxShadow(
                                        color: (_otpInvalid
                                                ? Colors.redAccent
                                                : const Color(0xFF35C978))
                                            .withValues(alpha: 0.28),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : const [],
                            ),
                            child: Center(
                              child: TextField(
                                controller: _otpCtrls[i],
                                focusNode: _otpFocus[i],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 4,
                                cursorColor: const Color(0xFF073B25),
                                style: const TextStyle(
                                  color: Color(0xFF073B25),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  fillColor: Colors.transparent,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (v) => _onOtpBoxChanged(i, v),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                KsrShakeOnError(
                  errorKey: _errorText,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD32F2F), width: 1.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFB71C1C),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _errorText!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFB71C1C),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _gradientActionButton(
                loading: _verifying,
                label: _verifying
                    ? state.t('Verifying...', 'ధృవీకరిస్తోంది...')
                    : state.t('Verify and sign in', 'ధృవీకరించి లాగిన్ చేయండి'),
                onPressed: _verifying ? null : _verifyAndLogin,
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  PressScale(
                    child: TextButton(
                      onPressed: (_sending || _resendRemaining > 0)
                          ? null
                          : _sendSimOtp,
                      child: Text(
                        _resendRemaining > 0
                            ? 'Resend OTP (${_resendRemaining}s)'
                            : state.t('Resend OTP', 'Resend OTP'),
                        style: TextStyle(
                          color: _resendRemaining > 0
                              ? _forestDark.withValues(alpha: 0.45)
                              : _forestMid,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  PressScale(
                    child: TextButton(
                      onPressed: () {
                        unawaited(SoundService.tap());
                        setState(() {
                          _otpStep = false;
                          _otpInvalid = false;
                          _errorText = null;
                          for (final c in _otpCtrls) {
                            c.clear();
                          }
                        });
                      },
                      child: Text(
                        state.t('Change number', 'నంబర్ మార్చండి'),
                        style: TextStyle(
                          color: _forestDark.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView(dynamic state, TextTheme tt) {
    return Column(
      key: const ValueKey('success_step'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          builder: (_, t, _) {
            return SizedBox(
              width: 112,
              height: 112,
              child: CustomPaint(
                painter: _AnimatedTickPainter(
                  progress: Curves.easeOutCubic.transform(t),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        Text(
          state.t('Login successful', 'లాగిన్ విజయవంతమైంది'),
          textAlign: TextAlign.center,
          style: tt.headlineMedium?.copyWith(
            color: _forestDark,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          state.t(
            'Taking you to today’s fresh harvest',
            'నేటి తాజా పంట వద్దకు తీసుకెళ్తోంది',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _forestDark.withValues(alpha: 0.78),
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _gradientActionButton({
    required bool loading,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return PressScale(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            colors: onPressed == null
                ? [
                    const Color(0xFF4CAF50).withValues(alpha: 0.45),
                    const Color(0xFF1B7A2B).withValues(alpha: 0.45),
                  ]
                : const [
                    Color(0xFF4CAF50),
                    Color(0xFF156E25),
                  ],
          ),
          boxShadow: onPressed == null
              ? const []
              : [
                  BoxShadow(
                    color: const Color(0xFF1B7A2B).withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
              child: Row(
                children: [
                  const SizedBox(width: 32),
                  Expanded(
                    child: Center(
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void unawaited(Future<void> future) {}

class _AnimatedTickPainter extends CustomPainter {
  final double progress;

  const _AnimatedTickPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    const lime = Color(0xFFA6F060);

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = lime.withValues(alpha: 0.14),
    );

    final ringProgress = (progress / 0.55).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * ringProgress,
      false,
      Paint()
        ..color = lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

    final tickProgress = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
    if (tickProgress > 0) {
      final tickPath = Path()
        ..moveTo(size.width * 0.30, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.66)
        ..lineTo(size.width * 0.72, size.height * 0.36);

      final metric = tickPath.computeMetrics().first;
      final extracted = metric.extractPath(0, metric.length * tickProgress);

      canvas.drawPath(
        extracted,
        Paint()
          ..color = lime
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_AnimatedTickPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
