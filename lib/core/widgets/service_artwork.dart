import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Maps catalog text to the bundled licensed category photographs.
String? categoryArtwork({
  required String name,
  required String slug,
  required String icon,
}) {
  final text = '$name $slug $icon'.toLowerCase();
  const photos = <List<String>, String>{
    ['plumb', 'сантех', 'водопровод', 'кран']: 'plumbing',
    ['electric', 'электр', 'электрик', 'жарық']: 'electrical',
    ['clean', 'уборк', 'тазалау', 'pest', 'дезинсек']: 'cleaning',
    [
      'appliance',
      'бытов',
      'техник',
      'refrigerator',
      'washer',
      'ремонт техники',
    ]: 'appliance_repair',
    ['furniture', 'carpent', 'мебел', 'сборк', 'столяр']: 'furniture_assembly',
    ['paint', 'маляр', 'покраск']: 'painting',
    ['renovation', 'ремонт и отделка', 'отделка']: 'renovation',
    ['air conditioner', 'кондиц', 'ac service', 'cooler', 'кондиционер']:
        'air_conditioning',
    ['handyman', 'мастер на час', 'мелкий ремонт']: 'handyman',
  };
  for (final entry in photos.entries) {
    if (_matches(text, entry.key)) {
      return 'assets/images/services/categories/${entry.value}.jpg';
    }
  }
  if (_matches(text, ['clean', 'уборк', 'тазалау', 'pest', 'дезинсек'])) {
    return 'assets/images/icon/Cleaning.png';
  }
  if (_matches(text, ['electric', 'электр', 'электрик', 'жарық'])) {
    return 'assets/images/icon/Electrician.png';
  }
  if (_matches(text, ['plumb', 'сантех', 'водопровод', 'кран'])) {
    return 'assets/images/icon/Plumber.png';
  }
  if (_matches(text, ['furniture', 'carpent', 'мебел', 'сборк', 'столяр'])) {
    return 'assets/images/icon/Furniture Assembly.png';
  }
  if (_matches(text, [
    'appliance',
    'бытов',
    'техник',
    'refrigerator',
    'washer',
  ])) {
    return 'assets/images/icon/Refrigerator Repair.png';
  }
  if (_matches(text, ['paint', 'маляр', 'покраск'])) {
    return 'assets/images/icon/Painters.png';
  }
  if (_matches(text, ['air conditioner', 'кондиц', 'ac service', 'cooler'])) {
    return 'assets/images/icon/Ac Cleaning & Repair.jpg';
  }
  if (_matches(text, [
    'handyman',
    'ремонт',
    'repair',
    'home service',
    'мастер',
  ])) {
    return 'assets/images/icon/Handyman.png';
  }
  return null;
}

String? serviceArtwork({required String name, required String slug}) {
  final text = '$name $slug'.toLowerCase();
  const mappings = <List<String>, String>{
    ['washing machine', 'стиральн', 'кір жуғыш']: 'Washing Machine Repair.png',
    ['refrigerator', 'холодильник', 'тоңазытқыш']: 'Refrigerator Repair.png',
    ['microwave', 'микроволнов', 'микротолқ']: 'Microwave Repair.png',
    ['television', 'tv repair', 'телевизор', 'теледидар']:
        'Television Repair.png',
    ['laptop', 'ноутбук']: 'Laptop Repair.png',
    ['geyser', 'бойлер', 'водонагрев']: 'Geyser Service & Repair.png',
    ['water purifier', 'фильтр воды', 'тазарту']:
        'Water Purifier Service & Installation.png',
    ['stove', 'плита', 'газовая']: 'Stove Service & Repair.png',
    ['furniture', 'мебел', 'assembly', 'сборк']: 'Furniture Assembly.png',
    [
      'shelf',
      'полк',
      'wardrobe',
      'шкаф',
      'кроват',
      'bed assembly',
      'kitchen assembly',
      'кухн',
    ]: 'Furniture Assembly.png',
    ['tv mount', 'tv-mount', 'телевизор', 'теледидар']: 'Television Repair.png',
    ['electric', 'электр', 'розетк']: 'Electrician.png',
    ['plumb', 'сантех', 'унитаз', 'кран']: 'Plumber.png',
    ['paint', 'маляр', 'покраск']: 'Painters.png',
    ['clean', 'уборк', 'тазалау']: 'Daily Cleaning.png',
    ['air conditioner', 'кондиц', 'cooler']: 'Ac Cleaning & Repair.jpg',
  };
  for (final entry in mappings.entries) {
    if (_matches(text, entry.key)) return 'assets/images/icon/${entry.value}';
  }
  return null;
}

bool _matches(String text, List<String> terms) =>
    terms.any((term) => text.contains(term));

/// Shows supplied local category/service artwork with a neutral, stable
/// fallback area. `contain` preserves transparent product illustrations.
class ServiceArtwork extends StatelessWidget {
  const ServiceArtwork({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.contain,
  });

  final String? assetPath;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius),
    child: Container(
      width: width,
      height: height,
      color: AppColors.surfaceMuted,
      alignment: Alignment.center,
      child: assetPath == null
          ? const Icon(
              Icons.home_repair_service_outlined,
              size: 24,
              color: AppColors.secondary,
            )
          : Image.asset(
              assetPath!,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.home_repair_service_outlined,
                size: 24,
                color: AppColors.secondary,
              ),
            ),
    ),
  );
}
