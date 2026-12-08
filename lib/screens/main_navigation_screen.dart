import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/models/plant_product.dart';
import 'package:nasagh_store/screens/home_store_tab.dart';
import 'package:nasagh_store/screens/care_guide_tab.dart';
import 'package:nasagh_store/screens/firestore_cart_tab.dart';
import 'package:nasagh_store/screens/nursery_tips_tab.dart';
import 'package:nasagh_store/screens/profile_store_tab.dart';

class MainNavigationScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;

  const MainNavigationScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  final Set<String> _favoriteIds = {'p1'};

  // يُستخدم لتمرير النبتة المختارة من المتجر/الحساب إلى تاب السلة.
  // المتجر والحساب لا يتعاملان مع Firebase إطلاقاً، وتاب السلة وحده ينفذ الإضافة.
  final ValueNotifier<PlantProduct?> _pendingCartPlant =
      ValueNotifier<PlantProduct?>(null);

  @override
  void dispose() {
    _pendingCartPlant.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF2E6F40),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _toggleFavorite(PlantProduct plant) {
    final ar = widget.isArabic;
    final wasLiked = _favoriteIds.contains(plant.id);

    setState(() {
      if (wasLiked) {
        _favoriteIds.remove(plant.id);
      } else {
        _favoriteIds.add(plant.id);
      }
    });

    _showSnack(
      wasLiked
          ? AppText.tr(
              ar,
              'Removed "${plant.name(false)}" from favorites',
              'تمت إزالة "${plant.name(true)}" من المفضلة',
            )
          : AppText.tr(
              ar,
              'Added "${plant.name(false)}" to favorites',
              'تمت إضافة "${plant.name(true)}" إلى المفضلة',
            ),
    );
  }

  void _requestAddToCart(PlantProduct plant) {
    setState(() => _selectedIndex = 2);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pendingCartPlant.value = plant;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final pages = [
      HomeStoreTab(
        isArabic: ar,
        favoriteIds: _favoriteIds,
        onToggleFavorite: _toggleFavorite,
        onAddToCart: _requestAddToCart,
        onToggleLanguage: widget.onToggleLanguage,
      ),
      CareGuideTab(isArabic: ar, onToggleLanguage: widget.onToggleLanguage),
      FirestoreCartTab(
        isArabic: ar,
        onToggleLanguage: widget.onToggleLanguage,
        pendingPlant: _pendingCartPlant,
      ),
      NurseryTipsTab(isArabic: ar, onToggleLanguage: widget.onToggleLanguage),
      ProfileStoreTab(
        isArabic: ar,
        favoriteIds: _favoriteIds,
        onToggleFavorite: _toggleFavorite,
        onAddToCart: _requestAddToCart,
        onToggleLanguage: widget.onToggleLanguage,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        indicatorColor: const Color(0xFF8FBC8F).withValues(alpha: 0.35),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: AppText.tr(ar, 'Shop', 'المتجر'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco),
            label: AppText.tr(ar, 'Care', 'العناية'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_bag_outlined),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: AppText.tr(ar, 'Cart', 'السلة'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: AppText.tr(ar, 'Guide', 'الإرشادات'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: AppText.tr(ar, 'Account', 'حسابي'),
          ),
        ],
      ),
    );
  }
}
