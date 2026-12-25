import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../data/seed_data.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import 'animated_widgets.dart';
import 'otp_guard_sheet.dart';

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in context');
    return scope!.notifier!;
  }
}

class KsrImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  static final Map<String, Uint8List> _decodedMemoryCache = <String, Uint8List>{};

  static Uint8List _decodeDataUrl(String path) {
    final existing = _decodedMemoryCache[path];
    if (existing != null) return existing;
    final b64 = path.split('base64,').last.trim();
    final bytes = base64Decode(b64);
    if (_decodedMemoryCache.length >= 60) {
      _decodedMemoryCache.remove(_decodedMemoryCache.keys.first);
    }
    _decodedMemoryCache[path] = bytes;
    return bytes;
  }

  const KsrImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = SeedData.mapAssetPath(path);
    Widget img;
    if (path.startsWith('data:image/') && path.contains('base64,')) {
      try {
        img = Image.memory(
          _decodeDataUrl(path),
          width: width,
          height: height,
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _placeholder(context),
        );
      } catch (_) {
        img = _placeholder(context);
      }
    } else if (path.startsWith('http://') || path.startsWith('https://')) {
      img = Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    } else {
      img = Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.eco_rounded,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
        size: 32,
      ),
    );
  }
}

void showProductDetailSheet(BuildContext context, ProductItem product) {
  final state = AppStateScope.of(context);
  int qty = product.slug == 'tender' || product.slug == 'mature' ? 10 : 1;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;
          final lang = state.language;

          return Particles(
            type: ParticleType.drops,
            count: 12,
            child: DraggableScrollableSheet(
            initialChildSize: 0.82,
            minChildSize: 0.5,
            maxChildSize: 0.94,
            expand: false,
            builder: (_, scrollCtrl) {
              return ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                  Stack(
                    children: [
                      KsrImage(
                        path: product.image,
                        height: 230,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            product.badge,
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.title.of(lang),
                          style: tt.headlineMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: state.t('Favorite', 'ఇష్టమైనది'),
                        onPressed: () async {
                          await state.toggleFavorite(product.slug);
                          setModalState(() {});
                        },
                        icon: Icon(
                          state.isFavorite(product.slug)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: state.isFavorite(product.slug) ? Colors.redAccent : null,
                        ),
                      ),
                      IconButton(
                        tooltip: state.t('Share', 'షేర్'),
                        onPressed: () {
                          final shareText =
                              '🌴 *KSR COCONUTS™* (Ethakota, East Godavari)\n'
                              '• *${product.title.en}*\n'
                              '• *Rate:* ${product.price}\n'
                              '• ${product.desc.en}\n\n'
                              'Order direct on WhatsApp: +${state.siteData.settings.whatsappPhone}';
                          ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, shareText);
                        },
                        icon: const Icon(Icons.share_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: cs.secondary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        product.price,
                        style: TextStyle(
                          color: cs.secondary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.desc.of(lang),
                    style: tt.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(ctx, Icons.verified_rounded, state.t('Ethakota Farm Direct', 'ఈతకోట తోట నుండి నేరుగా')),
                      _infoChip(ctx, Icons.wb_sunny_rounded, state.t('5:30 AM Harvest', 'ఉదయం 5:30 కోత')),
                      _infoChip(ctx, Icons.local_shipping_rounded, state.t('Same-Day Dispatch', 'అదే రోజు డెలివరీ')),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (!product.isCustomPricing) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cs.outline),
                      ),
                      child: Row(
                        children: [
                          Text(
                            state.t('Select Quantity', 'పరిమాణం ఎంచుకోండి'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          IconButton.filledTonal(
                            onPressed: qty > 1 ? () => setModalState(() => qty--) : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$qty',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: () => setModalState(() => qty++),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              state.addToCart(product, qty: qty);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.title.of(lang)} x$qty ${state.t('added to bag', 'బ్యాగ్‌లో చేర్చబడింది')}',
                                  ),
                                  action: SnackBarAction(
                                    label: state.t('View Bag', 'బ్యాగ్ చూడండి'),
                                    onPressed: () => state.setTab(2),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.shopping_bag_rounded),
                            label: Text(
                              '${state.t('Add to Bag', 'బ్యాగ్‌లో వేయండి')} • ₹${(product.numericPrice * qty).toStringAsFixed(0)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final msg =
                                '${state.siteData.settings.whatsappGreeting}\n'
                                'Hello! I would like to order:\n'
                                '• Product: ${product.title.en}\n'
                                '• Qty: $qty\n'
                                '• Price: ${product.price}';
                            ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, msg);
                          },
                          icon: const Icon(Icons.chat_rounded),
                          label: Text(state.t('Order on WhatsApp', 'వాట్సాప్ ఆర్డర్')),
                        ),
                      ),
                      if (product.isCustomPricing) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              state.setTab(3);
                            },
                            icon: const Icon(Icons.inventory_2_rounded),
                            label: Text(state.t('Wholesale Quote', 'బల్క్ కొటేషన్')),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
          );
        },
      );
    },
  );
}

