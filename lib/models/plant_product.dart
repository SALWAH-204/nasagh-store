

class PlantProduct {
  final String id;
  final String nameEn;
  final String nameAr;
  final String categoryEn;
  final String categoryAr;
  final double price;
  final String careLevelEn;
  final String careLevelAr;
  final String sunlightEn;
  final String sunlightAr;
  final String wateringEn;
  final String wateringAr;
  final String imageAsset;
  final String descriptionEn;
  final String descriptionAr;

  const PlantProduct({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.categoryEn,
    required this.categoryAr,
    required this.price,
    required this.careLevelEn,
    required this.careLevelAr,
    required this.sunlightEn,
    required this.sunlightAr,
    required this.wateringEn,
    required this.wateringAr,
    required this.imageAsset,
    required this.descriptionEn,
    required this.descriptionAr,
  });

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String category(bool isArabic) => isArabic ? categoryAr : categoryEn;
  String careLevel(bool isArabic) => isArabic ? careLevelAr : careLevelEn;
  String sunlight(bool isArabic) => isArabic ? sunlightAr : sunlightEn;
  String watering(bool isArabic) => isArabic ? wateringAr : wateringEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
}
