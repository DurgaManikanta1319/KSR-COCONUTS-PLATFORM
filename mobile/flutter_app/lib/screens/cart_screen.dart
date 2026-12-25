import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponCtrl = TextEditingController();
  String _selectedSlot = 'Morning (6 AM - 9 AM)';

  static const _deliverySlots = [
    'Morning (6 AM - 9 AM)',
    'Afternoon (12 PM - 3 PM)',
    'Evening (4 PM - 7 PM)',
  ];

  static const _quickCoupons = ['GODAVARI10', 'WEDDING5'];

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;
    final items = state.cartItems;
    final zone = state.currentZone;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(state.t('Your Harvest Bag', 'మీ ఆర్డర్ బ్యాగ్'), style: tt.headlineMedium),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: state.clearCart,
              child: Text(state.t('Clear', 'ఖాళీ చేయండి')),
            ),
        ],
      ),
      body: Particles(
        type: items.isEmpty ? ParticleType.leaves : ParticleType.drops,
        count: 10,
        child: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: FadeSlideIn(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeonBorderCard(
                          active: true,
                          borderRadius: 60,
                          padding: const EdgeInsets.all(22),
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 52,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          state.t('Your bag is empty', 'మీ బ్యాగ్ ఖాళీగా ఉంది'),
                          style: tt.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.t(
                            'Add fresh tender coconuts, cold-pressed oil, or copra from the Market.',
                            'మార్కెట్ నుండి తాజా కొబ్బరి బొండాలు, నూనె లేదా కురిడీని ఎంచుకోండి.',
                          ),
                          textAlign: TextAlign.center,
                          style: tt.bodyMedium,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 220,
                          child: NeonActionButton(
                            onPressed: () => state.setTab(1),
                            icon: Icons.storefront_rounded,
                            label: state.t('Browse Market', 'మార్కెట్ చూడండి'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  ...items.map((item) {
                    return Dismissible(
                      key: ValueKey(item.product.slug),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => state.updateQty(item.product.slug, 0),
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.only(right: 20),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Row(
                          children: [
                            KsrImage(
                              path: item.product.image,
                              width: 68,
                              height: 68,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.title.of(lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.product.price,
                                    style: TextStyle(
                                      color: cs.secondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹${item.lineTotal.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                PressScale(
                                  child: IconButton.filledTonal(
                                    onPressed: () => state.updateQty(item.product.slug, item.quantity - 1),
                                    icon: const Icon(Icons.remove_rounded, size: 18),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    '${item.quantity}',
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                                ),
                                PressScale(
                                  child: IconButton.filledTonal(
                                    onPressed: () => state.updateQty(item.product.slug, item.quantity + 1),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                // Delivery Zone Selector
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.t('Delivery Zone', 'డెలివరీ ప్రాంతం'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: state.selectedZoneKey,
                        isExpanded: true,
                        items: state.siteData.deliveryZones
                            .map(
                              (z) {
                                final adv = z.key != 'local' && !z.timeRange.toLowerCase().contains('1 day')
                                    ? ' • Order 1 day before'
                                    : '';
                                return DropdownMenuItem(
                                  value: z.key,
                                  child: Text(
                                    '${z.name.of(lang)} (${z.timeRange}$adv)',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              },
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) state.selectZone(v);
                        },
                      ),
                      if (zone != null) ...[
                        const SizedBox(height: 12),
                        if (state.isPerPieceDeliveryZone(zone.key)) ...[
                          Text(
                            () {
                              final minQty = state.minQtyForDeliveryZone(zone.key);
                              final adv = zone.key != 'local'
                                  ? state.t(' • Order 1 day before', ' • 1 రోజు ముందుగా ఆర్డర్ చేయాలి')
                                  : '';
                              if (state.totalCartCount < minQty) {
                                return state.t(
                                  'Min $minQty pcs required for ${zone.name.en} (₹2/pc, no free delivery)$adv',
                                  '${zone.name.te} కు కనీసం $minQty పీసులు అవసరం (పీస్‌కు ₹2, ఉచిత డెలివరీ లేదు)$adv',
                                );
                              }
                              return state.t(
                                'Delivery: ₹${state.totalCartCount * 2} (₹2/pc, no free delivery)$adv',
                                'డెలివరీ: ₹${state.totalCartCount * 2} (పీస్‌కు ₹2, ఉచిత డెలివరీ లేదు)$adv',
                              );
                            }(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: state.totalCartCount >= state.minQtyForDeliveryZone(zone.key)
                                  ? cs.tertiary
                                  : cs.secondary,
                            ),
                          ),
                        ] else ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (state.totalCartCount / zone.freeQty).clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor: cs.outline.withValues(alpha: 0.35),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                state.totalCartCount >= zone.freeQty
                                    ? const Color(0xFF42B877)
                                    : cs.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.totalCartCount >= zone.freeQty
                                ? state.t(
                                    '🎉 Free delivery unlocked for ${zone.name.en}! (Order 1 day before)',
                                    '🎉 ${zone.name.te} కు ఉచిత డెలివరీ లభించింది! (1 రోజు ముందుగా ఆర్డర్ చేయాలి)',
                                  )
                                : state.t(
                                    'Add ${zone.freeQty - state.totalCartCount} more items for FREE delivery (or ₹${zone.baseFee} fee) • Order 1 day before',
                                    'ఉచిత డెలివరీ కోసం ఇంకా ${zone.freeQty - state.totalCartCount} ఐటమ్స్ చేర్చండి (లేదా ₹${zone.baseFee}) • 1 రోజు ముందుగా ఆర్డర్ చేయాలి',
                                  ),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: state.totalCartCount >= zone.freeQty ? cs.tertiary : cs.secondary,
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 12),
                      Text(
                        state.t('Preferred Delivery Slot', 'డెలివరీ సమయం'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _deliverySlots.map((slot) {
                            final active = _selectedSlot == slot;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: PressScale(
                                child: ChoiceChip(
                                  label: Text(slot, style: const TextStyle(fontSize: 11.5)),
                                  selected: active,
                                  onSelected: (_) => setState(() => _selectedSlot = slot),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Promo / Festival Coupon Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.t('Promo / Festival Coupon', 'ప్రోమో / పండుగ కూపన్'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      const SizedBox(height: 8),
                      if (state.appliedCoupon.isNotEmpty)
                        Chip(
                          label: Text(
                            '${state.appliedCoupon} (-₹${state.couponDiscount.toStringAsFixed(0)})',
                            style: TextStyle(
                              color: cs.tertiary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          deleteIcon: const Icon(Icons.close_rounded, size: 18),
                          onDeleted: state.removeCoupon,
                        )
                      else ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _quickCoupons.map((code) {
                            return PressScale(
                              child: ActionChip(
                                avatar: Icon(Icons.local_offer_rounded, size: 15, color: cs.primary),
                                label: Text(
                                  code,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                                onPressed: () {
                                  final err = state.applyCoupon(code);
                                  if (err != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                  }
                                },
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponCtrl,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: 'GODAVARI10 / WEDDING5',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            PressScale(
                              child: ElevatedButton(
                                onPressed: () {
                                  final err = state.applyCoupon(_couponCtrl.text);
                                  if (err != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                  } else {
                                    _couponCtrl.clear();
                                  }
                                },
                                child: Text(state.t('Apply', 'అప్లై')),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Bill Summary
                NeonBorderCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _billRow(
                        state.t('Subtotal (${state.totalCartCount} items)', 'మొత్తం ధర'),
                        '₹${state.cartSubtotal.toStringAsFixed(0)}',
                      ),
                      if (state.couponDiscount > 0) ...[
                        const SizedBox(height: 8),
                        _billRow(
                          '${state.t('Coupon', 'కూపన్')} (${state.appliedCoupon})',
                          '-₹${state.couponDiscount.toStringAsFixed(0)}',
                        ),
                      ],
                      const SizedBox(height: 8),
                      _billRow(
                        state.t('Delivery Fee', 'డెలివరీ ఛార్జ్'),
                        state.deliveryFee == 0
                            ? state.t('FREE', 'ఉచితం')
                            : '₹${state.deliveryFee}',
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.t('Total Payable', 'చెల్లించాల్సిన మొత్తం'),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                          AnimatedRupeeText(
                            amount: state.grandTotal,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                NeonActionButton(
                  onPressed: () {
                    final summary = items
                        .map((i) => '${i.product.title.en} x${i.quantity}')
                        .join(', ');
                    showUpiCheckoutSheet(
                      context,
                      amount: state.grandTotal,
                      summaryLabel: '$summary ($_selectedSlot)',
                      primarySlug: items.first.product.slug,
                      totalQty: state.totalCartCount,
                      onSuccessClear: state.clearCart,
                    );
                  },
                  icon: Icons.qr_code_2_rounded,
                  label:
                      '${state.t('Pay via UPI', 'UPI ద్వారా చెల్లించండి')} • ₹${state.grandTotal.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 10),
                PressScale(
                  child: OutlinedButton.icon(
                  onPressed: () async {
                    final orderRef =
                        'KSR${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                    await state.addOrder(
                      OrderRecord(
                        orderRef: orderRef,
                        createdAt: DateTime.now(),
                        items: items
                            .map(
                              (i) => OrderItemEntry(
                                slug: i.product.slug,
                                title: i.product.title.en,
                                quantity: i.quantity,
                                unitPrice: i.product.numericPrice,
                              ),
                            )
                            .toList(),
                        zoneName: zone?.name.en ?? 'Local',
                        deliveryFee: state.deliveryFee,
                        totalAmount: state.grandTotal,
                        paymentMethod: 'WhatsApp',
                        customerName: state.customerName,
                        customerPhone: state.customerPhone,
                      ),
                    );
                    final lines = items
                        .map((i) => '• ${i.product.title.en} x${i.quantity} = ₹${i.lineTotal.toStringAsFixed(0)}')
                        .join('\n');
                    final customerInfo = [
                      if (state.customerName.isNotEmpty) '• *Customer:* ${state.customerName}',
                      if (state.customerPhone.isNotEmpty) '• *Phone:* ${state.customerPhone}',
                      if (state.customerAddress.isNotEmpty) '• *Address:* ${state.customerAddress}',
                    ].join('\n');
                    final advanceNote = (zone != null && zone.key != 'local')
                        ? '• *Advance Notice:* Ordered 1 day before delivery\n'
                        : '';
                    final msg =
                        '${state.siteData.settings.whatsappGreeting}\n'
                        '🛒 *NEW APP ORDER ($orderRef)*\n\n$lines\n\n'
                        '${customerInfo.isNotEmpty ? '$customerInfo\n' : ''}'
                        '• *Zone:* ${zone?.name.en ?? 'Local'}\n'
                        '• *Slot:* $_selectedSlot\n'
                        '$advanceNote'
                        '• *Delivery:* ${state.deliveryFee == 0 ? 'FREE' : '₹${state.deliveryFee}'}\n'
                        '• *Total:* ₹${state.grandTotal.toStringAsFixed(0)}\n\n'
                        'Please confirm my order.';
                    await ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, msg);
                    if (context.mounted) {
                      await showOrderCelebration(
                        context,
                        title: state.t('Order Confirmed!', 'ఆర్డర్ నిర్ధారించబడింది!'),
                        subtitle: state.t(
                          'Ref $orderRef saved to My Orders & Receipts.',
                          'Ref $orderRef మీ ఆర్డర్లలో సేవ్ చేయబడింది.',
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(state.t('Order via WhatsApp (Cash / UPI on Delivery)', 'వాట్సాప్‌లో ఆర్డర్ చేయండి')),
                ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _billRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            fontSize: bold ? 16 : 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            fontSize: bold ? 17 : 13,
          ),
        ),
      ],
    );
  }
}
