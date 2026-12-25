import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $h:$m $ampm';
  }

  void _showReceiptSheet(BuildContext context, OrderRecord order) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const KsrImage(
                    path: 'assets/images/app_icon.png',
                    width: 40,
                    height: 40,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KSR Coconuts™', style: tt.titleLarge),
                        Text(
                          _formatDate(order.createdAt),
                          style: tt.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.paymentMethod,
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _OrderStatusTimeline(order: order),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      'Ref: ${order.orderRef}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: order.orderRef));
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(state.t('Order Ref copied', 'ఆర్డర్ Ref కాపీ చేయబడింది')),
                          ),
                        );
                      },
                      child: Icon(Icons.copy_rounded, size: 17, color: cs.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _OrderStatusTimeline(order: order),
              const SizedBox(height: 14),
              ...order.items.map(
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${i.title} × ${i.quantity}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '₹${(i.unitPrice * i.quantity).toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${state.t('Delivery', 'డెలివరీ')} (${order.zoneName})',
                      style: tt.bodySmall),
                  Text(
                    order.deliveryFee == 0 ? state.t('FREE', 'ఉచితం') : '₹${order.deliveryFee}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
              if (order.utrNumber.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('UTR / Ref', style: tt.bodySmall),
                    Text(order.utrNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.t('Total Amount', 'మొత్తం'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showCoconutShareCard(context, order);
                      },
                      icon: const Icon(Icons.share_rounded, size: 17),
                      label: Text(state.t('Share Card', 'షేర్ కార్డ్')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        state.reorderFrom(order);
                      },
                      icon: const Icon(Icons.replay_rounded, size: 17),
                      label: Text(state.t('Reorder', 'మళ్లీ ఆర్డర్')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _confirmDeleteOrder(context, state, order);
                  },
                  icon: Icon(Icons.delete_outline_rounded, size: 18, color: cs.error),
                  label: Text(
                    state.t('Delete Order & Receipt', 'ఆర్డర్ & రసీదు తొలగించండి'),
                    style: TextStyle(color: cs.error, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteOrder(
    BuildContext context,
    AppState state,
    OrderRecord order,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(state.t('Delete Order?', 'ఆర్డర్ తొలగించాలా?')),
        content: Text(
          state.t(
            'Remove order ${order.orderRef} and its receipt from My Orders?',
            'ఆర్డర్ ${order.orderRef} మరియు దాని రసీదును తొలగించాలా?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: Text(state.t('Cancel', 'రద్దు')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dCtx, true),
            child: Text(state.t('Delete', 'తొలగించు')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteOrder(order.orderRef);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.t(
                'Order ${order.orderRef} deleted.',
                'ఆర్డర్ ${order.orderRef} తొలగించబడింది.',
              ),
            ),
          ),
        );
      }
    }
  }

  Widget _receiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF4B634B), fontWeight: FontWeight.w600),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF1A2E1A), fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  void _showCoconutShareCard(BuildContext context, OrderRecord order) {
    final state = AppStateScope.of(context);
    final isUpi = order.paymentMethod.toUpperCase() == 'UPI';
    final gradientColors = isUpi
        ? const [Color(0xFF162447), Color(0xFF1F4068), Color(0xFF0D5C63)]
        : const [Color(0xFF0E4A24), Color(0xFF1B5E20), Color(0xFF0A3218)];
    final borderColor = isUpi
        ? const Color(0xFF64B5F6).withValues(alpha: 0.5)
        : const Color(0xFF81C784).withValues(alpha: 0.45);
    final bodyBg = isUpi ? const Color(0xFFF3F8FF) : const Color(0xFFF6FBF4);
    final headingColor = isUpi ? const Color(0xFF162447) : const Color(0xFF1B5E20);
    final footerColor = isUpi ? const Color(0xFF0D5C63) : const Color(0xFF388E3C);
    final subtitleColor = isUpi ? Colors.lightBlueAccent.shade100 : Colors.lightGreenAccent.shade100;
    final ctaBg = isUpi ? const Color(0xFF64B5F6) : const Color(0xFF81C784);
    final ctaFg = isUpi ? const Color(0xFF081426) : const Color(0xFF072310);

    final waText =
        '🥥🌴 *KSR COCONUTS™ — OFFICIAL RECEIPT* 🌴🥥\n'
        '━━━━━━━━━━━━━━━━━━━━━━\n'
        '🧾 *Order Ref:* ${order.orderRef}\n'
        '📅 *Date:* ${_formatDate(order.createdAt)}\n'
        '${order.customerName.isNotEmpty ? '👤 *Customer:* ${order.customerName}\n' : ''}'
        '${order.customerPhone.isNotEmpty ? '📞 *Phone:* ${order.customerPhone}\n' : ''}'
        '📍 *Zone:* ${order.zoneName}\n'
        '🥥 *Items:* ${order.itemsSummary}\n'
        '🚚 *Delivery:* ${order.deliveryFee == 0 ? 'FREE' : '₹${order.deliveryFee}'}\n'
        '💳 *Payment:* ${order.paymentMethod}${order.utrNumber.isNotEmpty ? ' (UTR: ${order.utrNumber})' : ''}\n'
        '💰 *Total Paid:* ₹${order.totalAmount.toStringAsFixed(0)}\n'
        '━━━━━━━━━━━━━━━━━━━━━━\n'
        '💚 _Freshness You Can Trust!_ • Ethakota, East Godavari';

    showDialog<void>(
      context: context,
      builder: (dCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Coconut Theme Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(Icons.park_rounded, color: Colors.white, size: 38),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'KSR COCONUTS™',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              isUpi
                                  ? '💳 UPI Verified Coconut Receipt 🥥'
                                  : '💬 WhatsApp Coconut Farm Receipt 🌴',
                              style: TextStyle(
                                color: subtitleColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          order.orderRef,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                // Receipt Card Body
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bodyBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _receiptRow('Date', _formatDate(order.createdAt)),
                      if (order.customerName.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _receiptRow('Customer', order.customerName),
                      ],
                      if (order.customerPhone.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _receiptRow('Phone', order.customerPhone),
                      ],
                      const SizedBox(height: 6),
                      _receiptRow('Zone', order.zoneName),
                      const SizedBox(height: 6),
                      _receiptRow('Payment', order.paymentMethod),
                      if (order.utrNumber.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _receiptRow('UTR', order.utrNumber),
                      ],
                      const Divider(height: 18),
                      Text(
                        '🥥 Ordered Items',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: headingColor),
                      ),
                      const SizedBox(height: 6),
                      ...order.items.map(
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${i.title} × ${i.quantity}',
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF1A2E1A)),
                                ),
                              ),
                              Text(
                                '₹${(i.unitPrice * i.quantity).toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                  color: Color(0xFF1A2E1A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Paid',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: headingColor),
                          ),
                          Text(
                            '₹${order.totalAmount.toStringAsFixed(0)}',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: headingColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          '🌴 Freshness You Can Trust! • Ethakota, AP 🥥',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: footerColor),
                        ),
                      ),
                    ],
                  ),
                ),
                // Share Action Buttons
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: waText));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(state.t('Receipt copied!', 'రసీదు కాపీ చేయబడింది!'))),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: Text(state.t('Copy', 'కాపీ')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ctaBg,
                            foregroundColor: ctaFg,
                          ),
                          onPressed: () {
                            Navigator.pop(dCtx);
                            ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, waText);
                          },
                          icon: const Icon(Icons.chat_rounded, size: 17),
                          label: Text(state.t('Share on WhatsApp', 'WhatsApp లో షేర్')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final orders = state.orders;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(state.t('My Orders & Receipts', 'నా ఆర్డర్లు & రసీదులు'), style: tt.headlineMedium),
      ),
      body: orders.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.receipt_long_rounded, size: 50, color: cs.primary),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.t('No orders yet', 'ఇంకా ఆర్డర్లు లేవు'),
                      style: tt.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.t(
                        'Your UPI and WhatsApp orders will appear here with digital receipts and 1-tap reorder.',
                        'మీ UPI మరియు వాట్సాప్ ఆర్డర్లు రసీదులతో ఇక్కడ కనిపిస్తాయి.',
                      ),
                      textAlign: TextAlign.center,
                      style: tt.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final o = orders[i];
                return FadeSlideIn(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 6)),
                  child: BouncyTap(
                    onTap: () => _showReceiptSheet(context, o),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cs.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                o.orderRef,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: cs.secondary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  o.paymentMethod,
                                  style: TextStyle(
                                    color: cs.secondary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '₹${o.totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            o.itemsSummary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(_formatDate(o.createdAt), style: tt.bodySmall),
                              const Spacer(),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: state.t('Share Receipt Card', 'రసీదు కార్డ్ షేర్'),
                                onPressed: () => _showCoconutShareCard(context, o),
                                icon: Icon(Icons.share_rounded, size: 17, color: cs.primary),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: state.t('Delete Order', 'ఆర్డర్ తొలగించు'),
                                onPressed: () => _confirmDeleteOrder(context, state, o),
                                icon: Icon(Icons.delete_outline_rounded, size: 18, color: cs.error),
                              ),
                              Text(
                                state.t('View →', 'చూడండి →'),
                                style: TextStyle(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _OrderStatusTimeline extends StatelessWidget {
  final OrderRecord order;

  const _OrderStatusTimeline({required this.order});

  int _activeStepIndex() {
    switch (order.status) {
      case 'delivered':
        return 3;
      case 'out_for_delivery':
        return 2;
      case 'harvesting':
        return 1;
      default:
        final ageMins = DateTime.now().difference(order.createdAt).inMinutes;
        if (ageMins >= 180) return 3;
        if (ageMins >= 60) return 2;
        if (ageMins >= 15) return 1;
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final current = _activeStepIndex();
    final steps = [
      (Icons.receipt_rounded, 'Received'),
      (Icons.wb_sunny_rounded, '5:30 AM\nHarvest'),
      (Icons.local_shipping_rounded, 'Out for\nDelivery'),
      (Icons.check_circle_rounded, 'Delivered'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (idx) {
          if (idx.isOdd) {
            final lineDone = (idx ~/ 2) < current;
            return Expanded(
              child: Container(
                height: 2.5,
                margin: const EdgeInsets.only(bottom: 18),
                color: lineDone ? cs.primary : cs.outline,
              ),
            );
          }
          final stepIdx = idx ~/ 2;
          final done = stepIdx <= current;
          final s = steps[stepIdx];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: done ? cs.primary : cs.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done ? cs.primary : cs.outline,
                  ),
                ),
                child: Icon(
                  s.$1,
                  size: 14,
                  color: done ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.45),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.$2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  height: 1.15,
                  fontWeight: done ? FontWeight.w800 : FontWeight.w500,
                  color: done ? cs.primary : cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
