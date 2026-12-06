import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/appliance.dart';
import '../domain/models/household_baseline.dart';
import '../domain/models/tariff_config.dart';

/// Local Storage Service for 100% offline persistence of energy optimizer data.
class LocalStorageService {
  static const String keyBaseline = 'budget_optimizer_baseline';
  static const String keyMyAppliances = 'budget_optimizer_my_appliances';
  static const String keyCachedModels = 'budget_optimizer_cached_models';
  static const String keyTariffConfig = 'budget_optimizer_tariff_config';
  static const String keyMonthlyBudget = 'budget_optimizer_monthly_budget';
  static const String keyCurrentMeter = 'budget_optimizer_current_meter';
  static const String keyIsAutoSmart = 'budget_optimizer_is_auto_smart';

  final SharedPreferences? _prefs;

  LocalStorageService([this._prefs]);

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  // ---- Baseline ----
  Future<HouseholdBaseline> loadBaseline() async {
    final raw = _prefs?.getString(keyBaseline);
    if (raw == null || raw.isEmpty) {
      return const HouseholdBaseline();
    }
    try {
      return HouseholdBaseline.fromJsonString(raw);
    } catch (_) {
      return const HouseholdBaseline();
    }
  }

  Future<void> saveBaseline(HouseholdBaseline baseline) async {
    await _prefs?.setString(keyBaseline, baseline.toJsonString());
  }

  // ---- My Home Appliances ----
  Future<List<ControllableAppliance>> loadMyAppliances() async {
    final raw = _prefs?.getString(keyMyAppliances);
    if (raw == null || raw.isEmpty) {
      // Seed with initial default appliances if first time
      return _initialDefaultAppliances;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ControllableAppliance.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _initialDefaultAppliances;
    }
  }

  Future<void> saveMyAppliances(List<ControllableAppliance> appliances) async {
    final raw = jsonEncode(appliances.map((a) => a.toJson()).toList());
    await _prefs?.setString(keyMyAppliances, raw);
  }

  // ---- Cached Catalog Models ----
  Future<List<ControllableAppliance>> loadCachedModels() async {
    final raw = _prefs?.getString(keyCachedModels);
    if (raw == null || raw.isEmpty) {
      return EgyptianAppliancePresets.presets;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final models = list
          .map((e) => ControllableAppliance.fromJson(e as Map<String, dynamic>))
          .toList();

      // Merge with default presets if any missing
      final existingIds = models.map((m) => m.id).toSet();
      for (final preset in EgyptianAppliancePresets.presets) {
        if (!existingIds.contains(preset.id)) {
          models.add(preset);
        }
      }
      return models;
    } catch (_) {
      return EgyptianAppliancePresets.presets;
    }
  }

  Future<void> saveCachedModels(List<ControllableAppliance> models) async {
    final raw = jsonEncode(models.map((m) => m.toJson()).toList());
    await _prefs?.setString(keyCachedModels, raw);
  }

  Future<void> appendCachedModel(ControllableAppliance model) async {
    final current = await loadCachedModels();
    final index = current.indexWhere((m) => m.id == model.id);
    if (index >= 0) {
      current[index] = model;
    } else {
      current.add(model);
    }
    await saveCachedModels(current);
  }

  // ---- Tariff Config ----
  Future<TariffConfig> loadTariffConfig() async {
    final raw = _prefs?.getString(keyTariffConfig);
    if (raw == null || raw.isEmpty) {
      return TariffConfig.defaultEgyptianResidential;
    }
    try {
      return TariffConfig.fromJsonString(raw);
    } catch (_) {
      return TariffConfig.defaultEgyptianResidential;
    }
  }

  Future<void> saveTariffConfig(TariffConfig config) async {
    await _prefs?.setString(keyTariffConfig, config.toJsonString());
  }

  // ---- Budget & Settings ----
  double loadMonthlyBudget({double defaultVal = 350.0}) {
    return _prefs?.getDouble(keyMonthlyBudget) ?? defaultVal;
  }

  Future<void> saveMonthlyBudget(double val) async {
    await _prefs?.setDouble(keyMonthlyBudget, val);
  }

  double loadCurrentMeter({double defaultVal = 0.0}) {
    return _prefs?.getDouble(keyCurrentMeter) ?? defaultVal;
  }

  Future<void> saveCurrentMeter(double val) async {
    await _prefs?.setDouble(keyCurrentMeter, val);
  }

  bool loadIsAutoSmart({bool defaultVal = true}) {
    return _prefs?.getBool(keyIsAutoSmart) ?? defaultVal;
  }

  Future<void> saveIsAutoSmart(bool val) async {
    await _prefs?.setBool(keyIsAutoSmart, val);
  }

  static final List<ControllableAppliance> _initialDefaultAppliances = [
    // 1. Water Heater (Essential)
    ControllableAppliance.create(
      id: 'default_water_heater',
      name: 'سخان مياه كهربائي 50 لتر',
      category: ApplianceCategory.essential,
      behavior: LoadBehavior.hourly,
      powerWatt: 1200.0,
      kwhPerUnit: 1.20,
      minUnits: 25,
      maxUnits: 90,
      userRank: 1,
      brand: 'أوليمبيك',
    ),
    // 2. Air Conditioner (Comfort)
    ControllableAppliance.create(
      id: 'default_ac_living',
      name: 'تكييف الصالة 1.5 حصان',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      powerWatt: 1100.0,
      kwhPerUnit: 1.10,
      minUnits: 15,
      maxUnits: 120,
      userRank: 2,
      brand: 'شارب',
    ),
    // 3. Washing Machine (Comfort)
    ControllableAppliance.create(
      id: 'default_washing_machine',
      name: 'غسالة ملابس أوتوماتيك',
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1500.0,
      kwhPerUnit: 1.30,
      minUnits: 8,
      maxUnits: 24,
      userRank: 3,
      brand: 'زانوسي',
    ),
    // 4. Smart TV (Leisure)
    ControllableAppliance.create(
      id: 'default_tv',
      name: 'تلفزيون ذكي 55 بوصة',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.hourly,
      powerWatt: 120.0,
      kwhPerUnit: 0.12,
      minUnits: 20,
      maxUnits: 180,
      userRank: 4,
      brand: 'سامسونج',
    ),
    // 5. Electric Kettle (Leisure)
    ControllableAppliance.create(
      id: 'default_kettle',
      name: 'غلاية مياه كهربائية (كاتيل)',
      category: ApplianceCategory.leisure,
      behavior: LoadBehavior.cycleBased,
      powerWatt: 1800.0,
      kwhPerUnit: 0.09,
      minUnits: 15,
      maxUnits: 90,
      userRank: 5,
      brand: 'ميانتا',
    ),
  ];
}
