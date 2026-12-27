import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/app_update_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';
import 'app_info_screen.dart';
import 'delete_account_screen.dart';
import 'help_center_screen.dart';
import 'legal_policies_screen.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _refCtrl = TextEditingController();
  bool _claimingRef = false;
  String? _refMsg;
  bool _refOk = false;

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _claimReferral() async {
    final code = _refCtrl.text.trim().toUpperCase();
    if (code.length < 4) {
      setState(() {
        _refOk = false;
        _refMsg = 'Please enter a valid referral code.';
      });
      return;
    }
    setState(() {
      _claimingRef = true;
      _refMsg = null;
    });
    final state = AppStateScope.of(context);
    final res = await state.claimReferralCode(code);
    if (!mounted) return;
    if (res.ok) {
      SoundService.celebration();
      _refCtrl.clear();
      setState(() {
        _claimingRef = false;
        _refOk = true;
        _refMsg = 'Yay! +${res.bonus} Buddy Coins added to your wallet!';
      });
    } else {
      SoundService.error();
      setState(() {
        _claimingRef = false;
        _refOk = false;
        _refMsg = res.error ?? 'Could not apply code.';
      });
    }
  }

  Future<void> _openPlayStoreReview() async {
    final marketUri = Uri.parse('market://details?id=ksrcoconuts.online');
    final webUri = Uri.parse('https://play.google.com/store/apps/details?id=ksrcoconuts.online');
    if (await canLaunchUrl(marketUri)) {
      await launchUrl(marketUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final state = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Sign Out', 'లాగ్ అవుట్')),
        content: Text(
          state.t(
            'Are you sure you want to sign out of KSR Coconuts?',
            'మీరు KSR Coconuts నుండి లాగ్ అవుట్ అవ్వాలనుకుంటున్నారా?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('Cancel', 'రద్దు')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.t('Sign Out', 'లాగ్ అవుట్')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await state.logout();
      if (context.mounted) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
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
        title: Text(state.t('Buddy Settings', 'బడ్డీ సెట్టింగ్స్')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Buddy Header Card
              FadeSlideIn(
                child: NeonBorderCard(
                  active: true,
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const KsrBuddyAvatar(
                        role: KsrBuddyRole.ai,
                        mood: KsrBuddyMood.happy,
                        size: 62,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.customerName.isNotEmpty
                                  ? state.customerName
                                  : state.t('KSR Buddy Member', 'KSR బడ్డీ సభ్యులు'),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.customerPhone.isNotEmpty
                                  ? state.customerPhone
                                  : state.t('Guest Mode', 'గెస్ట్ మోడ్'),
                              style: TextStyle(
                                fontSize: 12.5,
                                color: subColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const KsrBuddySvg(KsrBuddyIcon.settings, size: 28),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Featured Shimmering Buddy App Tour Guide Card
              KsrBuddyGuideCard(
                role: KsrBuddyRole.discover,
                mood: KsrBuddyMood.wave,
                message: state.t(
                  'Take the 5-step Buddy App Tour: Discover, Market, Bag & Coins, Bulk Events, Farm & Help Center!',
                  '5-దశల బడ్డీ యాప్ టూర్ చూడండి: హోమ్, మార్కెట్, బ్యాగ్ & నాణేలు, బల్క్, తోట & హెల్ప్ సెంటర్!',
                ),
                actionLabel: state.t('Start Tour', 'టూర్ చూడండి'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OnboardingScreen(
                      onComplete: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Featured Buddy Help Center Entry
              FadeSlideIn(
                delay: const Duration(milliseconds: 50),
                child: NeonBorderCard(
                  active: true,
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
                  ),
                  child: Row(
                    children: [
                      const KsrBuddySvg(KsrBuddyIcon.chat, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.t('Buddy Help Center', 'బడ్డీ సహాయ కేంద్రం'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                              ),
                            ),
                            Text(
                              state.t(
                                'Developer contact, WhatsApp support, feedback & account deletion',
                                'డెవలపర్ సంప్రదింపు, WhatsApp సహాయం, అభిప్రాయం & ఖాతా తొలగింపు',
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
              const SizedBox(height: 14),

              // Buddy Coconut Coins & WhatsApp Referral Rewards
              FadeSlideIn(
                delay: const Duration(milliseconds: 80),
                child: NeonBorderCard(
                  backgroundColor: cardBg,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const KsrBuddySvg(KsrBuddyIcon.coconut, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.t('Buddy Coconut Coins', 'బడ్డీ కొబ్బరి నాణేలు'),
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    color: textColor,
                                  ),
                                ),
                                Text(
                                  state.t(
                                    '1 Coin = ₹1 instant discount at checkout',
                                    '1 నాణెం = చెక్అవుట్‌లో ₹1 తగ్గింపు',
                                  ),
                                  style: TextStyle(fontSize: 11.5, color: subColor),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF35C978).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF35C978)),
                            ),
                            child: Text(
                              '🪙 ${state.coinsBalance}',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: textColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (state.referralCode.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF052B1B) : const Color(0xFFF3F9E9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF35C978).withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${state.t('Your Code', 'మీ కోడ్')}: ${state.referralCode}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copy code',
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: state.referralCode));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Copied ${state.referralCode}')),
                                  );
                                },
                                icon: Icon(Icons.copy_rounded, size: 18, color: textColor),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF35C978),
                              foregroundColor: const Color(0xFF073B25),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => ApiService.openWhatsApp(
                              '',
                              '🥥🌴 Try *KSR Coconuts™* for 5:30 AM farm-fresh coconuts! Use my referral code *${state.referralCode}* in Buddy Settings and we both get *25 Buddy Coins (₹25)*! Download: https://play.google.com/store/apps/details?id=ksrcoconuts.online',
                            ),
                            icon: const KsrBuddySvg(KsrBuddyIcon.share, size: 18),
                            label: Text(
                              state.t(
                                'Invite Friends on WhatsApp (+25 Coins)',
                                'WhatsApp లో ఆహ్వానించండి (+25 నాణేలు)',
                              ),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                      if (state.referredBy.isEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _refCtrl,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: state.t('Have a referral code?', 'రెఫరల్ కోడ్ ఉందా?'),
                                  hintText: 'KSR1234AB',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _claimingRef ? null : _claimReferral,
                              child: Text(_claimingRef ? '...' : state.t('Apply', 'వర్తించు')),
                            ),
                          ],
                        ),
                        if (_refMsg != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _refMsg!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _refOk ? const Color(0xFF35C978) : const Color(0xFFEF5350),
                            ),
                          ),
                        ],
                      ] else ...[
                        const SizedBox(height: 8),
                        Text(
                          '${state.t('Referred by', 'రెఫర్ చేసిన కోడ్')}: ${state.referredBy}',
                          style: TextStyle(fontSize: 12, color: subColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Theme & Language
              NeonBorderCard(
                backgroundColor: cardBg,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: const Color(0xFF35C978),
                      ),
                      title: Text(
                        state.t('Dark Palm Theme', 'డార్క్ పామ్ థీమ్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        isDark
                            ? state.t('Palm Forest + Neon Yellow active', 'డార్క్ మోడ్ యాక్టివ్')
                            : state.t('Coconut Cream + Mint active', 'లైట్ మోడ్ యాక్టివ్'),
                        style: TextStyle(color: subColor, fontSize: 12),
                      ),
                      value: isDark,
                      onChanged: (_) => state.toggleTheme(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.translate_rounded, color: Color(0xFF35C978)),
                      title: Text(
                        state.t('App Language', 'యాప్ భాష', 'ऐप की भाषा'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        switch (state.language) {
                          'te' => 'తెలుగు (Telugu)',
                          'hi' => 'हिंदी (Hindi)',
                          _ => 'English',
                        },
                        style: TextStyle(color: subColor, fontSize: 12),
                      ),
                      trailing: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: state.language,
                          dropdownColor: cardBg,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'en', child: Text('English')),
                            DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
                            DropdownMenuItem(value: 'hi', child: Text('हिंदी')),
                          ],
                          onChanged: (v) {
                            if (v != null) state.setLanguage(v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Sound, Voice & Notifications
              NeonBorderCard(
                backgroundColor: cardBg,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.volume_up_rounded, color: Color(0xFF35C978)),
                      title: Text(
                        state.t('Buddy Tap & Sound Effects', 'బడ్డీ ట్యాప్ & సౌండ్ ఎఫెక్ట్స్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.soundEffectsEnabled,
                      onChanged: (_) => state.toggleSoundEffects(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.record_voice_over_rounded, color: Color(0xFF35C978)),
                      title: Text(
                        state.t('Buddy Voice & Greetings', 'బడ్డీ వాయిస్ & శుభాకాంక్షలు'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.buddyVoiceEnabled,
                      onChanged: (_) => state.toggleBuddyVoice(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const KsrBuddySvg(KsrBuddyIcon.notification, size: 22),
                      title: Text(
                        state.t('Harvest Stock Alerts', 'పంట స్టాక్ అలర్ట్స్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.notifyHarvest,
                      onChanged: (v) => state.setNotificationPref('harvest', v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const KsrBuddySvg(KsrBuddyIcon.coconut, size: 22),
                      title: Text(
                        state.t('Offers & Price Drops', 'ఆఫర్లు & ధరల మార్పులు'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.notifyOffers,
                      onChanged: (v) => state.setNotificationPref('offers', v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const KsrBuddySvg(KsrBuddyIcon.delivery, size: 22),
                      title: Text(
                        state.t('Order & Delivery Updates', 'ఆర్డర్ & డెలివరీ అప్‌డేట్స్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.notifyOrders,
                      onChanged: (v) => state.setNotificationPref('orders', v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Privacy, Security, App Info & Legal
              NeonBorderCard(
                backgroundColor: cardBg,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const KsrBuddySvg(KsrBuddyIcon.shield, size: 22),
                      title: Text(
                        state.t('Biometric / Fingerprint Lock', 'బయోమెట్రిక్ / ఫింగర్‌ప్రింట్ లాక్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      value: state.biometricEnabled,
                      onChanged: state.setBiometricEnabled,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const KsrBuddySvg(KsrBuddyIcon.buddy, size: 22),
                      title: Text(
                        state.t('Replay Buddy App Tour', 'బడ్డీ యాప్ టూర్ మళ్లీ చూడండి'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: textColor),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OnboardingScreen(
                            onComplete: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const KsrBuddySvg(KsrBuddyIcon.info, size: 22),
                      title: Text(
                        state.t('App Info & Version', 'యాప్ సమాచారం & వెర్షన్'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        'v${AppUpdateService.installedVersion}',
                        style: TextStyle(color: subColor, fontSize: 12),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: textColor),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AppInfoScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const KsrBuddySvg(KsrBuddyIcon.receipt, size: 22),
                      title: Text(
                        state.t('Terms & Privacy Policy', 'నిబంధనలు & గోప్యతా విధానం'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: textColor),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LegalPoliciesScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const KsrBuddySvg(KsrBuddyIcon.heart, size: 22),
                      title: Text(
                        state.t('Rate KSR Coconuts on Play Store', 'Play Store లో రేట్ చేయండి'),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: textColor),
                      onTap: _openPlayStoreReview,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.delete_forever_rounded, color: Color(0xFFEF5350)),
                      title: Text(
                        state.t('Delete Account', 'ఖాతా తొలగింపు'),
                        style: const TextStyle(
                          color: Color(0xFFEF5350),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFEF5350)),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DeleteAccountScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isLoggedIn) ...[
                const SizedBox(height: 18),
                NeonActionButton(
                  icon: Icons.logout_rounded,
                  label: state.t('Sign Out', 'లాగ్ అవుట్'),
                  onPressed: () => _confirmLogout(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
