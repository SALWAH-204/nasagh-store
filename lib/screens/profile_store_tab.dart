import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/widgets/language_action_button.dart';
import 'package:nasagh_store/models/plant_product.dart';
import 'package:nasagh_store/data/plant_catalog.dart';

class ProfileStoreTab extends StatelessWidget {
  final bool isArabic;
  final Set<String> favoriteIds;
  final void Function(PlantProduct) onToggleFavorite;
  final void Function(PlantProduct) onAddToCart;
  final VoidCallback onToggleLanguage;

  const ProfileStoreTab({
    super.key,
    required this.isArabic,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onToggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    final likedPlants = kCatalogPlants
        .where((p) => favoriteIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(ar, 'My Account', 'حسابي')),
        actions: [buildLanguageActionButton(ar, onToggleLanguage)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xFF2E6F40),
            child: Icon(Icons.person, size: 38, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              AppText.tr(ar, 'Nasagh Member', 'عضو متجر نَسَغ'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(AppText.tr(ar, 'Delivery Address', 'عنوان التوصيل')),
              subtitle: Text(
                AppText.tr(
                  ar,
                  'Riyadh / Najran, Saudi Arabia',
                  'الرياض / نجران، المملكة العربية السعودية',
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.support_agent_outlined),
              title: Text(
                AppText.tr(ar, 'Plant Care Support', 'دعم العناية بالنباتات'),
              ),
              subtitle: Text(
                AppText.tr(
                  ar,
                  'Available daily 9:00 AM - 10:00 PM',
                  'متاح يومياً من 9 صباحاً حتى 10 مساءً',
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(
                AppText.tr(
                  ar,
                  'Favorite Plants (${likedPlants.length})',
                  'النباتات المفضلة (${likedPlants.length})',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (likedPlants.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppText.tr(
                    ar,
                    'Tap the heart icon on any plant in the shop to save it here.',
                    'اضغط على أيقونة القلب لأي نبتة في المتجر لحفظها هنا.',
                  ),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ...likedPlants.map(
              (plant) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(
                    Icons.local_florist,
                    color: Color(0xFF2E6F40),
                  ),
                  title: Text(
                    plant.name(ar),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${plant.price.toStringAsFixed(0)} ${AppText.tr(ar, 'SAR', 'ر.س')}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: AppText.tr(ar, 'Add to Bag', 'أضف للسلة'),
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: Color(0xFF2E6F40),
                        ),
                        onPressed: () => onAddToCart(plant),
                      ),
                      IconButton(
                        tooltip: AppText.tr(
                          ar,
                          'Remove Favorite',
                          'إزالة من المفضلة',
                        ),
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () => onToggleFavorite(plant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
