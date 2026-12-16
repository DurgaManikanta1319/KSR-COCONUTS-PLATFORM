import 'package:flutter/material.dart';
import '../services/api_service.dart';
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
  bool _submitting = false;
  bool _prefilled = false;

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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(state.t('Wholesale & Events', 'హోల్‌సేల్ & శుభకార్యాలు'), style: tt.headlineMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            height: 165,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outline),
            ),
            clipBehavior: Clip.antiAlias,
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
                        Colors.black.withValues(alpha: 0.78),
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
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.t('Request Bulk Quote', 'బల్క్ కొటేషన్ అడగండి'),
                  style: tt.titleLarge,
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
                TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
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
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submitting
                        ? null
                        : () async {
                            if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    state.t('Please enter your name and phone', 'దయచేసి పేరు మరియు ఫోన్ నమోదు చేయండి'),
                                  ),
                                ),
                              );
                              return;
                            }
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
                    icon: const Icon(Icons.send_rounded),
                    label: Text(
                      _submitting
                          ? state.t('Sending...', 'పంపుతోంది...')
                          : state.t('Submit & Chat on WhatsApp', 'సమర్పించండి & వాట్సాప్ చేయండి'),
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
}
