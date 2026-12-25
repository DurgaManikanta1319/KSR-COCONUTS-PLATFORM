import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/shared_widgets.dart';
import 'legal_policies_screen.dart';
import 'orders_screen.dart';

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;
    final data = state.siteData;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(state.t('Farm & Info', 'తోట & వివరాలు'), style: tt.headlineMedium),
      ),
      body: Particles(
        type: ParticleType.leaves,
        count: 12,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Founder Story Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outline),
            ),
            child: Row(
              children: [
                KsrImage(
                  path: data.settings.aboutFounderImage.isNotEmpty
                      ? data.settings.aboutFounderImage
                      : 'assets/images/ksr_founder.png',
                  width: 82,
                  height: 98,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.t(data.settings.aboutBadgeEn, data.settings.aboutBadgeTe),
                          style: TextStyle(
                            color: cs.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.t(data.settings.aboutTitleEn, data.settings.aboutTitleTe),
                        style: tt.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.t(data.settings.aboutStoryEn, data.settings.aboutStoryTe),
                        style: tt.bodySmall?.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (data.settings.showGallery && data.galleryItems.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(state.t('Orchard Gallery', 'తోట చిత్రాలు'), style: tt.titleLarge),
            const SizedBox(height: 10),
            SizedBox(
              height: 155,
              child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: data.galleryItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final g = data.galleryItems[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        opaque: false,
                        barrierDismissible: true,
                        barrierColor: Colors.black87,
                        pageBuilder: (ctx, _, _) => Scaffold(
                          backgroundColor: Colors.transparent,
                          body: GestureDetector(
                            onTap: () => Navigator.pop(ctx),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Material(
                                  borderRadius: BorderRadius.circular(22),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Hero(
                                        tag: 'gallery_${g.src}',
                                        child: KsrImage(path: g.src, height: 280, width: double.infinity),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(g.title.of(lang), style: tt.titleLarge),
                                            const SizedBox(height: 6),
                                            Text(g.description.of(lang), style: tt.bodyMedium),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 195,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'gallery_${g.src}',
                          child: KsrImage(path: g.src),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Text(
                            g.title.of(lang),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ),
          ],

          if (data.settings.showDelivery) ...[
            const SizedBox(height: 22),
            Text(state.t('Delivery Zones & Rates', 'డెలివరీ ప్రాంతాలు & ధరలు'), style: tt.titleLarge),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outline),
              ),
              child: Column(
                children: data.deliveryZones.map((z) {
                  final isPerPiece = state.isPerPieceDeliveryZone(z.key);
                  final minQty = state.minQtyForDeliveryZone(z.key);
                  final advNote = z.key != 'local' ? ' • Order 1 day before' : '';
                  final cleanTime = z.timeRange.replaceAll(RegExp(r'\s*\(Order 1 day before\)', caseSensitive: false), '');
                  final subText = isPerPiece
                      ? '${z.distance} • $cleanTime • Min $minQty pcs (No free delivery)$advNote'
                      : '${z.distance} • $cleanTime • Free ≥ ${z.freeQty} pcs$advNote';
                  return ListTile(
                    leading: Icon(Icons.local_shipping_outlined, color: cs.primary),
                    title: Text(z.name.of(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text(subText, style: const TextStyle(fontSize: 12)),
                    trailing: Text(
                      isPerPiece ? '₹2/pc' : '₹${z.baseFee}',
                      style: TextStyle(fontWeight: FontWeight.w800, color: cs.secondary),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          if (data.settings.showFaq && data.faqs.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(state.t('Frequently Asked Questions', 'తరచుగా అడిగే ప్రశ్నలు'), style: tt.titleLarge),
            const SizedBox(height: 10),
            ...data.faqs.map((f) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.outline),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  title: Text(
                    f.question.of(lang),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(f.answer.of(lang), style: tt.bodyMedium?.copyWith(height: 1.45)),
                  ],
                ),
              );
            }),
          ],

          const SizedBox(height: 22),
          Text(state.t('App Settings & Contact', 'యాప్ సెట్టింగ్స్ & సంప్రదింపు'), style: tt.titleLarge),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_rounded),
                  title: Text(state.t('Saved Customer Profile', 'నా ప్రొఫైల్ & చిరునామా')),
                  subtitle: Text(
                    state.customerName.isNotEmpty
                        ? '${state.customerName} • ${state.customerPhone}'
                        : state.t('Tap to save name, phone & address', 'పేరు, ఫోన్ & చిరునామా సేవ్ చేయండి'),
                  ),
                  trailing: const Icon(Icons.edit_rounded, size: 18),
                  onTap: () => _showProfileDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: Text(state.t('My Orders & Receipts', 'నా ఆర్డర్లు & రసీదులు')),
                  subtitle: Text('${state.orders.length} ${state.t('saved orders', 'సేవ్ చేసిన ఆర్డర్లు')}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('Telugu Language (తెలుగు)', 'తెలుగు భాష')),
                  value: state.isTelugu,
                  onChanged: (_) => state.toggleLanguage(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_rounded),
                  title: Text(state.t('Saved Customer Profile', 'నా ప్రొఫైల్ & చిరునామా')),
                  subtitle: Text(
                    state.customerName.isNotEmpty
                        ? '${state.customerName} • ${state.customerPhone}'
                        : state.t('Tap to save name, phone & address', 'పేరు, ఫోన్ & చిరునామా సేవ్ చేయండి'),
                  ),
                  trailing: const Icon(Icons.edit_rounded, size: 18),
                  onTap: () => _showProfileDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: Text(state.t('My Orders & Receipts', 'నా ఆర్డర్లు & రసీదులు')),
                  subtitle: Text('${state.orders.length} ${state.t('saved orders', 'సేవ్ చేసిన ఆర్డర్లు')}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('Dark Palm Theme', 'డార్క్ థీమ్')),
                  value: state.isDark,
                  onChanged: (_) => state.toggleTheme(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('UI Sound Effects', 'సౌండ్ ఎఫెక్ట్స్')),
                  value: state.soundEffectsEnabled,
                  onChanged: (_) => state.toggleSoundEffects(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('5:30 AM Harvest Stock Alerts', 'ఉదయం తాజా పంట అలర్ట్స్')),
                  subtitle: Text(state.t('Push notification when fresh stock arrives', 'తాజా కొబ్బరి వచ్చినప్పుడు నోటిఫికేషన్')),
                  value: state.notifyHarvest,
                  onChanged: (v) => state.setNotificationPref('harvest', v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('Festival & Coupon Offers', 'పండుగ & కూపన్ ఆఫర్లు')),
                  value: state.notifyOffers,
                  onChanged: (v) => state.setNotificationPref('offers', v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(state.t('Order Status Updates', 'ఆర్డర్ స్టేటస్ అప్‌డేట్లు')),
                  value: state.notifyOrders,
                  onChanged: (v) => state.setNotificationPref('orders', v),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_rounded),
                  title: Text(state.t('Call KSR Farm Desk', 'ఫోన్ చేయండి')),
                  subtitle: Text('${data.settings.contactPhone} • ${data.settings.contactHours}'),
                  onTap: () => ApiService.callPhone(data.settings.contactPhone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(state.t('Orchard Address', 'తోట చిరునామా')),
                  subtitle: Text(
                    '${state.t(data.settings.contactAddressEn, data.settings.contactAddressTe)}\n${data.settings.contactEmail}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_rate_rounded),
                  title: Text(state.t('Rate Us on Google Play', 'Google Play లో రేటింగ్ ఇవ్వండి')),
                  subtitle: Text(state.t('Support KSR Coconuts with a 5-star review', '5-స్టార్ రివ్యూతో మమ్మల్ని ప్రోత్సహించండి')),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => ApiService.openExternalUrl(
                    'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_rounded),
                  title: Text(state.t('Share KSR Coconuts App', 'యాప్‌ను షేర్ చేయండి')),
                  subtitle: Text(state.t('Invite friends & family on WhatsApp', 'వాట్సాప్‌లో స్నేహితులకు పంపండి')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => ApiService.openWhatsApp(
                    data.settings.whatsappPhone,
                    '🌴 Order fresh Ethakota coconuts, copra & cold-pressed oil directly from KSR Coconuts™!\n\nDownload on Google Play: https://play.google.com/store/apps/details?id=com.ksrcoconuts.app',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Image.asset(
                    'assets/images/purlyedit_logo.png',
                    width: 26,
                    height: 26,
                  ),
                  title: const Text('Designed by PurlyEdit Agency'),
                  subtitle: const Text('Web, Mobile Apps, Video & Brand Services'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => showPurlyEditPopup(
                    context,
                    whatsappPhone: data.settings.whatsappPhone,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          Text(state.t('Legal & Policies', 'చట్టపరమైన విధానాలు'), style: tt.titleLarge),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_rounded),
                  title: Text(state.t('Privacy Policy', 'గోప్యతా విధానం')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 0)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_rounded),
                  title: Text(state.t('Terms & Conditions', 'నియమ నిబంధనలు')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 1)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_shipping_rounded),
                  title: Text(state.t('Delivery & Refund Policy', 'డెలివరీ & రీఫండ్ విధానం')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 2)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    final state = AppStateScope.of(context);
    final nameCtrl = TextEditingController(text: state.customerName);
    final phoneCtrl = TextEditingController(text: state.customerPhone);
    final addrCtrl = TextEditingController(text: state.customerAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Customer Profile', 'కస్టమర్ వివరాలు')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: state.t('Full Name', 'పూర్తి పేరు')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: state.t('Phone Number', 'ఫోన్ నంబర్')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addrCtrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: state.t('Delivery Address / Landmark', 'డెలివరీ చిరునామా')),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.t('Cancel', 'రద్దు')),
          ),
          ElevatedButton(
            onPressed: () {
              state.saveCustomerProfile(
                name: nameCtrl.text,
                phone: phoneCtrl.text,
                address: addrCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: Text(state.t('Save', 'సేవ్')),
          ),
        ],
      ),
    );
  }
}
