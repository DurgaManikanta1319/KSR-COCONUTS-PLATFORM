import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'animated_widgets.dart';

/// All 29 custom KSR Buddy SVG icon keys bundled in `assets/icons/buddy/`.
enum KsrBuddyIcon {
  home('home'),
  market('market'),
  bag('bag'),
  bulk('bulk'),
  farm('farm'),
  team('team'),
  buddy('buddy'),
  phone('phone'),
  shield('shield'),
  google('google'),
  search('search'),
  heart('heart'),
  filter('filter'),
  sort('sort'),
  coconut('coconut'),
  delivery('delivery'),
  payment('payment'),
  notification('notification'),
  chat('chat'),
  settings('settings'),
  refresh('refresh'),
  logout('logout'),
  calendar('calendar'),
  receipt('receipt'),
  success('success'),
  error('error'),
  info('info'),
  share('share'),
  location('location');

  final String fileName;
  const KsrBuddyIcon(this.fileName);

  String get assetPath => 'assets/icons/buddy/$fileName.svg';
}

/// Renders a KSR Buddy SVG icon with crisp scaling and fallback.
class KsrBuddySvg extends StatelessWidget {
  final KsrBuddyIcon icon;
  final double size;
  final Color? colorFilter;

  const KsrBuddySvg(
    this.icon, {
    super.key,
    this.size = 22,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      icon.assetPath,
      width: size,
      height: size,
      colorFilter: colorFilter != null
          ? ColorFilter.mode(colorFilter!, BlendMode.srcIn)
          : null,
      placeholderBuilder: (_) => SizedBox(width: size, height: size),
    );
  }
}

/// Character roles in the KSR Buddy Family across app sections.
enum KsrBuddyRole {
  ai,
  discover,
  market,
  bag,
  bulk,
  farm,
  team,
  notification,
  payment,
  delivery,
  support,
}

/// Expression & animation states for KSR Buddies.
enum KsrBuddyMood {
  idle,
  happy,
  wink,
  excited,
  thinking,
  surprised,
  sad,
  love,
  thankYou,
  success,
  loading,
  error,
  celebration,
  wave,
}

class _RoleMeta {
  final String label;
  final IconData icon;
  final KsrBuddyIcon svgIcon;
  final String emoji;
  final Color badgeColor;

  const _RoleMeta(this.label, this.icon, this.svgIcon, this.emoji, this.badgeColor);
}

_RoleMeta _metaForRole(KsrBuddyRole role) => switch (role) {
      KsrBuddyRole.ai => const _RoleMeta('AI Buddy', Icons.auto_awesome_rounded, KsrBuddyIcon.buddy, '🥥', Color(0xFF156E25)),
      KsrBuddyRole.discover => const _RoleMeta('Discover Buddy', Icons.explore_rounded, KsrBuddyIcon.home, '🌴', Color(0xFF1B7A2B)),
      KsrBuddyRole.market => const _RoleMeta('Market Buddy', Icons.shopping_cart_rounded, KsrBuddyIcon.market, '🛒', Color(0xFF2E7D32)),
      KsrBuddyRole.bag => const _RoleMeta('Bag Buddy', Icons.shopping_bag_rounded, KsrBuddyIcon.bag, '🛍️', Color(0xFF156E25)),
      KsrBuddyRole.bulk => const _RoleMeta('Bulk Buddy', Icons.local_shipping_rounded, KsrBuddyIcon.bulk, '🚛', Color(0xFF0E4A24)),
      KsrBuddyRole.farm => const _RoleMeta('Farm Buddy', Icons.eco_rounded, KsrBuddyIcon.farm, '🌿', Color(0xFF2E9E40)),
      KsrBuddyRole.team => const _RoleMeta('Team Buddy', Icons.groups_rounded, KsrBuddyIcon.team, '👥', Color(0xFF1B5E20)),
      KsrBuddyRole.notification => const _RoleMeta('Notification Buddy', Icons.notifications_active_rounded, KsrBuddyIcon.notification, '🔔', Color(0xFFD97706)),
      KsrBuddyRole.payment => const _RoleMeta('Payment Buddy', Icons.qr_code_2_rounded, KsrBuddyIcon.payment, '💳', Color(0xFF0E4A24)),
      KsrBuddyRole.delivery => const _RoleMeta('Delivery Buddy', Icons.delivery_dining_rounded, KsrBuddyIcon.delivery, '🛵', Color(0xFF156E25)),
      KsrBuddyRole.support => const _RoleMeta('Support Buddy', Icons.support_agent_rounded, KsrBuddyIcon.chat, '💚', Color(0xFF2E8B3D)),
    };

