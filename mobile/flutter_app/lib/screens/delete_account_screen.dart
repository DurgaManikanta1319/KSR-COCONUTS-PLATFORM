import 'package:flutter/material.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/otp_guard_sheet.dart';
import '../widgets/shared_widgets.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirmCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  bool _understood = false;
  bool _submitting = false;
  String? _errorMsg;
  String? _retentionNote;
  bool _deleted = false;

  @override
  void dispose() {
    _confirmCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleDeleteAccount() async {
    final state = AppStateScope.of(context);
    if (!state.isLoggedIn || state.customerPhone.trim().isEmpty) {
      setState(() {
        _errorMsg = state.t(
          'Please sign in with your registered mobile number before deleting an account.',
          'ఖాతాను తొలగించే ముందు దయచేసి మీ రిజిస్టర్డ్ మొబైల్ నంబర్‌తో లాగిన్ అవ్వండి.',
        );
      });
      return;
    }

    if (!_understood) {
      setState(() {
        _errorMsg = state.t(
          'Please confirm that you understand account deletion is permanent.',
          'ఖాతా తొలగింపు శాశ్వతమని మీరు అర్థం చేసుకున్నారని నిర్ధారించండి.',
        );
      });
      return;
    }

    if (_confirmCtrl.text.trim().toUpperCase() != 'DELETE') {
      setState(() {
        _errorMsg = state.t(
          'Please type DELETE in capital letters to proceed.',
          'కొనసాగడానికి DELETE అని టైప్ చేయండి.',
        );
      });
      return;
    }

    setState(() => _errorMsg = null);

    // Step 1: Authenticated SIM OTP verification
    final verified = await ensureOtpVerifiedForAction(
      context,
      actionTitle: state.t('Permanent Account Deletion', 'శాశ్వత ఖాతా తొలగింపు'),
      alwaysRequireOtp: true,
    );
    if (!verified || !mounted) {
      setState(() {
        _errorMsg = state.t(
          'Verification cancelled. Your account was not deleted.',
          'ధృవీకరణ రద్దు చేయబడింది. మీ ఖాతా తొలగించబడలేదు.',
        );
      });
      return;
    }

    // Step 2: Explicit final confirmation dialog
    final finalConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Final Confirmation', 'తుది నిర్ధారణ')),
        content: Text(
          state.t(
            'This will permanently delete your profile (${state.customerPhone}) and anonymize completed transaction records. This action cannot be undone.',
            'ఇది మీ ప్రొఫైల్ (${state.customerPhone})ను శాశ్వతంగా తొలగిస్తుంది. ఈ చర్యను వెనక్కి తీసుకోలేరు.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('Cancel', 'రద్దు')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.t('Delete Permanently', 'శాశ్వతంగా తొలగించు')),
          ),
        ],
      ),
    );
    if (finalConfirm != true || !mounted) return;

    setState(() {
      _submitting = true;
      _errorMsg = null;
    });

    final res = await state.api.deleteAccount(
      phone: state.customerPhone,
      confirmationText: _confirmCtrl.text.trim().toUpperCase(),
      verified: true,
      reason: _reasonCtrl.text.trim(),
    );

    if (!mounted) return;

    if (!res.ok) {
      SoundService.error();
      setState(() {
        _submitting = false;
        _errorMsg = res.error ?? 'Account deletion failed.';
      });
      return;
    }

    SoundService.success();
    await state.completeAccountDeletion();
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _deleted = true;
      _retentionNote = res.retentionNote;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = state.isDark;
    final cardBg = isDark ? const Color(0xFF073B25) : const Color(0xFFD8EEDC);
    final textColor = isDark ? const Color(0xFFF3F9E9) : const Color(0xFF073B25);
    final subColor = isDark ? Colors.white70 : const Color(0xFF23523B);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.t('Delete Account', 'ఖాతా తొలగింపు')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: _deleted
              ? NeonBorderCard(
                  active: true,
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const KsrBuddyAvatar(
                        role: KsrBuddyRole.support,
                        mood: KsrBuddyMood.thankYou,
                        size: 72,
                      ),
                      const SizedBox(height: 14),
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF35C978),
                        size: 42,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.t(
                          'Account Deleted Successfully',
                          'ఖాతా విజయవంతంగా తొలగించబడింది',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _retentionNote ??
                            state.t(
                              'Your personal profile and push tokens have been removed. Completed financial records remain anonymized for legal compliance.',
                              'మీ వ్యక్తిగత ప్రొఫైల్ తొలగించబడింది.',
                            ),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: subColor, height: 1.45),
                      ),
                      const SizedBox(height: 20),
                      NeonActionButton(
                        icon: Icons.home_rounded,
                        label: state.t('Return to Login', 'లాగిన్‌కు వెళ్ళండి'),
                        onPressed: () {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NeonBorderCard(
                      backgroundColor: cardBg,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          const KsrBuddyAvatar(
                            role: KsrBuddyRole.support,
                            mood: KsrBuddyMood.sad,
                            size: 60,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.t(
                                    'Permanent Account Deletion',
                                    'శాశ్వత ఖాతా తొలగింపు',
                                  ),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.t(
                                    'Review what happens to your data before confirming.',
                                    'నిర్ధారించే ముందు మీ డేటాకు ఏమి జరుగుతుందో సమీక్షించండి.',
                                  ),
                                  style: TextStyle(fontSize: 12.5, color: subColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    _PolicySectionCard(
                      title: state.t('Data Permanently Deleted', 'శాశ్వతంగా తొలగించబడే డేటా'),
                      icon: Icons.delete_forever_rounded,
                      accent: const Color(0xFFE53935),
                      cardBg: cardBg,
                      textColor: textColor,
                      subColor: subColor,
                      bullets: [
                        state.t(
                          'Customer profile (name, phone number, saved delivery address, and segment).',
                          'కస్టమర్ ప్రొఫైల్ (పేరు, ఫోన్ నంబర్, డెలివరీ చిరునామా).',
                        ),
                        state.t(
                          'Firebase Cloud Messaging (FCM) push notification device tokens.',
                          'పుష్ నోటిఫికేషన్ డివైస్ టోకెన్లు.',
                        ),
                        state.t(
                          'Local cart, saved favorites, and active session credentials.',
                          'స్థానిక కార్ట్, ఇష్టమైనవి మరియు సెషన్ వివరాలు.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _PolicySectionCard(
                      title: state.t(
                        'Data Anonymized & Retained (Legal Compliance)',
                        'చట్టపరమైన నిబంధనల కోసం అనామకీకరించబడే డేటా',
                      ),
                      icon: Icons.gavel_rounded,
                      accent: const Color(0xFF35C978),
                      cardBg: cardBg,
                      textColor: textColor,
                      subColor: subColor,
                      bullets: [
                        state.t(
                          'Completed orders, GST/tax invoices, and Cashfree/UPI payment records are anonymized (name, phone, and address removed) and retained as required by Indian accounting and tax law.',
                          'పూర్తయిన ఆర్డర్లు, ఇన్‌వాయిస్‌లు మరియు చెల్లింపు రికార్డులు వ్యక్తిగత వివరాలు లేకుండా అనామకీకరించబడి ఉంచబడతాయి.',
                        ),
                        state.t(
                          'Active in-progress orders must be delivered or cancelled before account deletion can proceed.',
                          'ప్రస్తుతం డెలివరీలో ఉన్న ఆర్డర్లు పూర్తయ్యే వరకు ఖాతా తొలగింపు సాధ్యం కాదు.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    NeonBorderCard(
                      backgroundColor: cardBg,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            state.isLoggedIn
                                ? '${state.t('Authenticated Account', 'ధృవీకరించబడిన ఖాతా')}: ${state.customerName.isNotEmpty ? state.customerName : 'Customer'} (${state.customerPhone})'
                                : state.t(
                                    'Not signed in — please sign in first.',
                                    'లాగిన్ కాలేదు — ముందుగా లాగిన్ అవ్వండి.',
                                  ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _reasonCtrl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: state.t(
                                'Reason for leaving (optional)',
                                'కారణం (ఐచ్ఛికం)',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: state.t(
                                'Type DELETE to confirm',
                                'నిర్ధారించడానికి DELETE అని టైప్ చేయండి',
                              ),
                              hintText: 'DELETE',
                            ),
                          ),
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            value: _understood,
                            onChanged: (v) => setState(() => _understood = v ?? false),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              state.t(
                                'I understand this will permanently delete my account and requires OTP verification.',
                                'ఇది నా ఖాతాను శాశ్వతంగా తొలగిస్తుందని మరియు OTP ధృవీకరణ అవసరమని నేను అర్థం చేసుకున్నాను.',
                              ),
                              style: TextStyle(fontSize: 12.5, color: textColor),
                            ),
                          ),
                          if (_errorMsg != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC62828).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFEF5350)),
                              ),
                              child: Text(
                                _errorMsg!,
                                style: const TextStyle(
                                  color: Color(0xFFEF5350),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC62828),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _submitting ? null : _handleDeleteAccount,
                              icon: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.delete_forever_rounded),
                              label: Text(
                                _submitting
                                    ? state.t('Deleting Account...', 'ఖాతా తొలగించబడుతోంది...')
                                    : state.t(
                                        'Permanently Delete My Account',
                                        'నా ఖాతాను శాశ్వతంగా తొలగించు',
                                      ),
                                style: const TextStyle(fontWeight: FontWeight.w800),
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
    );
  }
}

class _PolicySectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final Color cardBg;
  final Color textColor;
  final Color subColor;
  final List<String> bullets;

  const _PolicySectionCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.cardBg,
    required this.textColor,
    required this.subColor,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return NeonBorderCard(
      backgroundColor: cardBg,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(fontSize: 12.5, color: subColor, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
