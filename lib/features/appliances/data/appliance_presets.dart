import 'package:flutter/material.dart';

import '../domain/entities/appliance_category.dart';

/// Size or capacity variant for a household appliance preset.
class ApplianceVariantPreset {
  const ApplianceVariantPreset({
    required this.id,
    required this.labelEn,
    required this.labelAr,
    required this.powerWatts,
    required this.dailyHours,
    this.daysPerMonth = 30,
  });

  final String id;
  final String labelEn;
  final String labelAr;
  final double powerWatts;
  final double dailyHours;
  final int daysPerMonth;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;
}

/// Quick Egyptian household appliance preset with realistic defaults and variants.
class AppliancePreset {
  const AppliancePreset({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.category,
    required this.icon,
    required this.defaultPowerWatts,
    required this.defaultDailyHours,
    this.defaultDaysPerMonth = 30,
    this.supportsInverterToggle = false,
    this.variants = const [],
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final ApplianceCategory category;
  final IconData icon;
  final double defaultPowerWatts;
  final double defaultDailyHours;
  final int defaultDaysPerMonth;
  final bool supportsInverterToggle;
  final List<ApplianceVariantPreset> variants;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
}

/// Curated catalog of common Egyptian household appliances and ML Kit label mappings.
abstract final class AppliancePresets {
  static const List<AppliancePreset> all = [
    AppliancePreset(
      id: 'air_conditioner',
      nameEn: 'Air Conditioner',
      nameAr: 'تكييف هواء',
      category: ApplianceCategory.cooling,
      icon: Icons.ac_unit_rounded,
      defaultPowerWatts: 1200,
      defaultDailyHours: 6.0,
      supportsInverterToggle: true,
      variants: [
        ApplianceVariantPreset(
          id: '1.5hp',
          labelEn: '1.5 HP',
          labelAr: '1.5 حصان',
          powerWatts: 1200,
          dailyHours: 6.0,
        ),
        ApplianceVariantPreset(
          id: '2.25hp',
          labelEn: '2.25 HP',
          labelAr: '2.25 حصان',
          powerWatts: 1800,
          dailyHours: 6.0,
        ),
        ApplianceVariantPreset(
          id: '3hp',
          labelEn: '3 HP',
          labelAr: '3 حصان',
          powerWatts: 2400,
          dailyHours: 6.0,
        ),
      ],
    ),
    AppliancePreset(
      id: 'refrigerator',
      nameEn: 'Refrigerator',
      nameAr: 'ثلاجة',
      category: ApplianceCategory.refrigeration,
      icon: Icons.kitchen_rounded,
      defaultPowerWatts: 180,
      defaultDailyHours: 24.0,
      variants: [
        ApplianceVariantPreset(
          id: 'small',
          labelEn: 'Small',
          labelAr: 'صغيرة',
          powerWatts: 120,
          dailyHours: 24.0,
        ),
        ApplianceVariantPreset(
          id: 'medium',
          labelEn: 'Medium',
          labelAr: 'متوسطة',
          powerWatts: 180,
          dailyHours: 24.0,
        ),
        ApplianceVariantPreset(
          id: 'large',
          labelEn: 'Large',
          labelAr: 'كبيرة',
          powerWatts: 260,
          dailyHours: 24.0,
        ),
      ],
    ),
    AppliancePreset(
      id: 'water_heater',
      nameEn: 'Water Heater',
      nameAr: 'سخان كهرباء',
      category: ApplianceCategory.heating,
      icon: Icons.water_drop_outlined,
      defaultPowerWatts: 1500,
      defaultDailyHours: 2.0,
      variants: [
        ApplianceVariantPreset(
          id: '30l',
          labelEn: '30L',
          labelAr: '30 لتر',
          powerWatts: 1200,
          dailyHours: 1.5,
        ),
        ApplianceVariantPreset(
          id: '50l',
          labelEn: '50L',
          labelAr: '50 لتر',
          powerWatts: 1500,
          dailyHours: 2.0,
        ),
        ApplianceVariantPreset(
          id: '80l',
          labelEn: '80L',
          labelAr: '80 لتر',
          powerWatts: 2000,
          dailyHours: 2.5,
        ),
      ],
    ),
    AppliancePreset(
      id: 'washing_machine',
      nameEn: 'Washing Machine',
      nameAr: 'غسالة أوتوماتيك',
      category: ApplianceCategory.other,
      icon: Icons.local_laundry_service_outlined,
      defaultPowerWatts: 500,
      defaultDailyHours: 1.5,
      defaultDaysPerMonth: 20,
      variants: [
        ApplianceVariantPreset(
          id: 'standard',
          labelEn: 'Standard',
          labelAr: 'عادية',
          powerWatts: 500,
          dailyHours: 1.5,
          daysPerMonth: 20,
        ),
        ApplianceVariantPreset(
          id: 'heater_cycle',
          labelEn: 'Hot Wash',
          labelAr: 'غسيل ساخن',
          powerWatts: 1800,
          dailyHours: 1.0,
          daysPerMonth: 16,
        ),
      ],
    ),
    AppliancePreset(
      id: 'led_tv',
      nameEn: 'LED TV',
      nameAr: 'شاشة تليفزيون',
      category: ApplianceCategory.entertainment,
      icon: Icons.tv_rounded,
      defaultPowerWatts: 120,
      defaultDailyHours: 5.0,
      variants: [
        ApplianceVariantPreset(
          id: '32in',
          labelEn: '32"',
          labelAr: '32 بوصة',
          powerWatts: 60,
          dailyHours: 5.0,
        ),
        ApplianceVariantPreset(
          id: '55in',
          labelEn: '55"',
          labelAr: '55 بوصة',
          powerWatts: 120,
          dailyHours: 5.0,
        ),
        ApplianceVariantPreset(
          id: '65in',
          labelEn: '65"',
          labelAr: '65 بوصة',
          powerWatts: 160,
          dailyHours: 5.0,
        ),
      ],
    ),
    AppliancePreset(
      id: 'fans',
      nameEn: 'Fans',
      nameAr: 'مراوح',
      category: ApplianceCategory.cooling,
      icon: Icons.toys_outlined,
      defaultPowerWatts: 65,
      defaultDailyHours: 8.0,
      variants: [
        ApplianceVariantPreset(
          id: 'stand',
          labelEn: 'Stand Fan',
          labelAr: 'مروحة عمود',
          powerWatts: 65,
          dailyHours: 8.0,
        ),
        ApplianceVariantPreset(
          id: 'ceiling',
          labelEn: 'Ceiling Fan',
          labelAr: 'مروحة سقف',
          powerWatts: 75,
          dailyHours: 10.0,
        ),
      ],
    ),
    AppliancePreset(
      id: 'led_lighting',
      nameEn: 'LED Lighting',
      nameAr: 'إضاءة LED',
      category: ApplianceCategory.lighting,
      icon: Icons.lightbulb_outline_rounded,
      defaultPowerWatts: 150,
      defaultDailyHours: 8.0,
      variants: [
        ApplianceVariantPreset(
          id: 'apartment',
          labelEn: 'Apartment',
          labelAr: 'شقة متوسطة',
          powerWatts: 150,
          dailyHours: 8.0,
        ),
        ApplianceVariantPreset(
          id: 'large',
          labelEn: 'Large Home',
          labelAr: 'شقة كبيرة',
          powerWatts: 250,
          dailyHours: 8.0,
        ),
      ],
    ),
    AppliancePreset(
      id: 'iron',
      nameEn: 'Iron',
      nameAr: 'مكواة',
      category: ApplianceCategory.other,
      icon: Icons.iron_outlined,
      defaultPowerWatts: 1600,
      defaultDailyHours: 0.5,
      defaultDaysPerMonth: 15,
    ),
    AppliancePreset(
      id: 'kettle',
      nameEn: 'Kettle',
      nameAr: 'كاتل كهربائي',
      category: ApplianceCategory.cooking,
      icon: Icons.coffee_maker_outlined,
      defaultPowerWatts: 1800,
      defaultDailyHours: 0.3,
    ),
    AppliancePreset(
      id: 'microwave',
      nameEn: 'Microwave',
      nameAr: 'ميكروويف',
      category: ApplianceCategory.cooking,
      icon: Icons.microwave_outlined,
      defaultPowerWatts: 1200,
      defaultDailyHours: 0.5,
      variants: [
        ApplianceVariantPreset(
          id: '25l',
          labelEn: '25L',
          labelAr: '25 لتر',
          powerWatts: 1100,
          dailyHours: 0.5,
        ),
        ApplianceVariantPreset(
          id: '30l',
          labelEn: '30L',
          labelAr: '30 لتر',
          powerWatts: 1400,
          dailyHours: 0.5,
        ),
      ],
    ),
    AppliancePreset(
      id: 'router_pc',
      nameEn: 'Router / PC',
      nameAr: 'راوتر / كمبيوتر',
      category: ApplianceCategory.entertainment,
      icon: Icons.router_outlined,
      defaultPowerWatts: 15,
      defaultDailyHours: 24.0,
      variants: [
        ApplianceVariantPreset(
          id: 'router',
          labelEn: 'Wi-Fi Router',
          labelAr: 'راوتر',
          powerWatts: 15,
          dailyHours: 24.0,
        ),
        ApplianceVariantPreset(
          id: 'pc',
          labelEn: 'Desktop / Laptop',
          labelAr: 'كمبيوتر / لابتوب',
          powerWatts: 180,
          dailyHours: 5.0,
        ),
      ],
    ),
  ];

  static AppliancePreset? findById(String id) {
    for (final preset in all) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  /// Maps an on-device ML Kit image label to the closest household preset.
  static AppliancePreset? matchFromLabel(String rawLabel) {
    final label = rawLabel.trim().toLowerCase();
    if (label.contains('air conditioner') || label.contains('air conditioning')) {
      return findById('air_conditioner');
    }
    if (label.contains('refrigerator') || label.contains('fridge') || label.contains('freezer')) {
      return findById('refrigerator');
    }
    if (label.contains('television') || label.contains('tv') || label.contains('monitor')) {
      return findById('led_tv');
    }
    if (label.contains('washing machine') || label.contains('laundry') || label.contains('washer')) {
      return findById('washing_machine');
    }
    if (label.contains('microwave') || label.contains('oven')) {
      return findById('microwave');
    }
    if (label.contains('fan')) {
      return findById('fans');
    }
    if (label.contains('laptop') || label.contains('computer') || label.contains('router')) {
      return findById('router_pc');
    }
    if (label.contains('hair dryer') || label.contains('water heater')) {
      return findById('water_heater');
    }
    if (label.contains('kettle') || label.contains('coffee')) {
      return findById('kettle');
    }
    if (label.contains('iron')) {
      return findById('iron');
    }
    if (label.contains('lamp') || label.contains('light')) {
      return findById('led_lighting');
    }
    return null;
  }
}
