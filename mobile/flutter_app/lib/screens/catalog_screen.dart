import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';

class CatalogScreen extends StatefulWidget {
  final String initialCategory;

  const CatalogScreen({super.key, this.initialCategory = 'all'});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _selectedCat = 'all';
  String _query = '';
  String _sortBy = 'default'; // 'default', 'price_asc', 'rating'
  bool _inStockOnly = false;
  String _quickTag = 'trending'; // 'trending', 'new', 'offers'
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _selectedCat = widget.initialCategory;
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedCat = widget.initialCategory;
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = state.language;
    final products = state.siteData.products;

    final scaffoldBg = isDark ? const Color(0xFF071A0E) : const Color(0xFFE8FAED);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.97);
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);
    final priceColor = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);
    final shadowColor = isDark
        ? const Color(0xFF00E676).withValues(alpha: 0.22)
        : const Color(0xFF00C853).withValues(alpha: 0.18);
    final heroPath = state.siteData.settings.heroImage.isNotEmpty
        ? state.siteData.settings.heroImage
        : 'assets/images/farm_orchard.png';

    final categories = [
      ('fresh', state.t('Fresh', 'తాజా'), Icons.water_drop_rounded, KsrBuddyRole.market),
      ('pantry', state.t('Oil &\nCopra', 'నూనె &\nకురిడీ'), Icons.opacity_rounded, KsrBuddyRole.discover),
      ('eco', state.t('Eco &\nDecor', 'పీచు &\nఆకులు'), Icons.spa_rounded, KsrBuddyRole.farm),
      ('wholesale', state.t('Bulk\nOrders', 'బల్క్\nఆర్డర్లు'), Icons.local_shipping_rounded, KsrBuddyRole.bulk),
    ];

    final featuredBanners = products.where((p) => !p.isCustomPricing).take(4).toList();

    final filtered = products.where((p) {
      final matchesCat = _selectedCat == 'all' ||
          (_selectedCat == 'favorites' ? state.isFavorite(p.slug) : p.category == _selectedCat);
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.title.en.toLowerCase().contains(q) ||
          p.title.te.toLowerCase().contains(q) ||
          p.badge.toLowerCase().contains(q);
      final matchesStock = !_inStockOnly || p.stock;
      return matchesCat && matchesQuery && matchesStock;
    }).toList();

    if (_sortBy == 'price_asc') {
      filtered.sort((a, b) {
        final pa = a.isCustomPricing ? 999999 : a.numericPrice;
        final pb = b.isCustomPricing ? 999999 : b.numericPrice;
        return pa.compareTo(pb);
      });
    } else if (_sortBy == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.24, 0.55, 1.0],
                  colors: isDark
                      ? const [
                          Color(0xFF0A2A16),
                          Color(0xFF071A0E),
                          Color(0xFF0A2213),
                          Color(0xFF05130A),
                        ]
                      : const [
                          Color(0xFF155E29),
                          Color(0xFFECFAEF),
                          Color(0xFFD5F5DD),
                          Color(0xFFEAFBF0),
                        ],
                ),
              ),
            ),
          ),
          Particles(
            type: ParticleType.drops,
            count: 10,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                      child: Column(
                        children: [
                          // Top Header Bar
                          Row(
                            children: [
                              _circleGlassButton(
                                icon: Icons.arrow_back_rounded,
                                tooltip: state.t('Back', 'వెనుకకు'),
                                onTap: () => state.goBackOrHome(),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            state.t('Farm Market', 'కొబ్బరి మార్కెట్'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                              shadows: [
                                                Shadow(color: Colors.black45, blurRadius: 8),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Icon(Icons.eco_rounded, color: Color(0xFF9DF068), size: 19),
                                      ],
                                    ),
                                    Text(
                                      state.t('Fresh from Our Farms', 'మా తోటల నుండి నేరుగా'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.92),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        shadows: const [
                                          Shadow(color: Colors.black45, blurRadius: 6),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _circleGlassButton(
                                icon: _selectedCat == 'favorites'
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                iconColor: _selectedCat == 'favorites' ? Colors.redAccent : Colors.white,
                                tooltip: state.t('Favorites', 'ఇష్టమైనవి'),
                                onTap: () => setState(() {
                                  _selectedCat = _selectedCat == 'favorites' ? 'all' : 'favorites';
                                }),
                              ),
                              const SizedBox(width: 8),
                              Badge(
                                isLabelVisible: state.totalCartCount > 0,
                                label: Text('${state.totalCartCount}'),
                                backgroundColor: const Color(0xFF2E9E40),
                                child: InkWell(
                                  onTap: () => state.setTab(2),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.34),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                                    ),
                                    child: const KsrBuddySvg(KsrBuddyIcon.bag, size: 22),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Frosted Search Pill
                          Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF0E2917).withValues(alpha: 0.85)
                                  : Colors.black.withValues(alpha: 0.34),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.48),
                              ),
                            ),
                            child: TextField(
                              onChanged: (v) => setState(() => _query = v),
                              style: const TextStyle(color: Colors.white, fontSize: 13.5),
                              decoration: InputDecoration(
                                hintText: state.t(
                                  'Search products (coconut, oil, copra...)',
                                  'ఉత్పత్తులను వెతకండి (కొబ్బరి, నూనె...)',
                                ),
                                hintStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 13,
                                ),
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: KsrBuddySvg(KsrBuddyIcon.search, size: 20),
                                ),
                                suffixIcon: IconButton(
                                  tooltip: state.t('In Stock Only', 'స్టాక్ ఉన్నవి'),
                                  icon: const KsrBuddySvg(KsrBuddyIcon.filter, size: 22),
                                  onPressed: () => setState(() => _inStockOnly = !_inStockOnly),
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 4 Visual Category Cards
                          Row(
                            children: List.generate(categories.length, (i) {
                              final (key, label, icon, buddyRole) = categories[i];
                              final active = _selectedCat == key;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: i == categories.length - 1 ? 0 : 8),
                                  child: BouncyTap(
                                    onTap: () => setState(() {
                                      _selectedCat = active ? 'all' : key;
                                    }),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      height: 92,
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                      decoration: BoxDecoration(
                                        gradient: active
                                            ? const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [Color(0xFF4CAF50), Color(0xFF1B7A2B)],
                                              )
                                            : null,
                                        color: active ? null : cardBg,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: active ? const Color(0xFF9DF068) : cardBorder,
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: active
                                                ? const Color(0xFF1B7A2B).withValues(alpha: 0.28)
                                                : shadowColor,
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          KsrBuddyAvatar(
                                            role: buddyRole,
                                            mood: active ? KsrBuddyMood.excited : KsrBuddyMood.happy,
                                            size: 38,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            label,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              height: 1.1,
                                              fontWeight: FontWeight.w800,
                                              color: active ? Colors.white : headingColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 12),

                          // Quick Tag Pills (Trending, New Arrivals, Offers / In Stock)
                          Row(
                            children: [
                              _quickPill(
                                label: state.t('Trending', 'ట్రెండింగ్'),
                                icon: Icons.local_fire_department_rounded,
                                iconColor: const Color(0xFFFF7043),
                                active: _quickTag == 'trending' && _selectedCat == 'all',
                                isDark: isDark,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                headingColor: headingColor,
                                onTap: () => setState(() {
                                  _quickTag = 'trending';
                                  _selectedCat = 'all';
                                  _sortBy = 'rating';
                                }),
                              ),
                              const SizedBox(width: 8),
                              _quickPill(
                                label: state.t('All Items', 'అన్నీ'),
                                icon: Icons.auto_awesome_rounded,
                                iconColor: const Color(0xFF4CAF50),
                                active: _quickTag == 'new' && _selectedCat == 'all',
                                isDark: isDark,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                headingColor: headingColor,
                                onTap: () => setState(() {
                                  _quickTag = 'new';
                                  _selectedCat = 'all';
                                  _sortBy = 'default';
                                }),
                              ),
                              const SizedBox(width: 8),
                              _quickPill(
                                label: state.t('In Stock', 'స్టాక్ ఉన్నవి'),
                                icon: Icons.card_giftcard_rounded,
                                iconColor: const Color(0xFFE53935),
                                active: _inStockOnly,
                                isDark: isDark,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                headingColor: headingColor,
                                onTap: () => setState(() {
                                  _inStockOnly = !_inStockOnly;
                                  _quickTag = 'offers';
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Market Buddy Guide
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: KsrBuddyGuideCard(
                      role: KsrBuddyRole.market,
                      mood: KsrBuddyMood.happy,
                      message: state.t(
                        'Pick fresh coconuts, cold-pressed oil or copra — tap + Add to fill your bag! 🛒🥥',
                        'తాజా కొబ్బరి బొండాలు, నూనె లేదా కురిడీ ఎంచుకుని + వేయండి నొక్కండి! 🛒🥥',
                      ),
                    ),
                  ),
                ),

                // Featured Bestseller Banner Carousel
                if (featuredBanners.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 158,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                PageView.builder(
                                  controller: _bannerController,
                                  itemCount: featuredBanners.length,
                                  onPageChanged: (idx) => setState(() => _bannerIndex = idx),
                                  itemBuilder: (ctx, idx) {
                                    final p = featuredBanners[idx];
                                    return BouncyTap(
                                      onTap: () => showProductDetailSheet(context, p),
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: isDark
                                                ? [const Color(0xFF10341D), const Color(0xFF174A29)]
                                                : [const Color(0xFFB7ECAF), const Color(0xFFE9FAEA)],
                                          ),
                                          borderRadius: BorderRadius.circular(22),
                                          border: Border.all(color: cardBorder, width: 1.5),
                                          boxShadow: [
                                            BoxShadow(
                                              color: shadowColor,
                                              blurRadius: 14,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 6,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF1B5E20).withValues(alpha: 0.88),
                                                      borderRadius: BorderRadius.circular(999),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        const Icon(Icons.emoji_events_rounded,
                                                            color: Color(0xFFFDE047), size: 12),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          p.badge.isNotEmpty ? p.badge : 'Bestseller',
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.w800,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    p.title.of(lang),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 17,
                                                      fontWeight: FontWeight.w900,
                                                      color: headingColor,
                                                      height: 1.12,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    p.price,
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w900,
                                                      color: priceColor,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  InkWell(
                                                    borderRadius: BorderRadius.circular(999),
                                                    onTap: () {
                                  SoundService.coconutDrop();
                                  state.addToCart(p);
                                },
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(
                                                          horizontal: 12, vertical: 6),
                                                      decoration: BoxDecoration(
                                                        gradient: const LinearGradient(
                                                          colors: [Color(0xFF2E9E40), Color(0xFF1B7A2B)],
                                                        ),
                                                        borderRadius: BorderRadius.circular(999),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          const Icon(Icons.shopping_cart_outlined,
                                                              color: Colors.white, size: 14),
                                                          const SizedBox(width: 5),
                                                          Text(
                                                            state.t('Add to Bag', 'బ్యాగ్‌లో వేయండి'),
                                                            style: const TextStyle(
                                                              color: Colors.white,
                                                              fontSize: 11.5,
                                                              fontWeight: FontWeight.w800,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              flex: 5,
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(18),
                                                child: KsrImage(
                                                  path: p.image,
                                                  height: 130,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                if (featuredBanners.length > 1) ...[
                                  Positioned(
                                    left: 4,
                                    child: _miniArrow(
                                      icon: Icons.chevron_left_rounded,
                                      isDark: isDark,
                                      onTap: () {
                                        final prev = (_bannerIndex - 1 + featuredBanners.length) %
                                            featuredBanners.length;
                                        _bannerController.animateToPage(
                                          prev,
                                          duration: const Duration(milliseconds: 280),
                                          curve: Curves.easeOut,
                                        );
                                      },
                                    ),
                                  ),
                                  Positioned(
                                    right: 4,
                                    child: _miniArrow(
                                      icon: Icons.chevron_right_rounded,
                                      isDark: isDark,
                                      onTap: () {
                                        final next = (_bannerIndex + 1) % featuredBanners.length;
                                        _bannerController.animateToPage(
                                          next,
                                          duration: const Duration(milliseconds: 280),
                                          curve: Curves.easeOut,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(featuredBanners.length, (i) {
                              final active = i == _bannerIndex;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: active ? 16 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: active
                                      ? accentGreen
                                      : accentGreen.withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Our Products Header + Sort Pill
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                    child: Row(
                      children: [
                        Icon(Icons.eco_rounded, color: accentGreen, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.t('Our Products', 'మా ఉత్పత్తులు'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: cardBorder),
                          ),
                          child: DropdownButton<String>(
                            value: _sortBy,
                            isDense: true,
                            underline: const SizedBox.shrink(),
                            dropdownColor: isDark ? const Color(0xFF0F2D19) : Colors.white,
                            style: TextStyle(
                              color: headingColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'default',
                                child: Text(state.t('Sort: Featured', 'క్రమం: సాధారణ')),
                              ),
                              DropdownMenuItem(
                                value: 'price_asc',
                                child: Text(state.t('Price: Low → High', 'ధర: తక్కువ → ఎక్కువ')),
                              ),
                              DropdownMenuItem(
                                value: 'rating',
                                child: Text(state.t('Highest Rated', 'అత్యధిక రేటింగ్')),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                SoundService.buttonClick();
                                setState(() => _sortBy = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2-Column Product Grid
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 100),
                  sliver: filtered.isEmpty
                      ? SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.search_off_rounded, size: 42, color: subtextColor),
                                const SizedBox(height: 8),
                                Text(
                                  state.t('No matching products found', 'ఉత్పత్తులు కనుగొనబడలేదు'),
                                  style: TextStyle(
                                    color: headingColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.69,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final p = filtered[i];
                              final qtyInBag = state.quantityOf(p.slug);
                              return _MarketProductCard(
                                product: p,
                                lang: lang,
                                qtyInBag: qtyInBag,
                                isFavorite: state.isFavorite(p.slug),
                                isDark: isDark,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                headingColor: headingColor,
                                priceColor: priceColor,
                                shadowColor: shadowColor,
                                onTap: () => showProductDetailSheet(context, p),
                                onToggleFavorite: () => state.toggleFavorite(p.slug),
                                onAdd: () => state.addToCart(p),
                                onUpdateQty: (q) => state.updateQty(p.slug, q),
                                onBulkQuote: () => state.setTab(3),
                              );
                            },
                            childCount: filtered.length,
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

  Widget _circleGlassButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.34),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, color: iconColor, size: 19),
        ),
      ),
    );
  }

  Widget _quickPill({
    required String label,
    required IconData icon,
    required Color iconColor,
    required bool active,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFF2E9E40), Color(0xFF1B7A2B)],
                  )
                : null,
            color: active ? null : cardBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? const Color(0xFF81C784) : cardBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: active ? const Color(0xFFFDE047) : iconColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : headingColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniArrow({
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F2D19) : Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 6,
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDark ? const Color(0xFFE8FAED) : const Color(0xFF154B1B),
        ),
      ),
    );
  }
}

class _MarketProductCard extends StatelessWidget {
  final ProductItem product;
  final String lang;
  final int qtyInBag;
  final bool isFavorite;
  final bool isDark;
  final Color cardBg;
  final Color cardBorder;
  final Color headingColor;
  final Color priceColor;
  final Color shadowColor;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAdd;
  final void Function(int) onUpdateQty;
  final VoidCallback onBulkQuote;

  const _MarketProductCard({
    required this.product,
    required this.lang,
    required this.qtyInBag,
    required this.isFavorite,
    required this.isDark,
    required this.cardBg,
    required this.cardBorder,
    required this.headingColor,
    required this.priceColor,
    required this.shadowColor,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAdd,
    required this.onUpdateQty,
    required this.onBulkQuote,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cardBorder, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'product_${product.slug}',
                  child: KsrImage(
                    path: product.image,
                    height: 118,
                    width: double.infinity,
                  ),
                ),
                if (product.badge.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF154B1B).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: InkWell(
                    onTap: onToggleFavorite,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0A2112).withValues(alpha: 0.9)
                            : Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 16,
                        color: isFavorite
                            ? Colors.redAccent
                            : (isDark ? const Color(0xFFE8FAED) : const Color(0xFF154B1B)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title.of(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        height: 1.18,
                        color: headingColor,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      product.price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: priceColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (product.isCustomPricing)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: onBulkQuote,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            minimumSize: Size.zero,
                            side: BorderSide(color: headingColor.withValues(alpha: 0.4)),
                            foregroundColor: headingColor,
                          ),
                          child: Text(
                            state.t('Get Quote', 'కొటేషన్'),
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      )
                    else if (qtyInBag == 0)
                      SizedBox(
                        width: double.infinity,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: onAdd,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2E9E40), Color(0xFF1B7A2B)],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 14),
                                const SizedBox(width: 5),
                                Text(
                                  state.t('Add', 'వేయండి'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF2E7D32).withValues(alpha: 0.5)
                                : const Color(0xFF1B7A2B).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () => onUpdateQty(qtyInBag - 1),
                              borderRadius: BorderRadius.circular(999),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(Icons.remove_rounded, size: 16, color: headingColor),
                              ),
                            ),
                            Text(
                              '$qtyInBag',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                                color: headingColor,
                              ),
                            ),
                            InkWell(
                              onTap: () => onUpdateQty(qtyInBag + 1),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2E9E40),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