Widget _infoChip(BuildContext context, IconData icon, String label) {
  final cs = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: cs.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: cs.primary),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary),
        ),
      ],
    ),
  );
}

Future<void> showUpiCheckoutSheet(
  BuildContext context, {
  required double amount,
  required String summaryLabel,
  required String primarySlug,
  required int totalQty,
  required VoidCallback onSuccessClear,
}) async {
  final state = AppStateScope.of(context);
  final otpOk = await ensureOtpVerifiedForAction(
    context,
    actionTitle: state.t(
      'Verify SIM OTP for UPI Payment',
      'UPI చెల్లింపు కోసం SIM OTP ధృవీకరించండి',
    ),
    alwaysRequireOtp: true,
  );
  if (!otpOk || !context.mounted) return;

  final upiId = state.siteData.settings.upiId;
  final payeeName = state.siteData.settings.payeeName;
  final orderRef = 'KSR${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
  final upiUri = ApiService.buildUpiUri(
    upiId: upiId,
    payeeName: payeeName,
    amount: amount,
    note: '$orderRef $summaryLabel',
  );

  final nameCtrl = TextEditingController(text: state.customerName);
  final phoneCtrl = TextEditingController(text: state.customerPhone);
  final utrCtrl = TextEditingController();
  bool submitting = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;

          return Particles(
            type: ParticleType.confetti,
            count: 12,
            child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cs.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.t('Instant UPI Payment', 'తక్షణ UPI చెల్లింపు'),
                    style: tt.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Order Ref: $orderRef • ₹${amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: cs.secondary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cs.outline),
                    ),
                    child: QrImageView(
                      data: upiUri,
                      version: QrVersions.auto,
                      size: 170,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'UPI: $upiId',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: upiId));
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text(state.t('UPI ID copied', 'UPI ID కాపీ చేయబడింది'))),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => ApiService.openUpiApp(upiUri),
                      icon: const Icon(Icons.account_balance_wallet_rounded),
                      label: Text(state.t('Open PhonePe / GPay / Paytm', 'UPI యాప్ ఓపెన్ చేయండి')),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: state.t('Your Name', 'మీ పేరు'),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: state.t('Phone Number', 'ఫోన్ నంబర్'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: utrCtrl,
                    decoration: InputDecoration(
                      labelText: state.t('12-digit UTR / Transaction ID * (after paying)', 'UTR / లావాదేవీ ID *'),
                      hintText: state.t('e.g. 436123456789', 'ఉదా. 436123456789'),
                      prefixIcon: const Icon(Icons.receipt_long_rounded),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.screenshot_monitor_rounded, size: 18, color: cs.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.t(
                              'Order is placed only after successful transaction & sharing your payment screenshot on WhatsApp.',
                              'చెల్లింపు పూర్తయి WhatsApp లో స్క్రీన్‌షాట్ షేర్ చేసిన తర్వాతే ఆర్డర్ కన్ఫర్మ్ అవుతుంది.',
                            ),
                            style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PressScale(
                      child: ElevatedButton.icon(
                      onPressed: submitting
                          ? null
                          : () async {
                              final utr = utrCtrl.text.trim();
                              final custName = nameCtrl.text.trim();
                              final custPhone = phoneCtrl.text.trim();
                              if (custName.isEmpty || custPhone.length < 10) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      state.t(
                                        'Please enter your name and valid 10-digit phone number.',
                                        'దయచేసి మీ పేరు మరియు 10-అంకెల ఫోన్ నంబర్ నమోదు చేయండి.',
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (!RegExp(r'^[A-Za-z0-9]{10,24}$').hasMatch(utr)) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      state.t(
                                        'Enter a valid 12-digit UTR / Transaction ID after completing payment.',
                                        'చెల్లింపు పూర్తయిన తర్వాత సరైన UTR / లావాదేవీ ID నమోదు చేయండి.',
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }

                              final waMsg =
                                  '✅ *UPI PAYMENT SCREENSHOT* — 🌴 KSR COCONUTS™\n\n'
                                  '• *Order Ref:* $orderRef\n'
                                  '• *Items:* $summaryLabel\n'
                                  '• *Amount:* ₹${amount.toStringAsFixed(0)}\n'
                                  '• *UPI:* $upiId\n'
                                  '• *UTR:* $utr\n'
                                  '• *Customer:* $custName\n'
                                  '• *Phone:* $custPhone\n\n'
                                  '📎 *Attaching my successful payment screenshot below to place my order.*';

                              final shared = await showDialog<bool>(
                                context: ctx,
                                barrierDismissible: false,
                                builder: (dCtx) => AlertDialog(
                                  title: Row(
                                    children: [
                                      Icon(Icons.share_rounded, color: cs.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.t(
                                            'Share Screenshot on WhatsApp',
                                            'WhatsApp లో స్క్రీన్‌షాట్ షేర్ చేయండి',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  content: Text(
                                    state.t(
                                      'Transaction UTR ($utr) verified.\n\nPlease tap below to share your payment screenshot on WhatsApp. Once shared, your order ($orderRef) will be placed immediately.',
                                      'UTR ($utr) నమోదు చేయబడింది.\n\nమీ పేమెంట్ స్క్రీన్‌షాట్‌ను WhatsApp లో షేర్ చేసిన వెంటనే మీ ఆర్డర్ ($orderRef) ప్లేస్ అవుతుంది.',
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dCtx, false),
                                      child: Text(state.t('Cancel', 'రద్దు')),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await ApiService.openWhatsApp(
                                          state.siteData.settings.whatsappPhone,
                                          waMsg,
                                        );
                                        if (dCtx.mounted) Navigator.pop(dCtx, true);
                                      },
                                      icon: const Icon(Icons.chat_rounded, size: 18),
                                      label: Text(
                                        state.t(
                                          'Share Screenshot & Place Order',
                                          'స్క్రీన్‌షాట్ షేర్ చేసి ఆర్డర్ చేయండి',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (shared != true || !ctx.mounted) return;

                              setModalState(() => submitting = true);
                              await state.saveCustomerProfile(
                                name: custName,
                                phone: custPhone,
                              );
                              await state.api.submitPayment(
                                orderRef: orderRef,
                                productSlug: primarySlug,
                                productName: summaryLabel,
                                unitPrice: amount / (totalQty > 0 ? totalQty : 1),
                                quantity: totalQty,
                                totalAmount: amount,
                                upiId: upiId,
                                customerName: custName,
                                customerPhone: custPhone,
                                utrNumber: utr,
                              );

                              await state.addOrder(
                                OrderRecord(
                                  orderRef: orderRef,
                                  createdAt: DateTime.now(),
                                  items: state.cartItems
                                      .map(
                                        (c) => OrderItemEntry(
                                          slug: c.product.slug,
                                          title: c.product.title.en,
                                          quantity: c.quantity,
                                          unitPrice: c.product.numericPrice,
                                        ),
                                      )
                                      .toList(),
                                  zoneName: state.currentZone?.name.en ?? 'Local',
                                  deliveryFee: state.deliveryFee,
                                  totalAmount: amount,
                                  paymentMethod: 'UPI',
                                  utrNumber: utr,
                                  customerName: custName,
                                  customerPhone: custPhone,
                                ),
                              );

                              onSuccessClear();
                              await SoundService.success();
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                await showOrderCelebration(
                                  context,
                                  title: state.t('UPI Order Placed!', 'UPI ఆర్డర్ పూర్తయింది!'),
                                  subtitle: state.t(
                                    'Order $orderRef placed after payment & WhatsApp screenshot verification.',
                                    'చెల్లింపు & WhatsApp స్క్రీన్‌షాట్ తర్వాత ఆర్డర్ $orderRef సేవ్ చేయబడింది.',
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.check_circle_rounded),
                      label: Text(
                        submitting
                            ? state.t('Placing Order...', 'ఆర్డర్ ప్లేస్ అవుతోంది...')
                            : state.t('Verify & Share Screenshot on WhatsApp', 'నిర్ధారించి WhatsApp లో షేర్ చేయండి'),
                      ),
                    ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          );
        },
      );
    },
  );
}
