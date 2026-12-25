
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: state.t('Back', 'వెనుకకు'),
          onPressed: () => state.goBackOrHome(),
        ),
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
                                    '${state.t('1 Piece Price', '1 పీస్ ధర')}: ${item.product.price}',
                                    style: TextStyle(
                                      color: cs.secondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Builder(
                                    builder: (_) {
                                      final minQty = zone != null
                                          ? state.minQtyForDeliveryZone(zone.key, zone: zone)
                                          : 50;
                                      if (state.totalCartCount < minQty) {
                                        return Text(
                                          state.t(
                                            'Min booking: $minQty pcs',
                                            'కనీస బుకింగ్: $minQty పీసులు',
                                          ),
                                          style: TextStyle(
                                            color: cs.secondary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        );
                                      }
                                      return Text(
                                        '₹${item.lineTotal.toStringAsFixed(0)} (${item.quantity} pcs)',
                                        style: TextStyle(
                                          color: cs.primary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      );
                                    },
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
                            .where((z) => z.showInApp)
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
                        Text(
                          () {
                            final minQty = state.minQtyForDeliveryZone(zone.key, zone: zone);
                            final perPiece = state.perPieceChargeForDeliveryZone(zone.key, zone: zone);
                            final req = state.orderRequirementForDeliveryZone(zone.key, zone: zone);
                            if (state.totalCartCount < minQty) {
                              return state.t(
                                'Min $minQty pcs required for ${zone.name.en} (₹$perPiece/pc, no free delivery) • $req',
                                '${zone.name.te} కు కనీసం $minQty పీసులు అవసరం (పీస్‌కు ₹$perPiece, ఉచిత డెలివరీ లేదు) • $req',
                              );
                            }
                            return state.t(
                              'Delivery: ₹${state.totalCartCount * perPiece} (₹$perPiece/pc, no free delivery) • $req',
                              'డెలివరీ: ₹${state.totalCartCount * perPiece} (పీస్‌కు ₹$perPiece, ఉచిత డెలివరీ లేదు) • $req',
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
                          children: state.activeCoupons.map((coupon) {
                            return PressScale(
                              child: ActionChip(
                                avatar: Icon(Icons.local_offer_rounded, size: 15, color: cs.primary),
                                label: Text(
                                  '${coupon.code} • ${coupon.badgeLabel}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                                onPressed: () {
                                  final err = state.applyCoupon(coupon.code);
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
                  child: () {
                    final minQty = zone != null
                        ? state.minQtyForDeliveryZone(zone.key, zone: zone)
                        : 50;
                    final perPiece = zone != null
                        ? state.perPieceChargeForDeliveryZone(zone.key, zone: zone)
                        : 2;
                    final req = zone != null
                        ? state.orderRequirementForDeliveryZone(zone.key, zone: zone)
                        : 'Same-day delivery';
                    final meetsMin = state.totalCartCount >= minQty;
                    return Column(
                      children: [
                        if (!meetsMin) ...[
                          _billRow(
                            state.t('1 Piece Price', '1 పీస్ ధర'),
                            '₹${items.first.product.numericPrice.toStringAsFixed(0)} / piece',
                          ),
                          const SizedBox(height: 8),
                          _billRow(
                            state.t('Minimum Booking (${zone?.name.en ?? 'Local'})', 'కనీస బుకింగ్'),
                            '$minQty pieces (Current: ${state.totalCartCount})',
                          ),
                          const SizedBox(height: 8),
                          _billRow(
                            state.t('Delivery Charge', 'డెలివరీ ఛార్జ్'),
                            '₹$perPiece / piece',
                          ),
                          const SizedBox(height: 8),
                          _billRow(
                            state.t('Order Requirement', 'ఆర్డర్ నియమం'),
                            req,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final needed = minQty - state.totalCartCount;
                                state.updateQty(
                                  items.first.product.slug,
                                  items.first.quantity + needed,
                                );
                              },
                              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                              label: Text(
                                state.t(
                                  'Book Minimum $minQty Pieces',
                                  'కనీసం $minQty పీసులు బుక్ చేయండి',
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          _billRow(
                            state.t(
                              'Subtotal (${state.totalCartCount} pieces)',
                              'మొత్తం ధర (${state.totalCartCount} పీసులు)',
                            ),
                            '₹${state.cartSubtotal.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: 8),
                          _billRow(
                            state.t('Minimum Order (${zone?.name.en ?? 'Local'})', 'కనీస ఆర్డర్'),
                            '$minQty pcs ✓',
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
                            state.t(
                              'Delivery Charge (₹$perPiece/pc × ${state.totalCartCount} pcs)',
                              'డెలివరీ ఛార్జ్ (₹$perPiece × ${state.totalCartCount})',
                            ),
                            '₹${state.deliveryFee}',
                          ),
                          const SizedBox(height: 8),
                          _billRow(
                            state.t('Order Requirement', 'ఆర్డర్ నియమం'),
                            req,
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
                      ],
                    );
                  }(),
                ),
                const SizedBox(height: 18),
                NeonActionButton(
                  onPressed: () {
                    final minQty = zone != null
                        ? state.minQtyForDeliveryZone(zone.key, zone: zone)
                        : 50;
                    if (state.totalCartCount < minQty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.t(
                              'Minimum order for ${zone?.name.en ?? 'this zone'} is $minQty pieces. Please add ${minQty - state.totalCartCount} more pieces.',
                              '${zone?.name.te ?? 'ఈ ప్రాంతం'} కు కనీస ఆర్డర్ $minQty పీసులు. దయచేసి ఇంకా ${minQty - state.totalCartCount} పీసులు చేర్చండి.',
                            ),
                          ),
                        ),
                      );
                      return;
                    }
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
                    final minQty = zone != null
                        ? state.minQtyForDeliveryZone(zone.key, zone: zone)
                        : 50;
                    if (state.totalCartCount < minQty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.t(
                              'Minimum order for ${zone?.name.en ?? 'this zone'} is $minQty pieces. Please add ${minQty - state.totalCartCount} more pieces.',
                              '${zone?.name.te ?? 'ఈ ప్రాంతం'} కు కనీస ఆర్డర్ $minQty పీసులు. దయచేసి ఇంకా ${minQty - state.totalCartCount} పీసులు చేర్చండి.',
                            ),
                          ),
                        ),
                      );
                      return;
                    }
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
