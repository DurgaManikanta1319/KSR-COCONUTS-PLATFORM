import 'package:flutter/material.dart';
import '../widgets/animated_widgets.dart';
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
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;

    final categories = [
      ('all', state.t('All', 'అన్నీ')),
      ('favorites', state.t('Favorites', 'ఇష్టమైనవి')),
      ('fresh', state.t('Fresh', 'తాజా')),
      ('pantry', state.t('Oil & Copra', 'నూనె & కురిడీ')),
      ('eco', state.t('Eco & Craft', 'పీచు & ఆకులు')),
      ('wholesale', state.t('Bulk', 'బల్క్')),
    ];

    final filtered = state.siteData.products.where((p) {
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
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: state.t('Back', 'వెనుకకు'),
          onPressed: () => state.goBackOrHome(),
        ),
        title: Text(state.t('Farm Market', 'కొబ్బరి మార్కెట్'), style: tt.headlineMedium),
        actions: [
          if (state.totalCartCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () => state.setTab(2),
                icon: const Icon(Icons.shopping_bag_rounded, size: 16),
                label: Text('${state.totalCartCount}'),
              ),
            ),
        ],
      ),
      body: Particles(
        type: ParticleType.drops,
        count: 12,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: state.t('Search tender, oil, copra...', 'లేత బొండాలు, నూనె వెతకండి...'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final (key, label) = categories[i];
                final active = _selectedCat == key;
                return ChoiceChip(
                  label: Text(label),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedCat = key),
                  selectedColor: cs.primary,
                  labelStyle: TextStyle(
                    color: active ? cs.onPrimary : cs.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: Text(
                    state.t('In Stock Only', 'స్టాక్ ఉన్నవి'),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  selected: _inStockOnly,
                  onSelected: (v) => setState(() => _inStockOnly = v),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                DropdownButton<String>(
                  value: _sortBy,
                  underline: const SizedBox.shrink(),
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  items: [
                    DropdownMenuItem(value: 'default', child: Text(state.t('Sort: Featured', 'క్రమం: సాధారణ'))),
                    DropdownMenuItem(value: 'price_asc', child: Text(state.t('Price: Low → High', 'ధర: తక్కువ → ఎక్కువ'))),
                    DropdownMenuItem(value: 'rating', child: Text(state.t('Highest Rated', 'అత్యధిక రేటింగ్'))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _sortBy = v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final p = filtered[i];
                final qtyInBag = state.quantityOf(p.slug);
                return GestureDetector(
                  onTap: () => showProductDetailSheet(context, p),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cs.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Hero(
                              tag: 'product_${p.slug}',
                              child: KsrImage(path: p.image, height: 125, width: double.infinity),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.68),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  p.badge,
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
                                onTap: () => state.toggleFavorite(p.slug),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    state.isFavorite(p.slug)
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: state.isFavorite(p.slug)
                                        ? Colors.redAccent
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title.of(lang),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    height: 1.2,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  p.price,
                                  style: TextStyle(
                                    color: cs.secondary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (p.isCustomPricing)
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () => state.setTab(3),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        minimumSize: Size.zero,
                                      ),
                                      child: Text(
                                        state.t('Get Quote', 'కొటేషన్'),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  )
                                else if (qtyInBag == 0)
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => state.addToCart(p),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        minimumSize: Size.zero,
                                      ),
                                      child: Text(
                                        '+ ${state.t('Add to Bag', 'బ్యాగ్‌లో వేయండి')}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    decoration: BoxDecoration(
                                      color: cs.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        IconButton(
                                          onPressed: () => state.updateQty(p.slug, qtyInBag - 1),
                                          icon: const Icon(Icons.remove_rounded, size: 18),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        Text(
                                          '$qtyInBag',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: cs.primary,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => state.updateQty(p.slug, qtyInBag + 1),
                                          icon: const Icon(Icons.add_rounded, size: 18),
                                          visualDensity: VisualDensity.compact,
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
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
