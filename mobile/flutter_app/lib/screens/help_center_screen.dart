import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/app_update_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';
import 'delete_account_screen.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String _category = 'Bug Report';
  String? _screenshotDataUrl;
  String? _screenshotName;
  bool _submitting = false;
  String? _submitError;
  String? _submittedId;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $rawUrl')),
      );
    }
  }

  Future<void> _pickScreenshot() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 72,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 650000) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Screenshot is too large. Please choose a smaller image.'),
          ),
        );
        return;
      }
      final b64 = base64Encode(bytes);
      setState(() {
        _screenshotDataUrl = 'data:image/jpeg;base64,$b64';
        _screenshotName = picked.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick image: $e')),
      );
    }
  }

  Future<void> _submitFeedback() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = AppStateScope.of(context);
    setState(() {
      _submitting = true;
      _submitError = null;
      _submittedId = null;
    });

    final res = await state.api.submitFeedback(
      category: _category,
      subject: _subjectCtrl.text.trim(),
      message: _messageCtrl.text.trim(),
      screenshotDataUrl: _screenshotDataUrl,
      customerName: state.customerName.isNotEmpty ? state.customerName : 'App User',
      phone: state.customerPhone,
      appVersion: AppUpdateService.installedVersion,
    );

    if (!mounted) return;
    if (res.ok) {
      SoundService.success();
      _subjectCtrl.clear();
      _messageCtrl.clear();
      setState(() {
        _submitting = false;
        _screenshotDataUrl = null;
        _screenshotName = null;
        _submittedId = res.id ?? 'Saved';
      });
    } else {
      SoundService.error();
      setState(() {
        _submitting = false;
        _submitError = res.error ?? 'Failed to submit feedback.';
      });
    }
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
        title: Text(state.t('Buddy Help Center', 'బడ్డీ సహాయ కేంద్రం')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. HEADER
              FadeSlideIn(
                child: NeonBorderCard(
                  active: true,
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const KsrBuddyAvatar(
                        role: KsrBuddyRole.support,
                        mood: KsrBuddyMood.happy,
                        size: 68,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.t('Buddy Help Center', 'బడ్డీ సహాయ కేంద్రం'),
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.t(
                                'Your friendly KSR support companion.',
                                'మీ స్నేహపూర్వక KSR సహాయ మిత్రుడు.',
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                color: subColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.t(
                                'Hi there! How can Buddy help you today?',
                                'హలో! ఈరోజు బడ్డీ మీకు ఎలా సహాయం చేయగలడు?',
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? const Color(0xFFC8F58A)
                                    : const Color(0xFF15803D),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. MEET THE APP DEVELOPER
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: NeonBorderCard(
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const KsrBuddySvg(KsrBuddyIcon.team, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            state.t('Meet the App Developer', 'యాప్ డెవలపర్'),
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'K. MANIKANTA',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'App Developer • 9618667957',
                        style: TextStyle(
                          fontSize: 13,
                          color: subColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF35C978),
                                foregroundColor: const Color(0xFF073B25),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => _launchUrl('tel:9618667957'),
                              icon: const KsrBuddySvg(KsrBuddyIcon.phone, size: 18),
                              label: Text(state.t('Call', 'కాల్ చేయండి')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF073B25),
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFF35C978)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => _launchUrl('https://wa.me/919618667957'),
                              icon: const KsrBuddySvg(KsrBuddyIcon.chat, size: 18),
                              label: const Text('WhatsApp'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. WHATSAPP SUPPORT
              FadeSlideIn(
                delay: const Duration(milliseconds: 110),
                child: NeonBorderCard(
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const KsrBuddySvg(KsrBuddyIcon.chat, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            state.t('Chat with Our Team', 'మా బృందంతో చాట్ చేయండి'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.t(
                          'Report app issues, ask questions or request assistance.',
                          'యాప్ సమస్యలను నివేదించండి, ప్రశ్నలు అడగండి లేదా సహాయం కోరండి.',
                        ),
                        style: TextStyle(fontSize: 13, color: subColor),
                      ),
                      const SizedBox(height: 14),
                      NeonActionButton(
                        icon: Icons.chat_rounded,
                        label: state.t('Chat on WhatsApp', 'WhatsApp లో చాట్ చేయండి'),
                        onPressed: () => ApiService.openWhatsApp(
                          state.siteData.settings.whatsappPhone,
                          'Hello KSR Coconuts Support, I need help with the app.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4. SUGGESTIONS & FEEDBACK
              FadeSlideIn(
                delay: const Duration(milliseconds: 160),
                child: NeonBorderCard(
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const KsrBuddySvg(KsrBuddyIcon.info, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              state.t('Suggestions & Feedback', 'సూచనలు & అభిప్రాయం'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          decoration: InputDecoration(
                            labelText: state.t('Feedback Category', 'విభాగం'),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Bug Report', child: Text('Bug Report')),
                            DropdownMenuItem(value: 'Feature Request', child: Text('Feature Request')),
                            DropdownMenuItem(value: 'General Suggestion', child: Text('General Suggestion')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _subjectCtrl,
                          decoration: InputDecoration(
                            labelText: state.t('Subject', 'విషయం'),
                            hintText: state.t('Brief summary', 'సంక్షిప్త వివరణ'),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 3) {
                              return state.t(
                                'Please enter a subject (at least 3 characters).',
                                'కనీసం 3 అక్షరాల విషయం నమోదు చేయండి.',
                              );
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _messageCtrl,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: state.t('Detailed Message', 'వివరణాత్మక సందేశం'),
                            hintText: state.t(
                              'Describe the issue, feature idea, or suggestion...',
                              'సమస్య లేదా సూచనను వివరంగా రాయండి...',
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 10) {
                              return state.t(
                                'Please enter at least 10 characters.',
                                'కనీసం 10 అక్షరాలు నమోదు చేయండి.',
                              );
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickScreenshot,
                                icon: const Icon(Icons.attach_file_rounded, size: 18),
                                label: Text(
                                  _screenshotName == null
                                      ? state.t('Attach Screenshot (Optional)', 'స్క్రీన్‌షాట్ జతచేయండి')
                                      : _screenshotName!,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (_screenshotDataUrl != null) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Remove',
                                onPressed: () => setState(() {
                                  _screenshotDataUrl = null;
                                  _screenshotName = null;
                                }),
                                icon: const Icon(Icons.close_rounded, color: Color(0xFFEF5350)),
                              ),
                            ],
                          ],
                        ),
                        if (_submitError != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC62828).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFEF5350)),
                            ),
                            child: Text(
                              _submitError!,
                              style: const TextStyle(
                                color: Color(0xFFEF5350),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        if (_submittedId != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF35C978).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF35C978)),
                            ),
                            child: Row(
                              children: [
                                const KsrBuddySvg(KsrBuddyIcon.success, size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Thank you! Your feedback was saved (Ref: $_submittedId).',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        NeonActionButton(
                          icon: Icons.send_rounded,
                          loading: _submitting,
                          label: _submitting
                              ? state.t('Submitting...', 'పంపబడుతోంది...')
                              : state.t('Submit Feedback', 'అభిప్రాయం పంపండి'),
                          onPressed: _submitting ? null : _submitFeedback,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 5. DELETE ACCOUNT ENTRY
              FadeSlideIn(
                delay: const Duration(milliseconds: 210),
                child: NeonBorderCard(
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DeleteAccountScreen()),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFC62828).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_forever_rounded,
                          color: Color(0xFFEF5350),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.t('Delete Account', 'ఖాతా తొలగింపు'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                            Text(
                              state.t(
                                'Permanently delete your profile & review data retention policy',
                                'మీ ప్రొఫైల్‌ను శాశ్వతంగా తొలగించండి & డేటా విధానాన్ని చూడండి',
                              ),
                              style: TextStyle(fontSize: 12, color: subColor),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: textColor),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
