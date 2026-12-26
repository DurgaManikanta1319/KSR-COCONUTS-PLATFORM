import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/otp_guard_sheet.dart';
import '../widgets/shared_widgets.dart';

class WholesaleScreen extends StatefulWidget {
  const WholesaleScreen({super.key});

  @override
  State<WholesaleScreen> createState() => _WholesaleScreenState();
}

class _WholesaleScreenState extends State<WholesaleScreen> {
  final _scrollCtrl = ScrollController();
  final _formKey = GlobalKey();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '500');
  final _notesCtrl = TextEditingController();
  String _selectedType = 'Fresh Tender Coconuts';
  String _selectedCity = 'Ethakota, AP';
  DateTime? _eventDate;
  int _selectedPackage = 0;
  bool _submitting = false;
  bool _prefilled = false;

  static const _quickQuantities = ['500', '1000', '2500', '5000', '10000'];
  static const _cities = [
    'Ethakota, AP',
    'Rajahmundry, AP',
    'Kakinada, AP',
    'Amalapuram, AP',
    'Yanam',
    'West Godavari / Other',
  ];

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
    _scrollCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _scrollToForm() {
    final ctx = _formKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _pickEventDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _eventDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final scaffoldBg = isDark ? const Color(0xFF071A0E) : const Color(0xFFE8FAED);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.97);
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final fieldFill = isDark ? const Color(0xFF0A2112) : const Color(0xFFF3FAF4);
    final fieldBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);
    final shadowColor = isDark
        ? const Color(0xFF00E676).withValues(alpha: 0.22)
        : const Color(0xFF00C853).withValues(alpha: 0.18);
    final heroPath = state.siteData.settings.heroImage.isNotEmpty
        ? state.siteData.settings.heroImage
        : 'assets/images/farm_orchard.png';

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
        img: '',
      ),
      (
        icon: Icons.temple_hindu_rounded,
        title: state.t('Temples & Festivals', 'ఆలయాలు & పండుగలు'),
        sub: state.t('1,000+ Bulk Supply', '1,000+ బల్క్ సరఫరా'),
        type: 'Mature Pooja Coconuts',
        qty: '1000',
        img: 'assets/images/mature_coconut.png',
      ),
      (
        icon: Icons.local_drink_rounded,
        title: state.t('Juice Bars & Cafes', 'జ్యూస్ బార్లు & కేఫ్‌లు'),
        sub: state.t('Daily Fresh Harvest', 'రోజువారీ తాజా పంట'),
        type: 'Fresh Tender Coconuts',
        qty: '500',
        img: '',
      ),
      (
        icon: Icons.factory_rounded,
        title: state.t('Oil Mills & Copra', 'ఆయిల్ మిల్లులు & కురిడీ'),
        sub: state.t('2,500+ kg / Load', '2,500+ కిలోలు / లోడ్'),
        type: 'Milling Copra (kg)',
        qty: '2500',
        img: 'assets/images/dry_copra.png',
      ),
    ];

    final formattedDate = _eventDate == null
        ? state.t('Select Date', 'తేదీ ఎంచుకోండి')
        : '${_eventDate!.day.toString().padLeft(2, '0')}/${_eventDate!.month.toString().padLeft(2, '0')}/${_eventDate!.year}';

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF061A0D),
                          Color(0xFF0B2916),
                          Color(0xFF05130A),
                        ]
                      : const [
                          Color(0xFFECFAEF),
                          Color(0xFFD5F5DD),
                          Color(0xFFEAFBF0),
                        ],
                ),
              ),
            ),
          ),
          Particles(
            type: ParticleType.leaves,
            count: 10,
            child: SafeArea(
              bottom: false,
              child: ListView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 108),
                children: [
                  // Header
                  Row(
                    children: [
                      Tooltip(
                        message: state.t('Back', 'వెనుకకు'),
                        child: InkWell(
                          onTap: () => state.goBackOrHome(),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: cardBg,
                              shape: BoxShape.circle,
                              border: Border.all(color: cardBorder),
                            ),
                            child: Icon(Icons.arrow_back_rounded, color: headingColor, size: 19),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KSR',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            'COCONUTS™',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              color: subtextColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const SizedBox(width: 38),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.local_shipping_rounded, color: accentGreen, size: 22),
                      const SizedBox(width: 7),
                      Text(
                        state.t('Wholesale & Events', 'హోల్‌సేల్ & శుభకార్యాలు'),
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: headingColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.t(
                      'Bulk Supply for Weddings, Temples, Businesses & More',
                      'వివాహాలు, ఆలయాలు, వ్యాపారాలు & మరిన్నింటికి బల్క్ సరఫరా',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: subtextColor,
                    ),
                  ),
                  const SizedBox(height: 12),

                  KsrBuddyGuideCard(
                    role: KsrBuddyRole.bulk,
                    mood: KsrBuddyMood.wave,
                    message: state.t(
                      'Planning a wedding, temple event, or mill order? Tap any package below to prefill! 🚛🥥',
                      'వివాహం, ఆలయ ఉత్సవం లేదా మిల్లు ఆర్డర్ కోసం క్రింది ప్యాకేజీని ఎంచుకోండి! 🚛🥥',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. Hero Banner Card
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 40),
                    child: Container(
                      height: 176,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: cardBorder, width: 1.5),
                        boxShadow: [
                          BoxShadow(color: shadowColor, blurRadius: 16, offset: const Offset(0, 6)),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            right: 14,
                            top: 18,
                            bottom: 18,
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/coconut_buddy.png',
                                width: 132,
                                height: 132,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                stops: const [0.0, 0.56, 1.0],
                                colors: isDark
                                    ? [
                                        const Color(0xFF0A2414).withValues(alpha: 0.96),
                                        const Color(0xFF0E301B).withValues(alpha: 0.88),
                                        const Color(0xFF0E301B).withValues(alpha: 0.18),
                                      ]
                                    : [
                                        const Color(0xFFEAF9EC).withValues(alpha: 0.97),
                                        const Color(0xFFD6F5DA).withValues(alpha: 0.88),
                                        Colors.white.withValues(alpha: 0.10),
                                      ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 140, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF154B1B),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.storefront_rounded, color: Color(0xFFFDE047), size: 12),
                                      const SizedBox(width: 5),
                                      Text(
                                        state.t('B2B & EVENT SUPPLY', 'B2B & శుభకార్యాలు'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  state.t('500 to 10,000+\nCoconuts', '500 నుండి 10,000+\nకొబ్బరి కాయలు'),
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: headingColor,
                                    height: 1.08,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.t(
                                    'Direct truckloads for weddings, temples, juice bars & oil mills.',
                                    'వివాహాలు, ఆలయాలు & ఆయిల్ మిల్లులకు నేరుగా లోడ్లు.',
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: _scrollToForm,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                                          state.t('Request Bulk Quote', 'కొటేషన్ అడగండి'),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 13),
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
                  const SizedBox(height: 16),

                  // 2. Select Event or Supply Type (2x2)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 90),
                    child: Row(
                      children: [
                        Icon(Icons.grid_view_rounded, color: accentGreen, size: 19),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            state.t('Select Event or Supply Type', 'సందర్భం లేదా సరఫరా ఎంచుకోండి'),
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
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
                      childAspectRatio: 1.55,
                    ),
                    itemBuilder: (context, index) {
                      final pkg = eventPackages[index];
                      final isSelected = _selectedPackage == index;
                      return BouncyTap(
                        onTap: () {
                          setState(() {
                            _selectedPackage = index;
                            _selectedType = pkg.type;
                            _qtyCtrl.text = pkg.qty;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark ? const Color(0xFF143C22) : const Color(0xFFE7F9E6))
                                : cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF2E9E40) : cardBorder,
                              width: isSelected ? 2 : 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 4)),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/coconut_buddy.png',
                                    width: 24,
                                    height: 24,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(11, 10, 36, 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF1B7A2B)
                                            : (isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9)),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        pkg.icon,
                                        size: 16,
                                        color: isSelected ? Colors.white : accentGreen,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      pkg.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      pkg.sub,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: subtextColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: Color(0xFF1B7A2B),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // 3. Request Bulk Quote Form Card
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: Container(
                      key: _formKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: cardBorder, width: 1.4),
                        boxShadow: [
                          BoxShadow(color: shadowColor, blurRadius: 14, offset: const Offset(0, 5)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.description_rounded, color: accentGreen, size: 20),
                              const SizedBox(width: 7),
                              Text(
                                state.t('Request Bulk Quote', 'బల్క్ కొటేషన్ అడగండి'),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: headingColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Product Category
                          Row(
                            children: [
                              Icon(Icons.local_offer_outlined, size: 15, color: accentGreen),
                              const SizedBox(width: 6),
                              Text(
                                state.t('Product Category', 'ఉత్పత్తి రకం'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: headingColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedType,
                            isExpanded: true,
                            dropdownColor: isDark ? const Color(0xFF0F2D19) : Colors.white,
                            style: TextStyle(color: headingColor, fontWeight: FontWeight.w700, fontSize: 13),
                            decoration: _inputDec(fill: fieldFill, border: fieldBorder),
                            items: bulkTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedType = v);
                            },
                          ),
                          const SizedBox(height: 12),

                          // Select Approx. Quantity
                          Row(
                            children: [
                              Icon(Icons.layers_outlined, size: 15, color: accentGreen),
                              const SizedBox(width: 6),
                              Text(
                                state.t('Select Approx. Quantity', 'సుమారు పరిమాణం ఎంచుకోండి'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: headingColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _quickQuantities.map((q) {
                                final selected = _qtyCtrl.text.trim() == q;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => setState(() => _qtyCtrl.text = q),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                      decoration: BoxDecoration(
                                        gradient: selected
                                            ? const LinearGradient(
                                                colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                              )
                                            : null,
                                        color: selected ? null : fieldFill,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: selected ? const Color(0xFF81C784) : fieldBorder,
                                        ),
                                      ),
                                      child: Text(
                                        '$q+',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: selected ? Colors.white : headingColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Name & Phone 2-column row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Your Name / Business', 'మీ పేరు / వ్యాపారం'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    TextField(
                                      controller: _nameCtrl,
                                      style: TextStyle(
                                        color: headingColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                      decoration: _inputDec(
                                        fill: fieldFill,
                                        border: fieldBorder,
                                        hint: state.t('Name', 'పేరు'),
                                        hintColor: subtextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Phone / WhatsApp', 'ఫోన్ / వాట్సాప్'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    TextField(
                                      controller: _phoneCtrl,
                                      keyboardType: TextInputType.phone,
                                      style: TextStyle(
                                        color: headingColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                      decoration: _inputDec(
                                        fill: fieldFill,
                                        border: fieldBorder,
                                        hint: '+91...',
                                        hintColor: subtextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Delivery City & Event Date 2-column row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Delivery City', 'డెలివరీ నగరం'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedCity,
                                      isExpanded: true,
                                      dropdownColor: isDark ? const Color(0xFF0F2D19) : Colors.white,
                                      style: TextStyle(
                                        color: headingColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                      decoration: _inputDec(fill: fieldFill, border: fieldBorder),
                                      items: _cities
                                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) setState(() => _selectedCity = v);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Event Date (Optional)', 'తేదీ (ఐచ్ఛికం)'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: _pickEventDate,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: fieldFill,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: fieldBorder),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                formattedDate,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: _eventDate == null
                                                      ? subtextColor.withValues(alpha: 0.8)
                                                      : headingColor,
                                                ),
                                              ),
                                            ),
                                            Icon(Icons.calendar_month_rounded, size: 17, color: accentGreen),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Additional Requirements
                          Text(
                            state.t('Additional Requirements (Optional)', 'అదనపు వివరాలు (ఐచ్ఛికం)'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: headingColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          TextField(
                            controller: _notesCtrl,
                            maxLines: 2,
                            style: TextStyle(color: headingColor, fontWeight: FontWeight.w600, fontSize: 13),
                            decoration: _inputDec(
                              fill: fieldFill,
                              border: fieldBorder,
                              hint: state.t(
                                'e.g., Regular supply, special packing, delivery time, etc.',
                                'ఉదా: రెగ్యులర్ సరఫరా, ప్రత్యేక ప్యాకింగ్, సమయం...',
                              ),
                              hintColor: subtextColor,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Submit & Chat on WhatsApp
                          PressScale(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: _submitting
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
                                      final notesSummary = [
                                        'City: $_selectedCity',
                                        if (_eventDate != null) 'Date: $formattedDate',
                                        if (_notesCtrl.text.trim().isNotEmpty) _notesCtrl.text.trim(),
                                      ].join(' | ');
                                      await state.api.submitInquiry(
                                        section: 'wholesale',
                                        productName: _selectedType,
                                        customerName: _nameCtrl.text.trim(),
                                        phone: _phoneCtrl.text.trim(),
                                        quantity: _qtyCtrl.text.trim(),
                                        message: notesSummary,
                                      );
                                      if (mounted) setState(() => _submitting = false);

                                      final waMsg =
                                          '${state.siteData.settings.whatsappGreeting}\n'
                                          '🚛 *WHOLESALE QUOTE REQUEST*\n\n'
                                          '• *Product:* $_selectedType\n'
                                          '• *Quantity:* ${_qtyCtrl.text.trim()}+\n'
                                          '• *Name:* ${_nameCtrl.text.trim()}\n'
                                          '• *Phone:* ${_phoneCtrl.text.trim()}\n'
                                          '• *City:* $_selectedCity\n'
                                          '${_eventDate != null ? '• *Event Date:* $formattedDate\n' : ''}'
                                          '• *Notes:* ${_notesCtrl.text.trim()}';
                                      await ApiService.openWhatsApp(
                                        state.siteData.settings.whatsappPhone,
                                        waMsg,
                                      );
                                    },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF154B1B).withValues(alpha: 0.25),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_submitting)
                                      const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    else
                                      const Icon(Icons.chat_rounded, color: Colors.white, size: 19),
                                    const SizedBox(width: 8),
                                    Text(
                                      _submitting
                                          ? state.t('Sending...', 'పంపుతోంది...')
                                          : state.t(
                                              'Submit & Chat on WhatsApp',
                                              'సమర్పించండి & వాట్సాప్ చేయండి',
                                            ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 17),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  InputDecoration _inputDec({
    required Color fill,
    required Color border,
    String? hint,
    Color? hintColor,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: hintColor != null ? TextStyle(color: hintColor.withValues(alpha: 0.65), fontSize: 12.5) : null,
      isDense: true,
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2E9E40), width: 1.5),
      ),
    );
  }
}
