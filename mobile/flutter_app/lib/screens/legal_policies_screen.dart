import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class LegalPoliciesScreen extends StatefulWidget {
  final int initialTab;

  const LegalPoliciesScreen({super.key, this.initialTab = 0});

  @override
  State<LegalPoliciesScreen> createState() => _LegalPoliciesScreenState();
}

class _LegalPoliciesScreenState extends State<LegalPoliciesScreen> {
  late int _tab = widget.initialTab.clamp(0, 2);
  late bool _agreed = false;
  bool _synced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_synced) {
      _agreed = AppStateScope.of(context).acceptedPolicies;
      _synced = true;
    }
  }

  static const _forestGreen = Color(0xFF1E5E1A);
  static const _leafTint = Color(0xFFEAF5E2);
  static const _softCream = Color(0xFFF6F9F1);

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tt = Theme.of(context).textTheme;

    final tabs = [
      (Icons.verified_user_rounded, state.t('Privacy Policy', 'గోప్యతా విధానం')),
      (Icons.description_rounded, state.t('Terms &\nConditions', 'నియమ నిబంధనలు')),
      (Icons.local_shipping_rounded, state.t('Delivery &\nRefund Policy', 'డెలివరీ & రీఫండ్')),
    ];

    return Scaffold(
      backgroundColor: _softCream,
      body: Column(
        children: [
          // Top Tropical Header matching mockup
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFC8EBFB), Color(0xFFF2F8EA)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circleNavBtn(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const KsrImage(
                      path: 'assets/images/app_icon.png',
                      width: 68,
                      height: 68,
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                    _circleNavBtn(
                      icon: Icons.home_rounded,
                      onTap: () {
                        Navigator.pop(context);
                        state.setTab(0);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3-Tab Pill Switcher
          Container(
            margin: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFDDE8D4)),
            ),
            child: Row(
              children: List.generate(tabs.length, (i) {
                final active = _tab == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: active ? _forestGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            tabs[i].$1,
                            size: 16,
                            color: active ? Colors.white : _forestGreen,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              tabs[i].$2,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : const Color(0xFF283626),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Policy Card Body
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFD5E6C9), width: 1.5),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: ListView(
                        key: ValueKey(_tab),
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                        children: [
                          _policyHeader(
                            icon: tabs[_tab].$1,
                            title: _tab == 0
                                ? 'Privacy Policy'
                                : _tab == 1
                                    ? 'Terms & Conditions'
                                    : 'Delivery & Refund Policy',
                            subtitle: _tab == 0
                                ? 'Your trust is important to us'
                                : _tab == 1
                                    ? 'Fair & transparent farm-direct terms'
                                    : 'Freshness & timely dispatch guarantee',
                            tt: tt,
                          ),
                          const Divider(height: 22, color: Color(0xFFE5EFE0)),
                          if (_tab == 0)
                            ...(state.siteData.settings.privacyPolicy.trim().isNotEmpty
                                ? [
                                    Text(
                                      state.siteData.settings.privacyPolicy.trim(),
                                      style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFF1F2B1D)),
                                    ),
                                  ]
                                : _privacySections()),
                          if (_tab == 1)
                            ...(state.siteData.settings.termsOfService.trim().isNotEmpty
                                ? [
                                    Text(
                                      state.siteData.settings.termsOfService.trim(),
                                      style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFF1F2B1D)),
                                    ),
                                  ]
                                : _termsSections()),
                          if (_tab == 2)
                            ...(state.siteData.settings.refundPolicy.trim().isNotEmpty
                                ? [
                                    Text(
                                      state.siteData.settings.refundPolicy.trim(),
                                      style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFF1F2B1D)),
                                    ),
                                  ]
                                : _deliveryRefundSections()),
                          const SizedBox(height: 12),
                          // Contact Pill Strip
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: _leafTint,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                InkWell(
                                  onTap: () => ApiService.openWhatsApp(
                                    state.siteData.settings.whatsappPhone,
                                    'Hello KSR Coconuts, I have a question regarding your policies.',
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.email_rounded, size: 16, color: _forestGreen),
                                      const SizedBox(width: 6),
                                      Text(
                                        state.siteData.settings.contactEmail,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                          color: Color(0xFF1F2B1D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () => ApiService.callPhone(state.siteData.settings.contactPhone),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.call_rounded, size: 16, color: _forestGreen),
                                      const SizedBox(width: 6),
                                      Text(
                                        state.siteData.settings.contactPhone,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                          color: Color(0xFF1F2B1D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Agreement Checkbox + Continue Button
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Color(0xFFE7F0E2))),
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _agreed = !_agreed),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _agreed,
                                activeColor: _forestGreen,
                                onChanged: (v) => setState(() => _agreed = v ?? false),
                              ),
                              const Expanded(
                                child: Text(
                                  'I agree to the Privacy Policy, Terms & Conditions and Delivery/Refund Policy',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF283626),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        BouncyTap(
                          onTap: () async {
                            if (!_agreed) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please tick the agreement checkbox to continue.'),
                                ),
                              );
                              return;
                            }
                            await state.setAcceptedPolicies(true);
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: _agreed ? _forestGreen : _forestGreen.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Continue',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                              ],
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
        ],
      ),
    );
  }

  Widget _circleNavBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, color: _forestGreen, size: 20),
      ),
    );
  }

  Widget _policyHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required TextTheme tt,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _forestGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: tt.headlineMedium?.copyWith(
                  color: const Color(0xFF1A2818),
                  fontSize: 20,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _forestGreen,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _leafTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.eco_rounded, size: 15, color: _forestGreen),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: Color(0xFF1B2B19),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bodyText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          height: 1.45,
          color: Color(0xFF2F3B2E),
        ),
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 4, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: _forestGreen, fontWeight: FontWeight.w900)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF2F3B2E)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _privacySections() => [
        _sectionTitle('1. Introduction'),
        _bodyText(
          'KSR Coconuts respects your privacy and is committed to protecting your personal information. This Privacy Policy explains how we collect, use, and safeguard your data when you use our mobile app or website.',
        ),
        _sectionTitle('2. Information We Collect'),
        _bodyText('We may collect the following information:'),
        _bullet('Personal details: Name, Phone Number, Delivery Address'),
        _bullet('Order information: Products, Quantity, UPI UTR Reference'),
        _bullet('Technical data: App preferences, language, and sync status'),
        _sectionTitle('3. How We Use Your Information'),
        _bodyText('We use your information to:'),
        _bullet('Process farm-direct orders and coordinate local delivery'),
        _bullet('Verify UPI payments and send WhatsApp order updates'),
        _bullet('Improve our harvest catalog and app experience'),
        _sectionTitle('4. Data Security'),
        _bodyText(
          'We take appropriate security measures to protect your data from unauthorized access, misuse, or disclosure. We never sell your personal information to third parties.',
        ),
        _sectionTitle('5. Your Rights'),
        _bodyText(
          'You can request to access, update, or delete your personal information or saved order history at any time by contacting us.',
        ),
        _sectionTitle('6. Contact Us'),
        _bodyText('If you have any questions about this Privacy Policy, please contact us:'),
      ];

  List<Widget> _termsSections() => [
        _sectionTitle('1. Acceptance of Terms'),
        _bodyText(
          'By using the KSR Coconuts mobile application, you agree to these Terms & Conditions for retail, subscription, and wholesale coconut orders.',
        ),
        _sectionTitle('2. Pricing & Harvest Availability'),
        _bullet('Daily rates reflect fresh 5:30 AM Ethakota orchard harvest pricing.'),
        _bullet('Wholesale bulk truckloads are quoted based on quantity and destination.'),
        _sectionTitle('3. Payments & Verification'),
        _bullet('UPI payments are made directly to our verified business UPI ID.'),
        _bullet('Please submit a valid 12-digit UTR reference for instant verification.'),
        _sectionTitle('4. Subscription & Bulk Bookings'),
        _bodyText(
          'Morning subscription deliveries can be paused or rescheduled by messaging our WhatsApp farm desk at least 12 hours in advance.',
        ),
      ];

  List<Widget> _deliveryRefundSections() => [
        _sectionTitle('1. Delivery Zones & Timings'),
        _bullet('Ethakota Local (within 5 km): 1–2 Hours (₹2/piece, min 50 pieces; no free delivery)'),
        _bullet('Rajahmundry, Kakinada & Amalapuram: Min 800 pieces, ₹2/piece (order 1 day before)'),
        _bullet('Yanam, Samalkot & West Godavari Cities: Must be ordered 1 day in advance'),
        _bullet('All locations outside the 5 km radius require ordering at least 1 day before delivery'),
        _sectionTitle('2. Freshness & Replacement Guarantee'),
        _bodyText(
          'Because coconuts are natural farm produce, if any tender coconut or cold-pressed oil bottle arrives damaged or spoiled, share a photo on WhatsApp within 6 hours of delivery.',
        ),
        _sectionTitle('3. Refunds & Cancellations'),
        _bullet('Orders cancelled before harvest dispatch are eligible for a 100% refund.'),
        _bullet('Approved refunds are processed via UPI within 24–48 business hours.'),
      ];
}
