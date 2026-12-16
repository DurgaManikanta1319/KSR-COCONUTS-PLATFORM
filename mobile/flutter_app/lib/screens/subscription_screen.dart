import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _selectedSlug = 'tender';
  int _dailyQty = 2;
  int _days = 15;
  String _slot = '6:00 AM – 7:30 AM';
  final _couponCtrl = TextEditingController();
  String _couponCode = '';

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  double get _discountRate {
    if (_days >= 30) return 0.10;
    if (_days >= 15) return 0.05;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;

    final planProducts = state.siteData.products
        .where((p) => p.slug == 'tender' || p.slug == 'water')
        .toList();
    final product = planProducts.firstWhere(
      (p) => p.slug == _selectedSlug,
      orElse: () => state.siteData.products.first,
    );

    final totalUnits = _dailyQty * _days;
    final rawTotal = product.numericPrice * totalUnits;
    final savings = rawTotal * _discountRate;
    final afterSub = rawTotal - savings;
    final couponSavings = _couponCode == 'GODAVARI10'
        ? afterSub * 0.10
        : _couponCode == 'WEDDING5'
            ? afterSub * 0.05
            : 0.0;
    final finalTotal = (afterSub - couponSavings).clamp(0.0, double.infinity);

    final slots = ['6:00 AM – 7:30 AM', '7:30 AM – 9:00 AM'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          state.t('Daily Morning Plan', 'రోజువారీ ఉదయం ప్లాన్'),
          style: tt.headlineMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: cs.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            state.t('SAVE UP TO 10%', '10% వరకు ఆదా'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.t(
                            'Fresh 5:30 AM Harvest at Your Doorstep',
                            'ప్రతి ఉదయం తాజా కొబ్బరి మీ ఇంటి వద్దకే',
                          ),
                          style: tt.titleLarge?.copyWith(color: cs.onPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const KsrImage(
                    path: 'assets/images/fresh_tender_coconut.png',
                    width: 72,
                    height: 72,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          Text(state.t('1. Choose Item', '1. రకం ఎంచుకోండి'), style: tt.titleLarge),
          const SizedBox(height: 10),
          Row(
            children: planProducts.map((p) {
              final active = p.slug == product.slug;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: p == planProducts.first ? 10 : 0),
                  child: BouncyTap(
                    onTap: () => setState(() => _selectedSlug = p.slug),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: active ? cs.primary.withValues(alpha: 0.1) : cs.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: active ? cs.primary : cs.outline,
                          width: active ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          KsrImage(
                            path: p.image,
                            height: 74,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.title.of(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          Text(
                            p.price,
                            style: TextStyle(
                              color: cs.secondary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          Text(state.t('2. Daily Quantity & Duration', '2. రోజువారీ సంఖ్య & రోజులు'), style: tt.titleLarge),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline),
            ),
            child: Row(
              children: [
                Text(
                  state.t('Per Morning', 'రోజుకు'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: _dailyQty > 1 ? () => setState(() => _dailyQty--) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '$_dailyQty',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => setState(() => _dailyQty++),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              (7, state.t('7 Days', '7 రోజులు'), ''),
              (15, state.t('15 Days', '15 రోజులు'), '5% OFF'),
              (30, state.t('30 Days', '30 రోజులు'), '10% OFF'),
            ].map((opt) {
              final active = _days == opt.$1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: opt.$1 != 30 ? 8 : 0),
                  child: ChoiceChip(
                    label: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(opt.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                        if (opt.$3.isNotEmpty)
                          Text(
                            opt.$3,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: active ? cs.onPrimary : cs.secondary,
                            ),
                          ),
                      ],
                    ),
                    selected: active,
                    onSelected: (_) => setState(() => _days = opt.$1),
                    selectedColor: cs.primary,
                    labelStyle: TextStyle(color: active ? cs.onPrimary : cs.onSurface),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          Text(state.t('3. Morning Slot', '3. డెలివరీ సమయం'), style: tt.titleLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: slots.map((s) {
              final active = _slot == s;
              return ChoiceChip(
                label: Text(s),
                selected: active,
                onSelected: (_) => setState(() => _slot = s),
                selectedColor: cs.primary,
                labelStyle: TextStyle(
                  color: active ? cs.onPrimary : cs.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              children: [
                _summaryRow(
                  '${product.title.of(lang)} ($_dailyQty/day × $_days days)',
                  '₹${rawTotal.toStringAsFixed(0)}',
                ),
                if (savings > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    state.t('Subscription Discount', 'సబ్‌స్క్రిప్షన్ తగ్గింపు'),
                    '-₹${savings.toStringAsFixed(0)}',
                    highlight: cs.tertiary,
                  ),
                ],
                if (couponSavings > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Promo ($_couponCode)',
                    '-₹${couponSavings.toStringAsFixed(0)}',
                    highlight: cs.tertiary,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          hintText: 'Promo: GODAVARI10 / WEDDING5',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        final code = _couponCtrl.text.trim().toUpperCase();
                        setState(() => _couponCode = (code == 'GODAVARI10' || code == 'WEDDING5') ? code : '');
                      },
                      child: Text(state.t('Apply', 'అప్లై')),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _summaryRow(
                  state.t('Plan Total', 'మొత్తం'),
                  '₹${finalTotal.toStringAsFixed(0)}',
                  bold: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              final summary = '${product.title.en} $_dailyQty/day x $_days days ($_slot)';
              showUpiCheckoutSheet(
                context,
                amount: finalTotal,
                summaryLabel: summary,
                primarySlug: product.slug,
                totalQty: totalUnits,
                onSuccessClear: () {},
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded),
            label: Text(
              '${state.t('Start Plan via UPI', 'UPI తో ప్రారంభించండి')} • ₹${finalTotal.toStringAsFixed(0)}',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final ref = 'SUB${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
              final summary = '${product.title.en} $_dailyQty/day × $_days days ($_slot)';
              await state.addOrder(
                OrderRecord(
                  orderRef: ref,
                  createdAt: DateTime.now(),
                  items: [
                    OrderItemEntry(
                      slug: product.slug,
                      title: summary,
                      quantity: totalUnits,
                      unitPrice: finalTotal / totalUnits,
                    ),
                  ],
                  zoneName: state.currentZone?.name.en ?? 'Local',
                  deliveryFee: 0,
                  totalAmount: finalTotal,
                  paymentMethod: 'WhatsApp',
                  customerName: state.customerName,
                  customerPhone: state.customerPhone,
                ),
              );
              final msg =
                  '${state.siteData.settings.whatsappGreeting}\n'
                  '🌴 *MORNING SUBSCRIPTION ($ref)*\n\n'
                  '• *Plan:* $summary\n'
                  '• *Total:* ₹${finalTotal.toStringAsFixed(0)}\n'
                  '${state.customerName.isNotEmpty ? '• *Customer:* ${state.customerName}\n' : ''}'
                  '${state.customerPhone.isNotEmpty ? '• *Phone:* ${state.customerPhone}\n' : ''}'
                  '${state.customerAddress.isNotEmpty ? '• *Address:* ${state.customerAddress}\n' : ''}'
                  '• *Zone:* ${state.currentZone?.name.en ?? 'Local'}';
              await ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, msg);
            },
            icon: const Icon(Icons.chat_rounded),
            label: Text(state.t('Book Plan on WhatsApp', 'వాట్సాప్‌లో బుక్ చేయండి')),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false, Color? highlight}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              fontSize: bold ? 15 : 13,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            fontSize: bold ? 17 : 13,
            color: highlight,
          ),
        ),
      ],
    );
  }
}
