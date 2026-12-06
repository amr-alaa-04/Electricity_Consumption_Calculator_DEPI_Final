import 'dart:convert';

/// Appliance category for smart utility balancing.
enum ApplianceCategory {
  essential, // weight = 10.0 (e.g. water heater, fan, basic cooking)
  comfort, // weight = 6.0 (e.g. AC, washing machine, dishwasher)
  leisure, // weight = 3.0 (e.g. TV, gaming PC, electric kettle)
}

extension ApplianceCategoryExtension on ApplianceCategory {
  double get weight {
    switch (this) {
      case ApplianceCategory.essential:
        return 10.0;
      case ApplianceCategory.comfort:
        return 6.0;
      case ApplianceCategory.leisure:
        return 3.0;
    }
  }

  String get displayNameAr {
    switch (this) {
      case ApplianceCategory.essential:
        return 'أساسي (ضروري)';
      case ApplianceCategory.comfort:
        return 'راحة ومعيشة';
      case ApplianceCategory.leisure:
        return 'ترفيه وإضافي';
    }
  }

  String get nameStr {
    switch (this) {
      case ApplianceCategory.essential:
        return 'essential';
      case ApplianceCategory.comfort:
        return 'comfort';
      case ApplianceCategory.leisure:
        return 'leisure';
    }
  }

  static ApplianceCategory fromString(String val) {
    switch (val.toLowerCase()) {
      case 'essential':
        return ApplianceCategory.essential;
      case 'comfort':
        return ApplianceCategory.comfort;
      case 'leisure':
      default:
        return ApplianceCategory.leisure;
    }
  }
}

/// Appliance load behavior: hourly vs cycle-based.
enum LoadBehavior {
  hourly, // AC, water heater, fan, TV, PC
  cycleBased, // washing machine, dishwasher, kettle, microwave, iron
}

extension LoadBehaviorExtension on LoadBehavior {
  String get unitNameAr {
    switch (this) {
      case LoadBehavior.hourly:
        return 'ساعة';
      case LoadBehavior.cycleBased:
        return 'دورة/استخدام';
    }
  }

  String get nameStr {
    switch (this) {
      case LoadBehavior.hourly:
        return 'hourly';
      case LoadBehavior.cycleBased:
        return 'cycleBased';
    }
  }

  static LoadBehavior fromString(String val) {
    if (val.toLowerCase() == 'cyclebased' || val.toLowerCase() == 'cycle_based') {
      return LoadBehavior.cycleBased;
    }
    return LoadBehavior.hourly;
  }
}

/// Controllable Appliance (Layers 3 & 4) optimized by Knapsack OR Solver.
class ControllableAppliance {
  final String id;
  final String name;
  final ApplianceCategory category;
  final LoadBehavior behavior;
  final double powerWatt;
  final double kwhPerUnit; // kWh per 1 hour or per 1 cycle
  final int minUnits; // Minimum monthly units required by user
  final int maxUnits; // Maximum monthly units desired by user
  final int userRank; // 1-based user drag-and-drop priority (1 = highest)
  final String? brand;
  final String? modelCode;
  final bool isVerified;

  const ControllableAppliance({
    required this.id,
    required this.name,
    required this.category,
    required this.behavior,
    required this.powerWatt,
    required this.kwhPerUnit,
    this.minUnits = 0,
    required this.maxUnits,
    this.userRank = 1,
    this.brand,
    this.modelCode,
    this.isVerified = false,
  });

  /// Factory helper that automatically calculates kwhPerUnit if not provided.
  factory ControllableAppliance.create({
    required String id,
    required String name,
    required ApplianceCategory category,
    required LoadBehavior behavior,
    required double powerWatt,
    double? kwhPerUnit,
    int minUnits = 0,
    required int maxUnits,
    int userRank = 1,
    String? brand,
    String? modelCode,
    bool isVerified = false,
    double cycleDurationHours = 1.0,
  }) {
    final computedKwhPerUnit = kwhPerUnit ??
        (behavior == LoadBehavior.hourly
            ? powerWatt / 1000.0
            : (powerWatt * cycleDurationHours) / 1000.0);

    return ControllableAppliance(
      id: id,
      name: name,
      category: category,
      behavior: behavior,
      powerWatt: powerWatt,
      kwhPerUnit: computedKwhPerUnit,
      minUnits: minUnits,
      maxUnits: maxUnits,
      userRank: userRank,
      brand: brand,
      modelCode: modelCode,
      isVerified: isVerified,
    );
  }

