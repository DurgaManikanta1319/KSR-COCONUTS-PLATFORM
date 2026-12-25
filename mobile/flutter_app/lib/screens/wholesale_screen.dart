import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/otp_guard_sheet.dart';
import '../widgets/shared_widgets.dart';

class WholesaleScreen extends StatefulWidget {
  const WholesaleScreen({super.key});

  @override
  State<WholesaleScreen> createState() => _WholesaleScreenState();
}

class _WholesaleScreenState extends State<WholesaleScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '500');
  final _notesCtrl = TextEditingController();
  String _selectedType = 'Fresh Tender Coconuts';
  int _selectedPackage = 0;
  bool _submitting = false;
  bool _prefilled = false;

  static const _quickQuantities = ['500', '1000', '2500', '5000', '10000'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      final state = AppStateScope.of(context);
      if (state.customerName.isNotEmpty) _nameCtrl.text = state.customerName;
      if (state.customerPhone.isNotEmpty) _phoneCtrl.text = state.customerPhone;
      _prefilled = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final bulkTypes = [
      'Fresh Tender Coconuts',
      'Mature Pooja Coconuts',
      'Milling Copra (kg)',
      'Cold-Pressed Oil (Litres)',
      'Palm Leaves & Decor',
    ];

    final eventPackages = [
      (
        icon: Icons.celebration_rounded,
        title: state.t('Weddings & Poojas', 'వివాహాలు & పూజలు'),
        sub: state.t('500+ Tender & Pooja', '500+ బొండాలు & పూజ'),
        type: 'Mature Pooja Coconuts',
        qty: '500',
      ),
      (
        icon: Icons.temple_hindu_rounded,
        title: state.t('Temples & Festivals', 'ఆలయాలు & పండుగలు'),
        sub: state.t('1,000+ Bulk Supply', '1,000+ బల్క్ సరఫరా'),
        type: 'Mature Pooja Coconuts',
        qty: '1000',
      ),
      (
        icon: Icons.local_drink_rounded,
        title: state.t('Juice Bars & Cafes', 'జ్యూస్ బార్లు & కేఫ్‌లు'),
        sub: state.t('Daily Fresh Harvest', 'రోజువారీ తాజా పంట'),
        type: 'Fresh Tender Coconuts',
        qty: '500',
      ),
      (
        icon: Icons.local_shipping_rounded,
        title: state.t('Oil Mills & Copra', 'ఆయిల్ మిల్లులు & కురిడీ'),
        sub: state.t('2,500+ kg / Load', '2,500+ కిలోలు / లోడ్'),
        type: 'Milling Copra (kg)',
        qty: '2500',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: state.t('Back', 'వెనుకకు'),
          onPressed: () => state.goBackOrHome(),
        ),
        title: Text(
          state.t('Wholesale & Events', 'హోల్‌సేల్ & శుభకార్యాలు'),
          style: tt.headlineMedium,
        ),
      ),
      body: Particles(
        type: ParticleType.leaves,
        count: 12,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // 1. Neon-bordered Hero Banner
            FadeSlideIn(
              delay: const Duration(milliseconds: 40),
              child: NeonBorderCard(
                active: true,
                borderRadius: 24,
                child: SizedBox(
                  height: 175,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const KsrImage(path: 'assets/images/wholesale_basket_new.png'),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.black.withValues(alpha: 0.82),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF143D2B).withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFA7F45D).withValues(alpha: 0.7),
                                ),
                              ),
                              child: Text(
                                state.t('B2B & EVENTS SUPPLY', 'B2B & శుభకార్యాల సరఫరా'),
                                style: const TextStyle(
                                  color: Color(0xFFA7F45D),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.t('500 to 10,000+ Nuts', '500 నుండి 10,000+ కాయలు'),
                              style: tt.titleLarge?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.t(
                                'Direct truckloads for weddings, temples, juice bars & oil mills.',
                                'వివాహాలు, ఆలయాలు, జ్యూస్ సెంటర్లు మరియు ఆయిల్ మిల్లులకు నేరుగా సరఫరా.',
                              ),
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 2. Interactive Event & Bulk Packages Grid
            FadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.t('Select Event or Supply Type', 'సందర్భం లేదా సరఫరా ఎంచుకోండి'),
                    style: tt.titleLarge?.copyWith(fontSize: 16),
                  ),
                  Text(
                    state.t('Tap to prefill', 'నొక్కి ఎంచుకోండి'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: eventPackages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.65,
              ),
              itemBuilder: (context, index) {
                final pkg = eventPackages[index];
                final isSelected = _selectedPackage == index;
                return NeonBorderCard(
                  active: isSelected,
                  borderRadius: 18,
                  padding: const EdgeInsets.all(12),
                  onTap: () {
                    setState(() {
                      _selectedPackage = index;
                      _selectedType = pkg.type;
                      _qtyCtrl.text = pkg.qty;
                    });
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: (isSelected
                                      ? const Color(0xFF2D8A56)
                                      : cs.primary)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              pkg.icon,
                              size: 17,
                              color: isSelected
                                  ? const Color(0xFF42B877)
                                  : cs.primary,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: Color(0xFF42B877),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pkg.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pkg.sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.68),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // 3. Neon-bordered Quote Request Form
            FadeSlideIn(
              delay: const Duration(milliseconds: 140),
              child: NeonBorderCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.request_quote_rounded, color: cs.primary, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.t('Request Bulk Quote', 'బల్క్ కొటేషన్ అడగండి'),
                            style: tt.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: state.t('Product Category', 'ఉత్పత్తి రకం'),
                      ),
                      items: bulkTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Quick Quantity Selector Pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _quickQuantities.map((q) {
                          final selected = _qtyCtrl.text.trim() == q;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: PressScale(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => setState(() => _qtyCtrl.text = q),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF143D2B)
                                        : cs.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFFA7F45D)
                                          : cs.outline,
                                    ),
                                  ),
                                  child: Text(
                                    '$q+',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? const Color(0xFFA7F45D)
                                          : cs.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: state.t('Estimated Quantity (pieces / kg)', 'అంచనా పరిమాణం'),
                        prefixIcon: const Icon(Icons.numbers_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: state.t('Your Name / Business', 'మీ పేరు / వ్యాపారం'),
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: state.t('Phone / WhatsApp Number', 'ఫోన్ నంబర్'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: state.t('Delivery City & Event Date', 'డెలివరీ నగరం & తేదీ'),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 18),
                    NeonActionButton(
                      loading: _submitting,
                      icon: Icons.send_rounded,
                      label: _submitting
                          ? state.t('Sending...', 'పంపుతోంది...')
                          : state.t('Submit & Chat on WhatsApp', 'సమర్పించండి & వాట్సాప్ చేయండి'),
                      onPressed: _submitting
                          ? null
                          : () async {
                              if (_nameCtrl.text.trim().isEmpty ||
                                  _phoneCtrl.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      state.t(
                                        'Please enter your name and phone',
                                        'దయచేసి పేరు మరియు ఫోన్ నమోదు చేయండి',
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }
                              final otpOk = await ensureOtpVerifiedForAction(
                                context,
                                actionTitle: state.t(
                                  'Verify SIM OTP for Bulk Order',
                                  'బల్క్ ఆర్డర్ కోసం SIM OTP ధృవీకరించండి',
                                ),
                              );
                              if (!otpOk || !mounted) return;
                              setState(() => _submitting = true);
                              await state.saveCustomerProfile(
                                name: _nameCtrl.text,
                                phone: _phoneCtrl.text,
                              );
                              await state.api.submitInquiry(
                                section: 'wholesale',
                                productName: _selectedType,
                                customerName: _nameCtrl.text.trim(),
                                phone: _phoneCtrl.text.trim(),
                                quantity: _qtyCtrl.text.trim(),
                                message: _notesCtrl.text.trim(),
                              );
                              if (mounted) setState(() => _submitting = false);

                              final waMsg =
                                  '${state.siteData.settings.whatsappGreeting}\n'
                                  '🚛 *WHOLESALE QUOTE REQUEST*\n\n'
                                  '• *Product:* $_selectedType\n'
                                  '• *Quantity:* ${_qtyCtrl.text.trim()}\n'
                                  '• *Name:* ${_nameCtrl.text.trim()}\n'
                                  '• *Phone:* ${_phoneCtrl.text.trim()}\n'
                                  '• *Notes:* ${_notesCtrl.text.trim()}';
                              await ApiService.openWhatsApp(
                                state.siteData.settings.whatsappPhone,
                                waMsg,
                              );
                            },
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
