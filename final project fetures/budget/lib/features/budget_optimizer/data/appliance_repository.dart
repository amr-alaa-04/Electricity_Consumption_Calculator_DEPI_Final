import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models/appliance.dart';
import '../domain/models/household_baseline.dart';
import '../domain/models/tariff_config.dart';
import 'local_storage_service.dart';

/// Local-First / Cloud-Fallback Appliance Repository.
/// Combines SharedPreferences offline storage with Supabase cloud catalog sync.
class ApplianceRepository {
  final LocalStorageService localStore;
  final SupabaseClient? supabaseClient;

  ApplianceRepository({
    required this.localStore,
    this.supabaseClient,
  });

  /// Factory helper that attempts to resolve SupabaseClient if initialized,
  /// or returns null for pure offline mode.
  static Future<ApplianceRepository> create({
    LocalStorageService? localStore,
    SupabaseClient? client,
  }) async {
    final storage = localStore ?? await LocalStorageService.create();
    SupabaseClient? sb;
    if (client != null) {
      sb = client;
    } else {
      try {
        sb = Supabase.instance.client;
      } catch (_) {
        // Supabase not initialized or running in pure offline mode
        sb = null;
      }
    }
    return ApplianceRepository(localStore: storage, supabaseClient: sb);
  }

  // ==========================================
  // Household Baseline Operations
  // ==========================================

  Future<HouseholdBaseline> getHouseholdBaseline() async {
    return await localStore.loadBaseline();
  }

  Future<void> saveHouseholdBaseline(HouseholdBaseline baseline) async {
    await localStore.saveBaseline(baseline);
  }

  // ==========================================
  // User Home Appliances Operations
  // ==========================================

  Future<List<ControllableAppliance>> getMyAppliances() async {
    return await localStore.loadMyAppliances();
  }

  Future<void> saveMyAppliances(List<ControllableAppliance> appliances) async {
    await localStore.saveMyAppliances(appliances);
  }

  Future<void> addMyAppliance(ControllableAppliance appliance) async {
    final current = await localStore.loadMyAppliances();
    // Assign next rank
    final newRank = current.length + 1;
    final item = appliance.copyWith(userRank: newRank);
    current.add(item);
    await localStore.saveMyAppliances(current);
  }

  Future<void> updateMyAppliance(ControllableAppliance appliance) async {
    final current = await localStore.loadMyAppliances();
    final idx = current.indexWhere((a) => a.id == appliance.id);
    if (idx >= 0) {
      current[idx] = appliance;
      await localStore.saveMyAppliances(current);
    }
  }

  Future<void> removeMyAppliance(String id) async {
    final current = await localStore.loadMyAppliances();
    current.removeWhere((a) => a.id == id);
    // Re-index ranks
    for (int i = 0; i < current.length; i++) {
      current[i] = current[i].copyWith(userRank: i + 1);
    }
    await localStore.saveMyAppliances(current);
  }

  Future<void> reorderMyAppliances(int oldIndex, int newIndex) async {
    final current = await localStore.loadMyAppliances();
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);