  ControllableAppliance copyWith({
    String? id,
    String? name,
    ApplianceCategory? category,
    LoadBehavior? behavior,
    double? powerWatt,
    double? kwhPerUnit,
    int? minUnits,
    int? maxUnits,
    int? userRank,
    String? brand,
    String? modelCode,
    bool? isVerified,
  }) {
    return ControllableAppliance(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      behavior: behavior ?? this.behavior,
      powerWatt: powerWatt ?? this.powerWatt,
      kwhPerUnit: kwhPerUnit ?? this.kwhPerUnit,
      minUnits: minUnits ?? this.minUnits,
      maxUnits: maxUnits ?? this.maxUnits,
      userRank: userRank ?? this.userRank,
      brand: brand ?? this.brand,
      modelCode: modelCode ?? this.modelCode,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.nameStr,
        'behavior': behavior.nameStr,
        'power_watt': powerWatt,
        'kwh_per_unit': kwhPerUnit,
        'min_units': minUnits,
        'max_units': maxUnits,
        'user_rank': userRank,
        'brand': brand,
        'model_code': modelCode,
        'is_verified': isVerified,
      };

  factory ControllableAppliance.fromJson(Map<String, dynamic> json) {
    return ControllableAppliance(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['display_name_ar'] as String? ?? '',
      category: ApplianceCategoryExtension.fromString(
          json['category'] as String? ?? 'leisure'),
      behavior:
          LoadBehaviorExtension.fromString(json['behavior'] as String? ?? 'hourly'),
      powerWatt: (json['power_watt'] as num?)?.toDouble() ??
          ((json['kwh_per_unit'] as num?)?.toDouble() ?? 1.0) * 1000.0,
      kwhPerUnit: (json['kwh_per_unit'] as num).toDouble(),
      minUnits: json['min_units'] as int? ?? 0,
      maxUnits: json['max_units'] as int? ?? 60,
      userRank: json['user_rank'] as int? ?? 1,
      brand: json['brand'] as String?,
      modelCode: json['model_code'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory ControllableAppliance.fromJsonString(String source) =>
      ControllableAppliance.fromJson(jsonDecode(source) as Map<String, dynamic>);
}

/// Seed list of ~20 Built-in Egyptian Household Presets as fallback data.
class EgyptianAppliancePresets {
  static final List<ControllableAppliance> presets = [
    // 1. Air Conditioner 1.5 HP (تكييف 1.5 حصان)
    ControllableAppliance.create(
      id: 'ac_1_5hp',
      name: 'تكييف 1.5 حصان (بارد/ساخن)',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 1100.0,
      kwhPerUnit: 1.10,
      minUnits: 30,
      maxUnits: 180,
      brand: 'شارب / كاريير / تورنيدو',
    ),
    // 2. Air Conditioner 2.25 HP (تكييف 2.25 حصان)
    ControllableAppliance.create(
      id: 'ac_2_25hp',
      name: 'تكييف 2.25 حصان',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 1650.0,
      kwhPerUnit: 1.65,
      minUnits: 20,
      maxUnits: 150,
      brand: 'شارب / كاريير / ال جي',
    ),
    // 3. Air Conditioner 3 HP (تكييف 3 حصان)
    ControllableAppliance.create(
      id: 'ac_3hp',
      name: 'تكييف 3 حصان',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 2200.0,
      kwhPerUnit: 2.20,
      minUnits: 10,
      maxUnits: 120,
      brand: 'كاريير / جري',
    ),
    // 4. Electric Water Heater 50L (سخان مياه كهربائي 50 لتر)
    ControllableAppliance.create(
      id: 'water_heater_50l',
      name: 'سخان مياه كهربائي 50 لتر',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 1200.0,
      kwhPerUnit: 1.20,
      minUnits: 20,
      maxUnits: 90,
      brand: 'أوليمبيك / أريستون / فريش',
    ),
    // 5. Electric Water Heater 80L (سخان مياه كهربائي 80 لتر)
    ControllableAppliance.create(
      id: 'water_heater_80l',
      name: 'سخان مياه كهربائي 80 لتر',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 1500.0,
      kwhPerUnit: 1.50,
      minUnits: 30,
      maxUnits: 120,
      brand: 'أوليمبيك / تورنيدو',
    ),
    // 6. Automatic Washing Machine with Heater (غسالة ملابس أوتوماتيك مع سخان)
    ControllableAppliance.create(
      id: 'washing_machine_auto',
      name: 'غسالة ملابس فول أوتوماتيك',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1500.0,
      kwhPerUnit: 1.30, // ~1.3 kWh per wash cycle
      minUnits: 8,
      maxUnits: 30,
      brand: 'إل جي / زانوسي / سامسونج',
    ),
    // 7. Top Loading Washing Machine (غسالة فوق أوتوماتيك بدون سخان)
    ControllableAppliance.create(
      id: 'washing_machine_top',
      name: 'غسالة ملابس فوق أوتوماتيك',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 450.0,
      kwhPerUnit: 0.40,
      minUnits: 8,
      maxUnits: 30,
      brand: 'توشيبا / فريش',
    ),
    // 8. Dishwasher (غسالة أطباق)
    ControllableAppliance.create(
      id: 'dishwasher',
      name: 'غسالة أطباق 14 فرد',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1400.0,
      kwhPerUnit: 1.15,
      minUnits: 5,
      maxUnits: 30,
      brand: 'بيكو / بوش / تورنيدو',
    ),
    // 9. Electric Kettle (كاتل غلاية مياه)
    ControllableAppliance.create(
      id: 'kettle_electric',
      name: 'غلاية مياه كهربائية (كاتيل)',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1800.0,
      kwhPerUnit: 0.09, // 3 minutes boil
      minUnits: 20,
      maxUnits: 120,
      brand: 'ميانتا / تيفال / فريش',
    ),
    // 10. Microwave Oven (ميكروويف)
    ControllableAppliance.create(
      id: 'microwave',
      name: 'ميكروويف 25 لتر',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1000.0,
      kwhPerUnit: 0.08, // 5 min heating
      minUnits: 10,
      maxUnits: 90,
      brand: 'شارب / سامسونج / كينوود',
    ),
    // 11. Electric Oven (فرن كهربائي مدمج أو منفصل)
    ControllableAppliance.create(
      id: 'electric_oven',
      name: 'فرن كهربائي منزلي',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 2000.0,
      kwhPerUnit: 2.00,
      minUnits: 5,
      maxUnits: 40,
      brand: 'فريش / تورنيدو / تيفال',
    ),
    // 12. Air Fryer (قلاية هوائية)
    ControllableAppliance.create(
      id: 'air_fryer',
      name: 'قلاية هوائية (Air Fryer)',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1800.0,
      kwhPerUnit: 0.60, // 20 mins per cook
      minUnits: 5,
      maxUnits: 45,
      brand: 'فيليبس / تيفال / بلاك اند ديكر',
    ),
    // 13. Steam Clothes Iron (مكواة ملابس بخار)
    ControllableAppliance.create(
      id: 'clothes_iron',
      name: 'مكواة ملابس بخارية',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 1800.0,
      kwhPerUnit: 1.50,
      minUnits: 4,
      maxUnits: 20,
      brand: 'فيليبس / براون / تورنيدو',
    ),
    // 14. Vacuum Cleaner (مكنسة كهربائية)
    ControllableAppliance.create(
      id: 'vacuum_cleaner',
      name: 'مكنسة كهربائية',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 1600.0,
      kwhPerUnit: 1.60,
      minUnits: 4,
      maxUnits: 16,
      brand: 'باناسونيك / توشيبا / إل جي',
    ),
    // 15. Ceiling / Stand Fan (مروحة سقف أو عمود)
    ControllableAppliance.create(
      id: 'fan_stand',
      name: 'مروحة عمودية / سقف',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 65.0,
      kwhPerUnit: 0.065,
      minUnits: 60,
      maxUnits: 360,
      brand: 'توشيبا / فريش / عطا',
    ),
    // 16. Smart LED TV 55-65 Inch (شاشة تلفزيون ذكية)
    ControllableAppliance.create(
      id: 'smart_tv_55',
      name: 'شاشة تلفزيون سمارت 55-65 بوصة',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.hourly,
      powerWatt: 120.0,
      kwhPerUnit: 0.12,
      minUnits: 30,
      maxUnits: 240,
      brand: 'سامسونج / إل جي / توشيبا',
    ),
    // 17. Desktop PC / Gaming Rig (كمبيوتر مكتبي / جيمينج)
    ControllableAppliance.create(
      id: 'desktop_gaming_pc',
      name: 'كمبيوتر مكتبي / ألعاب',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.hourly,
      powerWatt: 350.0,
      kwhPerUnit: 0.35,
      minUnits: 15,
      maxUnits: 180,
      brand: 'مجمع / HP / Dell / Lenovo',
    ),
    // 18. Soundbar / Home Cinema (مسرح منزلي / ساوند بار)
    ControllableAppliance.create(
      id: 'soundbar',
      name: 'نظام صوتي / ساوند بار',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.hourly,
      powerWatt: 80.0,
      kwhPerUnit: 0.08,
      minUnits: 0,
      maxUnits: 90,
      brand: 'سامسونج / سوني / جيه بي إل',
    ),
    // 19. Water Dispenser (موزع مياه بارد وساخن)
    ControllableAppliance.create(
      id: 'water_dispenser',
      name: 'موزع مياه (كولمن ساخن/بارد)',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 500.0,
      kwhPerUnit: 0.40,
      minUnits: 20,
      maxUnits: 150,
      brand: 'بيرجين / فريش / تورنيدو',
    ),
    // 20. Espresso / Coffee Machine (ماكينة قهوة إسبريسو)
    ControllableAppliance.create(
      id: 'espresso_machine',
      name: 'ماكينة قهوة إسبريسو',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1350.0,
      kwhPerUnit: 0.07, // 3 min prep
      minUnits: 10,
      maxUnits: 90,
      brand: 'ديلونجي / نسبريسو / فيليبس',
    ),
  ];
}
