import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/widgets/language_action_button.dart';
import 'package:nasagh_store/models/plant_product.dart';
import 'package:nasagh_store/data/plant_catalog.dart';

class HomeStoreTab extends StatefulWidget {
  final bool isArabic;
  final Set<String> favoriteIds;
  final void Function(PlantProduct) onToggleFavorite;
  final void Function(PlantProduct) onAddToCart;
  final VoidCallback onToggleLanguage;

  const HomeStoreTab({
    super.key,
    required this.isArabic,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onToggleLanguage,
  });

  @override
  State<HomeStoreTab> createState() => _HomeStoreTabState();
}

class _HomeStoreTabState extends State<HomeStoreTab> {
  String _selectedCategoryKey = 'All';
  bool _onlyFavorites = false;

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    const categoryKeys = ['All', 'Indoor', 'Low Light', 'Flowering'];

    String categoryLabel(String key) {
      switch (key) {
        case 'Indoor':
          return AppText.tr(ar, 'Indoor', 'داخلية');
        case 'Low Light':
          return AppText.tr(ar, 'Low Light', 'إضاءة خفيفة');
        case 'Flowering':
          return AppText.tr(ar, 'Flowering', 'مزهرة');
        default:
          return AppText.tr(ar, 'All', 'الكل');
      }
    }

    final filtered = kCatalogPlants.where((p) {
      final matchesCat =
          _selectedCategoryKey == 'All' || p.categoryEn == _selectedCategoryKey;
      final matchesFav = !_onlyFavorites || widget.favoriteIds.contains(p.id);
      return matchesCat && matchesFav;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(ar, 'Nasagh Botanicals', 'متجر نَسَغ للنباتات')),
        actions: [
          IconButton(
            tooltip: AppText.tr(ar, 'Favorites Filter', 'تصفية المفضلة'),
            onPressed: () => setState(() => _onlyFavorites = !_onlyFavorites),
            icon: Icon(
              _onlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: _onlyFavorites ? Colors.redAccent.shade100 : Colors.white,
            ),
          ),
          buildLanguageActionButton(ar, widget.onToggleLanguage),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E6F40), Color(0xFF4A8B5C)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppText.tr(
                    ar,
                    'Bring Nature Home',
                    'اجعل الطبيعة أقرب إلى منزلك',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppText.tr(
                    ar,
                    'Hand-picked indoor plants delivered fresh to your doorstep.',
                    'نباتات مختارة بعناية تصل طازجة إلى باب منزلك.',
                  ),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categoryKeys.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final key = categoryKeys[index];
                final isSelected = _selectedCategoryKey == key;
                return ChoiceChip(
                  label: Text(categoryLabel(key)),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategoryKey = key),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  AppText.tr(
                    ar,
                    'No plants match your current filter.',
                    'لا توجد نباتات مطابقة للتصفية الحالية.',
                  ),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ...filtered.map((plant) {
              final isLiked = widget.favoriteIds.contains(plant.id);
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    SizedBox(
                      width: 115,
                      height: 130,
                      child: Image.asset(
                        plant.imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFE3EFE5),
                          child: const Icon(
                            Icons.local_florist,
                            size: 42,
                            color: Color(0xFF2E6F40),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    plant.name(ar),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => widget.onToggleFavorite(plant),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isLiked
                                          ? Colors.red
                                          : Colors.grey.shade600,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plant.description(ar),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${plant.price.toStringAsFixed(0)} ${AppText.tr(ar, 'SAR', 'ر.س')}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E6F40),
                                    fontSize: 15,
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed: () => widget.onAddToCart(plant),
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    size: 16,
                                  ),
                                  label: Text(AppText.tr(ar, 'Add', 'أضف')),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
