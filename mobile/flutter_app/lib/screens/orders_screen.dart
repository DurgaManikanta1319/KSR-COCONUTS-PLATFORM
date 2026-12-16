import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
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
                        final msg =
                            '🧾 *DIGITAL RECEIPT* — 🌴 KSR COCONUTS™\n'
                            '• *Order Ref:* ${order.orderRef}\n'
                            '• *Items:* ${order.itemsSummary}\n'
                            '• *Zone:* ${order.zoneName}\n'
                            '• *Total:* ₹${order.totalAmount.toStringAsFixed(0)}\n'
                            '• *Method:* ${order.paymentMethod}'
                            '${order.utrNumber.isNotEmpty ? '\n• *UTR:* ${order.utrNumber}' : ''}';
                        ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, msg);
                      },
                      icon: const Icon(Icons.share_rounded, size: 17),
                      label: Text(state.t('Share', 'షేర్')),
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
            ],
          ),
        );
      },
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
                              Text(
                                state.t('View Receipt →', 'రసీదు చూడండి →'),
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
