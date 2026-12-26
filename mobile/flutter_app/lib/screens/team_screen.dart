import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/shared_widgets.dart';

class _SelectedMember {
  final String name;
  final String role;
  final String bio;
  final String photoUrl;
  final IconData roleIcon;
  final bool isQaMember;

  const _SelectedMember({
    required this.name,
    required this.role,
    required this.bio,
    required this.photoUrl,
    required this.roleIcon,
    required this.isQaMember,
  });
}

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> with SingleTickerProviderStateMixin {
  static const _forest = Color(0xFF0E4A24);
  static const _forestDeep = Color(0xFF082E15);
  static const _mintBg = Color(0xFFEAF6EA);
  static const _limePill = Color(0xFFD9F2B4);
  static const _limeSoft = Color(0xFFF1F9E4);
  static const _goldPill = Color(0xFFFDE68A);
  static const _neonEmerald = Color(0xFF00F5A0);
  static const _neonCyan = Color(0xFF00D9F5);

  _SelectedMember? _selected;
  bool _initializedDefault = false;
  bool _welcomeShown = false;
  String? _hoveredName;
  late final AnimationController _neonCtrl;

  @override
  void initState() {
    super.initState();
    _neonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_welcomeShown) {
        _welcomeShown = true;
        _showWelcomePopup();
      }
    });
  }

  @override
  void dispose() {
    _neonCtrl.dispose();
    super.dispose();
  }

  void _showWelcomePopup() {
    const neonLime = Color(0xFFBEF264);
    const neonLimeBright = Color(0xFFA3E635);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Welcome to My Team',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (ctx, _, _) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF062C14), Color(0xFF0E4B24), Color(0xFF062611)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: neonLime.withValues(alpha: 0.85), width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: neonLimeBright.withValues(alpha: 0.35),
                    blurRadius: 28,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: _neonEmerald.withValues(alpha: 0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Subtle palm silhouettes in background
                  Positioned(
                    left: -24,
                    top: 70,
                    child: Icon(Icons.park_rounded, size: 150, color: Colors.black.withValues(alpha: 0.16)),
                  ),
                  Positioned(
                    right: -20,
                    top: 85,
                    child: Icon(Icons.park_rounded, size: 130, color: Colors.black.withValues(alpha: 0.14)),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 16, 18),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: InkWell(
                                onTap: () => Navigator.pop(ctx),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white70, width: 1.2),
                                  ),
                                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                            // Coconut Buddy + KSR Logo Hero Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 84,
                                  height: 84,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: neonLime.withValues(alpha: 0.5),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    'assets/images/coconut_buddy.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(Icons.eco_rounded, color: neonLime, size: 42),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Container(
                                  width: 68,
                                  height: 68,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: neonLime.withValues(alpha: 0.65),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/images/logo.jpg',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(Icons.park_rounded, color: _forest, size: 36),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Welcome to',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                                height: 1.1,
                              ),
                            ),
                            const Text(
                              'My Team! 👋',
                              style: TextStyle(
                                color: neonLime,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                fontStyle: FontStyle.italic,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 140,
                              height: 3,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [neonLimeBright, Colors.transparent],
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            const SizedBox(height: 12),
                            RichText(
                              textAlign: TextAlign.center,
                              text: const TextSpan(
                                style: TextStyle(
                                  color: Color(0xFFE2F2E6),
                                  fontSize: 12.5,
                                  height: 1.45,
                                ),
                                children: [
                                  TextSpan(text: 'Here is the team behind the KSR Coconuts App —\nour '),
                                  TextSpan(
                                    text: 'PurlyEdit Studio',
                                    style: TextStyle(color: neonLime, fontWeight: FontWeight.w800),
                                  ),
                                  TextSpan(text: ' developers and\nApp Testing & QA Core Team.'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // 2-Column Feature Box
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                              ),
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: Row(
                                      children: [
                                        Icon(Icons.code_rounded, color: neonLime, size: 22),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'App Development\nTeam',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 28,
                                    margin: const EdgeInsets.symmetric(horizontal: 8),
                                    color: Colors.white24,
                                  ),
                                  const Expanded(
                                    child: Row(
                                      children: [
                                        Icon(Icons.verified_user_rounded, color: neonLime, size: 20),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'App Testing &\nQA Core Team',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Neon Lime CTA Button
                            InkWell(
                              onTap: () => Navigator.pop(ctx),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFD9F99D), neonLime, neonLimeBright],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: neonLimeBright.withValues(alpha: 0.45),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.groups_rounded, color: _forestDeep, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Meet the Team',
                                      style: TextStyle(
                                        color: _forestDeep,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, color: _forestDeep, size: 19),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Bottom Cream Footer Strip with PurlyEdit Studio + Coconut Image
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FBF0),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.elliptical(140, 18),
                            topRight: Radius.elliptical(220, 26),
                          ),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                'assets/images/purlyedit_logo.png',
                                width: 24,
                                height: 24,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome_rounded, color: Color(0xFFE11D48), size: 20),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 18,
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              color: Colors.black26,
                            ),
                            const Text(
                              'PurlyEdit Studio',
                              style: TextStyle(
                                color: Color(0xFF1E293B),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/images/fresh_tender_coconut.png',
                                width: 42,
                                height: 34,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(Icons.eco_rounded, color: _forest, size: 24),
                              ),
                            ),
                          ],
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
      transitionBuilder: (_, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(curved), child: child),
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final team = state.siteData.settings.teamShowcase;
    final waPhone = state.siteData.settings.whatsappPhone;

    if (!_initializedDefault && team.purlyMembers.isNotEmpty) {
      _initializedDefault = true;
      final first = team.purlyMembers.first;
      _selected = _SelectedMember(
        name: first.name,
        role: first.role,
        bio: first.bio,
        photoUrl: first.photoUrl,
        roleIcon: Icons.code_rounded,
        isQaMember: false,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final heroPath = state.siteData.settings.heroImage.isNotEmpty
        ? state.siteData.settings.heroImage
        : 'assets/images/farm_orchard.png';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF061A0D) : _mintBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.22, 0.60, 1.0],
                  colors: isDark
                      ? const [
                          Color(0xFF04140A),
                          Color(0xFF061F0F),
                          Color(0xFF082412),
                          Color(0xFF041309),
                        ]
                      : const [
                          Color(0xFF0A3D1C),
                          Color(0xFF155E29),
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
            child: CustomScrollView(
              slivers: [
                // Orchard Header Banner
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => AppStateScope.of(context).goBackOrHome(),
                                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                                tooltip: 'Back',
                                visualDensity: VisualDensity.compact,
                              ),
                              const SizedBox(width: 4),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white, width: 1.4),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(Icons.park_rounded, color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'KSR\nCOCONUTS™',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.05,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.groups_rounded, color: Color(0xFFBEF264), size: 26),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.t('My Team & Credits', 'మా బృందం'),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    shadows: [Shadow(color: Colors.black38, blurRadius: 8)],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'The People Behind KSR Coconuts App',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.90),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 108),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const KsrBuddyGuideCard(
                    role: KsrBuddyRole.team,
                    mood: KsrBuddyMood.love,
                    forceDark: true,
                    message: 'Meet the PurlyEdit Studio developers & QA Core Team who crafted KSR Coconuts! 👥✨',
                  ),
                  const SizedBox(height: 12),
                  // TOP CARD: PurlyEdit App Contributors
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A2A15).withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.65)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => showPurlyEditPopup(context, whatsappPhone: waPhone),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_forestDeep, _forest],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: Image.asset(
                                    'assets/images/purlyedit_logo.png',
                                    width: 34,
                                    height: 34,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  team.purlySubtitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Container(
                                  height: 22,
                                  width: 1,
                                  margin: const EdgeInsets.symmetric(horizontal: 10),
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'App Contributors',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                      Text(
                                        team.purlyTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white70, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.open_in_new_rounded, color: Colors.white70, size: 17),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 2.05,
                            ),
                            itemCount: team.purlyMembers.length,
                            itemBuilder: (_, idx) {
                              final m = team.purlyMembers[idx];
                              final isLead = idx == 0;
                              final isFounder = idx == 1;
                              final icon = isLead
                                  ? Icons.code_rounded
                                  : (isFounder ? Icons.workspace_premium_rounded : Icons.groups_rounded);
                              final pillBg = isFounder ? _goldPill : _limePill;
                              final iconBg = isFounder ? const Color(0xFFD97706) : _forest;
                              final isSelected = _selected?.name == m.name && !(_selected?.isQaMember ?? true);

                              final isHovered = _hoveredName == m.name;

                              return MouseRegion(
                                onEnter: (_) => setState(() => _hoveredName = m.name),
                                onExit: (_) => setState(() => _hoveredName = null),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selected = _SelectedMember(
                                        name: m.name,
                                        role: m.role,
                                        bio: m.bio,
                                        photoUrl: m.photoUrl,
                                        roleIcon: icon,
                                        isQaMember: false,
                                      );
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: AnimatedBuilder(
                                    animation: _neonCtrl,
                                    builder: (context, child) {
                                      final glowAlpha = isSelected
                                          ? (0.28 + _neonCtrl.value * 0.25)
                                          : (isHovered ? 0.35 : 0.0);
                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        transform: Matrix4.translationValues(0, isHovered ? -2 : 0, 0),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFAFDF9),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isSelected || isHovered
                                                ? _neonEmerald
                                                : const Color(0xFFD8EBD8),
                                            width: isSelected || isHovered ? 1.8 : 1,
                                          ),
                                          boxShadow: glowAlpha > 0
                                              ? [
                                                  BoxShadow(
                                                    color: _neonEmerald.withValues(alpha: glowAlpha),
                                                    blurRadius: 14,
                                                    spreadRadius: 0.5,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: child,
                                      );
                                    },
                                    child: Row(
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          CircleAvatar(
                                            radius: 21,
                                            backgroundColor: const Color(0xFFE0F2E0),
                                            child: m.photoUrl.isNotEmpty
                                                ? ClipOval(
                                                    child: KsrImage(
                                                      path: m.photoUrl,
                                                      width: 42,
                                                      height: 42,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                : Text(
                                                    _initials(m.name),
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w900,
                                                      color: _forest,
                                                    ),
                                                  ),
                                          ),
                                          Positioned(
                                            right: -2,
                                            bottom: -2,
                                            child: CircleAvatar(
                                              radius: 9,
                                              backgroundColor: iconBg,
                                              child: Icon(icon, size: 10, color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w900,
                                                color: _forestDeep,
                                                height: 1.1,
                                              ),
                                            ),
                                            if (m.role.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: pillBg,
                                                  borderRadius: BorderRadius.circular(999),
                                                ),
                                                child: Text(
                                                  m.role,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: _forestDeep,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // MIDDLE SPOTLIGHT CARD (Matches 1:1 Layout for ANY tapped member)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    child: _selected == null
                        ? const SizedBox(height: 16)
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              child: _InlineSpotlightCard(
                                key: ValueKey('${_selected!.name}_${_selected!.isQaMember}'),
                                member: _selected!,
                                initials: _initials(_selected!.name),
                                onClose: () => setState(() => _selected = null),
                                onStudioTap: () => showPurlyEditPopup(context, whatsappPhone: waPhone),
                              ),
                            ),
                          ),
                  ),

                  // BOTTOM CARD: App Testing & Quality Assurance Core Team
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFD2E8D2)),
                      boxShadow: [
                        BoxShadow(
                          color: _forest.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 76,
                              height: 66,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFDDF3DD), Color(0xFFF3FAF3)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFBCE0BC)),
                              ),
                              child: const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(Icons.laptop_mac_rounded, size: 40, color: _forest),
                                  Positioned(
                                    right: 12,
                                    bottom: 10,
                                    child: CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(0xFF22C55E),
                                      child: Icon(Icons.verified_user_rounded, size: 13, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _limePill,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      team.qaHeading,
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        color: _forest,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    team.qaSubheading,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      color: _forestDeep,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    team.qaTagline,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF3F6212),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _limeSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFD9EDC7)),
                          ),
                          child: Text(
                            '“ Team motto: "${team.qaMotto}"',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                              color: _forestDeep,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...List.generate(team.qaMembers.length, (i) {
                          final qa = team.qaMembers[i];
                          const icons = [
                            Icons.workspace_premium_rounded,
                            Icons.star_rounded,
                            Icons.groups_rounded,
                            Icons.laptop_chromebook_rounded,
                            Icons.bug_report_rounded,
                          ];
                          const roleIcons = [
                            Icons.track_changes_rounded,
                            Icons.fact_check_rounded,
                            Icons.assignment_turned_in_rounded,
                            Icons.design_services_rounded,
                            Icons.bug_report_outlined,
                          ];
                          final leftIcon = icons[i % icons.length];
                          final rightIcon = roleIcons[i % roleIcons.length];
                          final isSenior = qa.badge.toLowerCase().contains('senior');

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selected = _SelectedMember(
                                  name: qa.name,
                                  role: qa.role,
                                  bio: qa.description,
                                  photoUrl: qa.photoUrl,
                                  roleIcon: rightIcon,
                                  isQaMember: true,
                                );
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: i == team.qaMembers.length - 1
                                        ? Colors.transparent
                                        : const Color(0xFFE7F2E7),
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    leftIcon,
                                    size: 16,
                                    color: isSenior ? const Color(0xFFD97706) : _forest,
                                  ),
                                  const SizedBox(width: 6),
                                  CircleAvatar(
                                    radius: 19,
                                    backgroundColor: const Color(0xFFE0F2E0),
                                    child: qa.photoUrl.isNotEmpty
                                        ? ClipOval(
                                            child: KsrImage(
                                              path: qa.photoUrl,
                                              width: 38,
                                              height: 38,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Text(
                                            _initials(qa.name),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: _forest,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 112,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          qa.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: _forestDeep,
                                            height: 1.15,
                                          ),
                                        ),
                                        if (qa.badge.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isSenior ? _goldPill : _limePill,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              qa.badge,
                                              style: const TextStyle(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w800,
                                                color: _forestDeep,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(horizontal: 8),
                                    color: const Color(0xFFD5E6D5),
                                  ),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(rightIcon, size: 15, color: _forest),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                qa.role,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: _forestDeep,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                qa.description,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 9.8,
                                                  height: 1.3,
                                                  color: Color(0xFF475569),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ]),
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

class _InlineSpotlightCard extends StatelessWidget {
  final _SelectedMember member;
  final String initials;
  final VoidCallback onClose;
  final VoidCallback onStudioTap;

  const _InlineSpotlightCard({
    super.key,
    required this.member,
    required this.initials,
    required this.onClose,
    required this.onStudioTap,
  });

  static const _forest = Color(0xFF0E4A24);
  static const _forestDeep = Color(0xFF082E15);
  static const _limePill = Color(0xFFD9F2B4);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD2E8D2), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _forest.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: 92,
                    height: 106,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F4E7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFBCE0BC), width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: member.photoUrl.isNotEmpty
                        ? KsrImage(path: member.photoUrl, fit: BoxFit.cover)
                        : Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: _forest,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Color(0xFF65A30D),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: Icon(member.roleIcon, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            member.name,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: _forestDeep,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onClose,
                          borderRadius: BorderRadius.circular(16),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(Icons.close_rounded, size: 20, color: Color(0xFF475569)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _limePill,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(member.roleIcon, size: 13, color: _forest),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              member.role,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _forest,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      member.bio.isNotEmpty
                          ? member.bio
                          : 'Valued contributor to KSR Coconuts™ Official App & Quality.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE2EFE2)),
          const SizedBox(height: 10),
          Row(
            children: [
              if (member.isQaMember)
                InkWell(
                  onTap: () => ApiService.openExternalUrl(
                    'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app',
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shop_rounded, size: 22, color: _forest),
                      SizedBox(width: 8),
                      Text(
                        'Google Play Support',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: onStudioTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          'assets/images/purlyedit_logo.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome_rounded, size: 20, color: Color(0xFFE11D48)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'PurlyEdit Studio',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: onClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _forest,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
