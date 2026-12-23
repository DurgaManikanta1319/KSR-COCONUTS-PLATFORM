import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/sms_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

/// Enforces strict SIM OTP verification before sensitive actions such as UPI payments
/// or important features (especially when logged in via Emergency Login).
Future<bool> ensureOtpVerifiedForAction(
  BuildContext context, {
  required String actionTitle,
  bool alwaysRequireOtp = false,
  String Function()? otpGenerator,
}) async {
  final state = AppStateScope.of(context);
  if (!alwaysRequireOtp && state.isOtpVerified) {
    return true;
  }

  final verified = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _OtpGuardSheet(
      actionTitle: actionTitle,
      otpGenerator: otpGenerator,
    ),
  );

  if (verified == true) {
    await state.markOtpVerified();
    return true;
  }
  return false;
}

class _OtpGuardSheet extends StatefulWidget {
  final String actionTitle;
  final String Function()? otpGenerator;

  const _OtpGuardSheet({
    required this.actionTitle,
    this.otpGenerator,
  });

  @override
  State<_OtpGuardSheet> createState() => _OtpGuardSheetState();
}

class _OtpGuardSheetState extends State<_OtpGuardSheet> {
  static const _lime = Color(0xFFA6F060);
  static const _maxAttempts = 3;

  final _phoneCtrl = TextEditingController();
  final List<TextEditingController> _otpCtrls =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _otpFocus = List.generate(4, (_) => FocusNode());

  String? _generatedOtp;
  DateTime? _expiresAt;
  bool _sending = false;
  bool _otpSent = false;
  int _failedAttempts = 0;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppStateScope.of(context);
      _phoneCtrl.text =
          state.customerPhone.replaceFirst(RegExp(r'^\+91'), '');
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _phoneCtrl.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = 30);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _cooldownSeconds <= 1) {
        t.cancel();
        if (mounted) setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  bool _isValidIndianMobile(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits);
  }

  Future<void> _sendOtp() async {
    if (_sending || _cooldownSeconds > 0) return;
    unawaited(SoundService.tap());
    final state = AppStateScope.of(context);
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (!_isValidIndianMobile(digits)) {
      unawaited(SoundService.error());
      setState(() {
        _error = state.t(
          'Enter a valid 10-digit Indian mobile number (starting with 6–9).',
          'దయచేసి సరైన 10 అంకెల మొబైల్ నంబర్ (6–9 తో ప్రారంభమయ్యే) నమోదు చేయండి.',
        );
      });
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    final otp = widget.otpGenerator != null
        ? widget.otpGenerator!()
        : (1000 + math.Random.secure().nextInt(9000)).toString();
    final name =
        state.customerName.isNotEmpty ? state.customerName : 'Customer';
    final message =
        'KSR Coconuts: Hi $name, $otp is your login OTP, valid for 2 minutes. '
        'Never share it. Farm fresh from Ethakota.';

    final sent = await SmsService.sendDirectSms(
      rawPhone: '+91$digits',
      message: message,
    );
    if (!mounted) return;

    if (!sent) {
      unawaited(SoundService.error());
      setState(() {
        _sending = false;
        _error = state.t(
          'Could not send SIM OTP. Check SIM/network or SMS permission.',
          'SIM OTP పంపలేకపోయాము. SIM/నెట్‌వర్క్ లేదా SMS అనుమతిని తనిఖీ చేయండి.',
        );
      });
      return;
    }

    unawaited(SoundService.otpSent());
    _startCooldown();
    setState(() {
      _sending = false;
      _otpSent = true;
      _generatedOtp = otp;
      _expiresAt = DateTime.now().add(const Duration(minutes: 2));
      _failedAttempts = 0;
      for (final c in _otpCtrls) {
        c.clear();
      }
    });
    _otpFocus.first.requestFocus();
  }

  void _verifyOtp() {
    final state = AppStateScope.of(context);
    final entered = _otpCtrls.map((c) => c.text.trim()).join();
    if (_generatedOtp == null || _expiresAt == null) {
      setState(() => _error = state.t('Request an OTP first.', 'ముందుగా OTP పొందండి.'));
      return;
    }
    if (DateTime.now().isAfter(_expiresAt!)) {
      unawaited(SoundService.error());
      setState(() {
        _generatedOtp = null;
        _error = state.t('OTP expired. Tap Resend OTP.', 'OTP గడువు ముగిసింది. మళ్లీ పంపండి.');
      });
      return;
    }
    if (entered.length < 4 || entered != _generatedOtp) {
      unawaited(SoundService.error());
      _failedAttempts++;
      if (_failedAttempts >= _maxAttempts) {
        setState(() {
          _generatedOtp = null;
          _error = state.t(
            'Too many incorrect attempts. Please request a new OTP.',
            'చాలా తప్పు ప్రయత్నాలు. దయచేసి కొత్త OTP పొందండి.',
          );
        });
      } else {
        setState(() {
          _error = state.t(
            'Incorrect OTP (${_maxAttempts - _failedAttempts} attempts left).',
            'తప్పు OTP (${_maxAttempts - _failedAttempts} ప్రయత్నాలు మిగిలాయి).',
          );
        });
      }
      return;
    }

    unawaited(SoundService.success());
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: CyberLeafSparkleBackground(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                const Icon(Icons.verified_user_rounded, color: _lime, size: 36),
                const SizedBox(height: 10),
                Text(
                  widget.actionTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.t(
                    'Strict SIM OTP verification is required to protect UPI payments and important actions.',
                    'UPI చెల్లింపులు మరియు ముఖ్యమైన చర్యలను రక్షించడానికి ఖచ్చితమైన SIM OTP ధృవీకరణ అవసరం.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _phoneCtrl,
                  enabled: !_otpSent,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    counterText: '',
                    prefixText: '+91 ',
                    prefixStyle: const TextStyle(color: _lime, fontWeight: FontWeight.w800),
                    labelText: state.t('10-Digit Mobile Number', '10 అంకెల మొబైల్ నంబర్'),
                    labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                if (_otpSent) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      return Container(
                        width: 54,
                        height: 58,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        child: TextField(
                          controller: _otpCtrls[i],
                          focusNode: _otpFocus[i],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.28),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: _lime.withValues(alpha: 0.55),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: _lime, width: 1.8),
                            ),
                          ),
                          onChanged: (v) {
                            if (v.isNotEmpty) {
                              unawaited(SoundService.digit());
                              if (i < 3) {
                                _otpFocus[i + 1].requestFocus();
                              } else {
                                _verifyOtp();
                              }
                            } else if (i > 0) {
                              _otpFocus[i - 1].requestFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFF8A80),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _sending ? null : (_otpSent ? _verifyOtp : _sendOtp),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E9A5D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _sending
                          ? state.t('Sending OTP...', 'OTP పంపుతోంది...')
                          : _otpSent
                              ? state.t('Verify & Proceed', 'ధృవీకరించి కొనసాగండి')
                              : state.t('Send SIM OTP', 'SIM OTP పంపండి'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_otpSent)
                      TextButton(
                        onPressed: _cooldownSeconds > 0 ? null : _sendOtp,
                        child: Text(
                          _cooldownSeconds > 0
                              ? 'Resend in ${_cooldownSeconds}s'
                              : state.t('Resend OTP', 'OTP మళ్లీ పంపండి'),
                          style: const TextStyle(color: _lime),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    TextButton(
                      onPressed: () {
                        SoundService.tap();
                        Navigator.pop(context, false);
                      },
                      child: Text(
                        state.t('Cancel', 'రద్దు'),
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