String _emojiForMood(KsrBuddyMood mood, String fallback) => switch (mood) {
      KsrBuddyMood.happy => '😊',
      KsrBuddyMood.wink => '😉',
      KsrBuddyMood.excited => '🤩',
      KsrBuddyMood.thinking => '🤔',
      KsrBuddyMood.surprised => '😮',
      KsrBuddyMood.sad => '😢',
      KsrBuddyMood.love => '😍',
      KsrBuddyMood.thankYou => '🙏',
      KsrBuddyMood.success => '✅',
      KsrBuddyMood.loading => '⏳',
      KsrBuddyMood.error => '⚠️',
      KsrBuddyMood.celebration => '🎉',
      KsrBuddyMood.wave => '👋',
      KsrBuddyMood.idle => fallback,
    };

/// Animated KSR Coconut Buddy avatar with section companion badge & mood emoji.
class KsrBuddyAvatar extends StatelessWidget {
  final KsrBuddyRole role;
  final KsrBuddyMood mood;
  final double size;

  const KsrBuddyAvatar({
    super.key,
    this.role = KsrBuddyRole.ai,
    this.mood = KsrBuddyMood.happy,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glowHighlight = isDark ? const Color(0xFFDFFF00) : const Color(0xFFE8FF70);
    final meta = _metaForRole(role);
    final moodEmoji = _emojiForMood(mood, meta.emoji);
    final isBobbing = mood == KsrBuddyMood.happy ||
        mood == KsrBuddyMood.wave ||
        mood == KsrBuddyMood.excited ||
        mood == KsrBuddyMood.celebration ||
        mood == KsrBuddyMood.idle;

    Widget core = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          RepaintBoundary(
            child: KsrScanningRing(
              size: size,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF35C978), width: 2.0),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF35C978).withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                    BoxShadow(
                      color: glowHighlight.withValues(alpha: isDark ? 0.40 : 0.28),
                      blurRadius: 18,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/coconut_buddy.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(meta.icon, color: meta.badgeColor, size: size * 0.55),
                ),
              ),
            ),
          ),
          Positioned(
            right: -3,
            bottom: -2,
            child: Container(
              width: size * 0.44,
              height: size * 0.44,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: meta.badgeColor, width: 1.4),
              ),
              child: KsrBuddySvg(meta.svgIcon, size: size * 0.30),
            ),
          ),
          Positioned(
            left: -4,
            top: -4,
            child: KsrPulseGlow(
              maxScale: 1.12,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 4),
                  ],
                ),
                child: Text(
                  moodEmoji,
                  style: TextStyle(fontSize: size * 0.24, height: 1.0),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (isBobbing) {
      core = KsrFloatBob(distance: 3.5, child: core);
    } else if (mood == KsrBuddyMood.loading || mood == KsrBuddyMood.success) {
      core = KsrPulseGlow(maxScale: 1.06, child: core);
    }
    return core;
  }
}

/// Compact Buddy instruction banner placed inside every app module.
class KsrBuddyGuideCard extends StatelessWidget {
  final KsrBuddyRole role;
  final KsrBuddyMood mood;
  final String message;
  final String? actionLabel;
  final VoidCallback? onTap;
  final bool forceDark;

  const KsrBuddyGuideCard({
    super.key,
    required this.role,
    this.mood = KsrBuddyMood.happy,
    required this.message,
    this.actionLabel,
    this.onTap,
    this.forceDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = forceDark || Theme.of(context).brightness == Brightness.dark;
    final meta = _metaForRole(role);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.94)
        : Colors.white.withValues(alpha: 0.97);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subColor = isDark ? const Color(0xFFD5F5D8) : const Color(0xFF1F4D27);

    return FadeSlideIn(
      duration: const Duration(milliseconds: 280),
      offsetY: 10,
      child: RepaintBoundary(
        child: KsrShimmerSweep(
          borderRadius: BorderRadius.circular(20),
          duration: const Duration(milliseconds: 2600),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF35C978), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF35C978).withValues(alpha: isDark ? 0.35 : 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
          child: Row(
            children: [
              KsrBuddyAvatar(role: role, mood: mood, size: 46),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1B4D2B) : const Color(0xFFD9F2B4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${meta.emoji} ${meta.label}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: isDark ? const Color(0xFFC8F7C5) : const Color(0xFF0B3B13),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (actionLabel != null && onTap != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ] else if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: headingColor, size: 19),
              ],
            ],
          ),
        ),
      ),
        ),
      ),
    );
  }
}
