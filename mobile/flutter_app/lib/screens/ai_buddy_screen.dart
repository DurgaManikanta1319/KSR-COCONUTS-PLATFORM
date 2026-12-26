import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';
import 'subscription_screen.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.actionLabel,
    this.onAction,
  });
}

class AiBuddyScreen extends StatefulWidget {
  const AiBuddyScreen({super.key});

  @override
  State<AiBuddyScreen> createState() => _AiBuddyScreenState();
}

class _AiBuddyScreenState extends State<AiBuddyScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final state = AppStateScope.of(context);
      final name = state.customerName.isNotEmpty ? ', ${state.customerName}' : '';
      _messages.add(
        _ChatMessage(
          isUser: false,
          text: state.t(
            'Hi$name! 👋 I am your KSR Coconut AI Buddy.\nAsk me about today\'s fresh coconut prices, delivery zones, bulk/wedding orders, or morning subscriptions!',
            'నమస్కారం$name! 👋 నేను మీ KSR కోకోనట్ AI బడ్డీని.\nనేటి తాజా కొబ్బరి ధరలు, డెలివరీ ప్రాంతాలు, బల్క్ ఆర్డర్లు లేదా ఉదయం సబ్‌స్క్రిప్షన్ గురించి అడగండి!',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _handleQuery(String raw) {
    final q = raw.trim();
    if (q.isEmpty) return;
    SoundService.tap();
    final state = AppStateScope.of(context);
    final data = state.siteData;
    final lower = q.toLowerCase();

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: q));
    });
    _inputCtrl.clear();

    late _ChatMessage reply;

    if (lower.contains('price') ||
        lower.contains('rate') ||
        lower.contains('stock') ||
        lower.contains('tender') ||
        lower.contains('oil') ||
        lower.contains('copra') ||
        lower.contains('ధర')) {
      final lines = data.products
          .take(5)
          .map((p) => '• ${p.title.of(state.language)}: ${p.price} (${p.stock ? 'In Stock' : 'Out of Stock'})')
          .join('\n');
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          '🌴 Today\'s Farm-Direct Rates:\n$lines',
          '🌴 నేటి తాజా తోట ధరలు:\n$lines',
        ),
        actionLabel: state.t('Open Farm Market', 'మార్కెట్ చూడండి'),
        onAction: () {
          Navigator.pop(context);
          state.setTab(1);
        },
      );
    } else if (lower.contains('deliver') ||
        lower.contains('zone') ||
        lower.contains('rajahmundry') ||
        lower.contains('kakinada') ||
        lower.contains('amalapuram') ||
        lower.contains('yanam') ||
        lower.contains('ethakota') ||
        lower.contains('డెలివరీ')) {
      final zones = data.deliveryZones.where((z) => z.showInApp).map((z) {
        final minQ = state.minQtyForDeliveryZone(z.key, zone: z);
        final perPc = state.perPieceChargeForDeliveryZone(z.key, zone: z);
        final req = state.orderRequirementForDeliveryZone(z.key, zone: z);
        return '• ${z.name.of(state.language)}: Min $minQ pcs • ₹$perPc/pc • $req';
      }).join('\n');
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          '🚚 Delivery Zones & Charges:\n$zones',
          '🚚 డెలివరీ ప్రాంతాలు & ఛార్జీలు:\n$zones',
        ),
        actionLabel: state.t('View Farm & Delivery Info', 'డెలివరీ వివరాలు'),
        onAction: () {
          Navigator.pop(context);
          state.setTab(4);
        },
      );
    } else if (lower.contains('bulk') ||
        lower.contains('wedding') ||
        lower.contains('temple') ||
        lower.contains('wholesale') ||
        lower.contains('బల్క్')) {
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          '🚛 We supply 500 to 10,000+ coconuts directly for weddings, temples, juice bars & oil mills across East & West Godavari.',
          '🚛 వివాహాలు, ఆలయాలు, జ్యూస్ బార్లు & ఆయిల్ మిల్లులకు 500 నుండి 10,000+ కాయలు నేరుగా సరఫరా చేస్తాము.',
        ),
        actionLabel: state.t('Request Bulk Quote', 'బల్క్ కొటేషన్ అడగండి'),
        onAction: () {
          Navigator.pop(context);
          state.setTab(3);
        },
      );
    } else if (lower.contains('sub') ||
        lower.contains('morning') ||
        lower.contains('6 am') ||
        lower.contains('5:30') ||
        lower.contains('సబ్')) {
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          '🌅 Daily Morning Subscription delivers fresh tender coconuts at 6:00 AM every day — save up to 10%!',
          '🌅 రోజువారీ ఉదయం సబ్‌స్క్రిప్షన్ ద్వారా ప్రతిరోజూ ఉదయం 6 గంటలకు తాజా బొండాలు — 10% వరకు ఆదా!',
        ),
        actionLabel: state.t('Open Morning Plans', 'ఉదయం ప్లాన్లు చూడండి'),
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
        ),
      );
    } else if (lower.contains('whatsapp') ||
        lower.contains('call') ||
        lower.contains('contact') ||
        lower.contains('help') ||
        lower.contains('వాట్సాప్')) {
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          '💬 You can reach KSR Coconuts™ Farm Desk directly on WhatsApp (+${data.settings.whatsappPhone}) from 6 AM to 8 PM daily.',
          '💬 ప్రతిరోజూ ఉదయం 6 నుండి రాత్రి 8 వరకు వాట్సాప్ (+${data.settings.whatsappPhone}) ద్వారా సంప్రదించవచ్చు.',
        ),
        actionLabel: state.t('Chat on WhatsApp', 'వాట్సాప్‌లో మాట్లాడండి'),
        onAction: () => ApiService.openWhatsApp(
          data.settings.whatsappPhone,
          '${data.settings.whatsappGreeting}\nHi KSR Coconuts! I need help with an order.',
        ),
      );
    } else {
      reply = _ChatMessage(
        isUser: false,
        text: state.t(
          'Here\'s what I can help you with right now:\n• Fresh coconut prices & stock\n• Delivery zones (Ethakota, Rajahmundry, Kakinada, Amalapuram, Yanam)\n• Bulk & Wedding quotes\n• Daily Morning Subscriptions\n\nOr tap below to chat directly with our farm team on WhatsApp!',
          'నేను మీకు ఈ విషయాల్లో సహాయం చేయగలను:\n• తాజా కొబ్బరి ధరలు & స్టాక్\n• డెలివరీ ప్రాంతాలు & ఛార్జీలు\n• బల్క్ & వివాహ ఆర్డర్లు\n• ఉదయం సబ్‌స్క్రిప్షన్లు',
        ),
        actionLabel: state.t('Chat on WhatsApp', 'వాట్సాప్‌లో మాట్లాడండి'),
        onAction: () => ApiService.openWhatsApp(
          data.settings.whatsappPhone,
          '${data.settings.whatsappGreeting}\n$q',
        ),
      );
    }

    setState(() {
      _messages.add(reply);
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final scaffoldBg = isDark ? const Color(0xFF061A0D) : const Color(0xFFEAFBF0);
    final cardBg = isDark ? const Color(0xFF0F2D19) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);

    final quickPrompts = [
      state.t("Today's Coconut Prices", 'నేటి కొబ్బరి ధరలు'),
      state.t('Delivery Zones & Charges', 'డెలివరీ ప్రాంతాలు'),
      state.t('Bulk / Wedding Order', 'బల్క్ / వివాహ ఆర్డర్'),
      state.t('Morning Subscription', 'ఉదయం సబ్‌స్క్రిప్షన్'),
      state.t('Chat on WhatsApp', 'వాట్సాప్‌లో మాట్లాడండి'),
    ];

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF091F11) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: headingColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/coconut_buddy.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(Icons.eco_rounded, color: accentGreen),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.t('KSR AI Buddy', 'KSR AI బడ్డీ'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: headingColor,
                    ),
                  ),
                  Text(
                    state.t('Smart Coconut Assistant', 'మీ స్మార్ట్ కొబ్బరి సహాయకుడు'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accentGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF061A0D), Color(0xFF0B2916), Color(0xFF05130A)]
                : const [Color(0xFFECFAEF), Color(0xFFD5F5DD), Color(0xFFEAFBF0)],
          ),
        ),
        child: Column(
          children: [
            // Quick Prompt Chips
            Container(
              height: 46,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: quickPrompts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final label = quickPrompts[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _handleQuery(label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: cardBorder, width: 1.4),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: headingColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Chat Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
                  final m = _messages[i];
                  return FadeSlideIn(
                    duration: const Duration(milliseconds: 240),
                    offsetY: 10,
                    child: Align(
                      alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                        ),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          gradient: m.isUser
                              ? const LinearGradient(
                                  colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                )
                              : null,
                          color: m.isUser ? null : cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: m.isUser ? const Color(0xFF81C784) : cardBorder,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.text,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.4,
                                fontWeight: m.isUser ? FontWeight.w700 : FontWeight.w700,
                                color: m.isUser ? Colors.white : headingColor,
                              ),
                            ),
                            if (m.actionLabel != null && m.onAction != null) ...[
                              const SizedBox(height: 10),
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: m.onAction,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        m.actionLabel!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Input Bar
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF091F11) : Colors.white,
                  border: Border(top: BorderSide(color: cardBorder, width: 1.2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        onSubmitted: _handleQuery,
                        style: TextStyle(color: headingColor, fontWeight: FontWeight.w700, fontSize: 13.5),
                        decoration: InputDecoration(
                          hintText: state.t(
                            'Ask about prices, delivery, bulk...',
                            'ధరలు, డెలివరీ, బల్క్ గురించి అడగండి...',
                          ),
                          hintStyle: TextStyle(color: subtextColor.withValues(alpha: 0.75), fontSize: 13),
                          isDense: true,
                          filled: true,
                          fillColor: isDark ? const Color(0xFF0F2D19) : const Color(0xFFF3FAF4),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: cardBorder, width: 1.3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _handleQuery(_inputCtrl.text),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