    // Re-index user ranks 1..N
    for (int i = 0; i < current.length; i++) {
      current[i] = current[i].copyWith(userRank: i + 1);
    }
    await localStore.saveMyAppliances(current);
  }

  // ==========================================
  // Hybrid Catalog Search & Offline Cache
  // ==========================================

  /// Searches appliances catalog by brand, model code, or Arabic display name.
  /// 1. Searches local cache first.
  /// 2. If Supabase is available, queries Supabase using case-insensitive ilike.
  /// 3. Automatically caches fetched models locally.
  Future<List<ControllableAppliance>> searchCatalog(String query) async {
    final trimmed = query.trim().toLowerCase();
    final localModels = await localStore.loadCachedModels();

    // Filter local cache
    final localMatches = localModels.where((model) {
      if (trimmed.isEmpty) return true;
      final matchBrand = model.brand?.toLowerCase().contains(trimmed) ?? false;
      final matchModel =
          model.modelCode?.toLowerCase().contains(trimmed) ?? false;
      final matchName = model.name.toLowerCase().contains(trimmed);
      return matchBrand || matchModel || matchName;
    }).toList();

    // If no Supabase client or offline, return local results immediately
    if (supabaseClient == null || trimmed.isEmpty) {
      return localMatches;
    }

    try {
      // Supabase case-insensitive ilike filter
      final response = await supabaseClient!
          .from('appliances_catalog')
          .select()
          .or('brand.ilike.%$trimmed%,model_code.ilike.%$trimmed%,display_name_ar.ilike.%$trimmed%')
          .limit(25);

      final cloudModels = (response as List<dynamic>).map((row) {
        final map = row as Map<String, dynamic>;
        return ControllableAppliance(
          id: map['id']?.toString() ?? UniqueKey().toString(),
          name: map['display_name_ar'] as String? ?? 'جهاز غير مسمى',
          category: ApplianceCategoryExtension.fromString(
              map['category'] as String? ?? 'comfort'),
          behavior: LoadBehaviorExtension.fromString(
              map['behavior'] as String? ?? 'hourly'),
          powerWatt: (map['kwh_per_unit'] as num).toDouble() * 1000.0,
          kwhPerUnit: (map['kwh_per_unit'] as num).toDouble(),
          minUnits: 0,
          maxUnits: 60,
          brand: map['brand'] as String?,
          modelCode: map['model_code'] as String?,
          isVerified: map['is_verified'] as bool? ?? false,
        );
      }).toList();

      // Automatically cache fetched cloud models locally
      for (final model in cloudModels) {
        await localStore.appendCachedModel(model);
      }

      // Merge results avoiding duplicate IDs
      final mergedMap = <String, ControllableAppliance>{};
      for (final m in localMatches) {
        mergedMap[m.id] = m;
      }
      for (final m in cloudModels) {
        mergedMap[m.id] = m;
      }

      return mergedMap.values.toList();
    } catch (e) {
      debugPrint('Supabase catalog search error (offline fallback): $e');
      return localMatches;
    }
  }

  /// Contributes a newly scanned or custom user model to Supabase with is_verified = false,
  /// and persists it in local cache immediately.
  Future<void> contributeNewModel(ControllableAppliance appliance) async {
    // 1. Save in local cache first
    await localStore.appendCachedModel(appliance);

    // 2. If Supabase is available, upsert to appliances_catalog
    if (supabaseClient != null) {
      try {
        await supabaseClient!.from('appliances_catalog').upsert({
          'id': appliance.id,
          'brand': appliance.brand,
          'model_code': appliance.modelCode,
          'display_name_ar': appliance.name,
          'category': appliance.category.nameStr,
          'behavior': appliance.behavior.nameStr,
          'kwh_per_unit': appliance.kwhPerUnit,
          'is_verified': false,
        });
        debugPrint('Contributed model ${appliance.name} to Supabase successfully.');
      } catch (e) {
        debugPrint('Failed to contribute model to Supabase (offline fallback): $e');
      }
    }
  }

  // ==========================================
  // Tariff Synchronization
  // ==========================================

  /// Synchronizes tariff configuration from Supabase if a newer version is available.
  Future<TariffConfig> syncTariffConfig() async {
    final localTariff = await localStore.loadTariffConfig();

    if (supabaseClient == null) {
      return localTariff;
    }

    try {
      final response = await supabaseClient!
          .from('tariff_config')
          .select()
          .order('version', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        final cloudVersion = response['version'] as int? ?? 0;
        if (cloudVersion > localTariff.version) {
          final tiersRaw = response['tiers_json'];
          final tiersJson = tiersRaw is String ? jsonDecode(tiersRaw) : tiersRaw;
          final updatedTariff = TariffConfig.fromJson({
            'version': cloudVersion,
            'name': response['name'] as String? ?? 'Updated Tariff',
            'tiers': tiersJson,
          });

          await localStore.saveTariffConfig(updatedTariff);
          debugPrint('Updated local tariff config to version $cloudVersion');
          return updatedTariff;
        }
      }
    } catch (e) {
      debugPrint('Tariff sync skipped/failed (offline fallback): $e');
    }

    return localTariff;
  }
}
