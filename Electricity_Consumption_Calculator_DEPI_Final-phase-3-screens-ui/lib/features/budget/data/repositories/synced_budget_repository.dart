import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/budget_status_scenario.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_demo_data_source.dart';

final class SyncedBudgetRepository implements BudgetRepository {
  SyncedBudgetRepository({
    required this.demoDataSource,
    required this.supabaseClient,
    required this.prefs,
    this.monthKey = '2026-12',
  });

  final BudgetDemoDataSource demoDataSource;
  final SupabaseClient supabaseClient;
  final SharedPreferences prefs;
  final String monthKey;

  static const _cachePrefix = 'budget_cache_';
  static const _pendingSyncPrefix = 'budget_pending_sync_';

  String? get _userId => supabaseClient.auth.currentUser?.id;
  String _cacheKey(String scope) => '$_cachePrefix${scope}_$monthKey';
  String _pendingKey(String userId) => '$_pendingSyncPrefix${userId}_$monthKey';

  @override
  Future<MonthlyBudget> getMonthlyBudget() async {
    final userId = _userId;
    final scope = userId ?? 'guest';

    // 1. اقرأ من الكاش المحلي أولًا (Offline-first)
    final cachedMap = _readLocalMap(_cacheKey(scope));
    final MonthlyBudget? localBudget =
    cachedMap != null ? await _fromStorageMap(cachedMap) : null;

    // 2. لو في مستخدم مسجّل دخول، جرّب مزامنة المعلّق ثم سحب الأحدث من Supabase
    if (userId != null) {
      if (prefs.getBool(_pendingKey(userId)) == true && localBudget != null) {
        await pushBudgetToCloud(localBudget);
      }

      try {
        final remoteRow = await supabaseClient
            .from('user_budgets')
            .select()
            .eq('user_id', userId)
            .eq('month_key', monthKey)
            .maybeSingle();

        if (remoteRow != null) {
          final remoteBudget =
          await _fromSupabaseRow(remoteRow, fallback: localBudget);
          await _writeLocalMap(_cacheKey(userId), _toStorageMap(remoteBudget));
          return remoteBudget;
        }
      } catch (_) {
        // في حالة عدم توفر إنترنت، نكمل بالبيانات المحلية أو الـ demo
      }
    }

    if (localBudget != null) return localBudget;

    // 3. fallback مبدئي لو مفيش كاش بعد
    final fallbackBudget = await demoDataSource.getMonthlyBudget();
    await _writeLocalMap(_cacheKey(scope), _toStorageMap(fallbackBudget));
    return fallbackBudget;
  }

  /// يحفظ محليًا دائمًا، ولا يرفع لـ Supabase إلا للمستخدم المسجّل دخول.
  Future<void> saveBudget(MonthlyBudget budget) async {
    final userId = _userId;
    final scope = userId ?? 'guest';

    await _writeLocalMap(_cacheKey(scope), _toStorageMap(budget));

    if (userId == null) {
      throw StateError('يجب تسجيل الدخول لاستخدام ومزامنة البادجيت.');
    }

    await pushBudgetToCloud(budget);
  }

  Future<void> pushBudgetToCloud(MonthlyBudget budget) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      await supabaseClient.from('user_budgets').upsert(
        {
          'user_id': userId,
          'month_key': monthKey,
          'total_budget': budget.initialBudgetCapEgp,
          'allocations': _buildAllocations(budget),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'user_id,month_key',
      );
      await prefs.setBool(_pendingKey(userId), false);
    } catch (_) {
      await prefs.setBool(_pendingKey(userId), true);
      rethrow;
    }
  }

  Map<String, dynamic> _buildAllocations(MonthlyBudget budget) {
    return {
      'initial_status': budget.initialStatus.name,
      'scenarios_count': budget.scenarios.length,
      'settings': budget.settings.toJson(),
    };
  }

  Map<String, dynamic> _toStorageMap(MonthlyBudget budget) {
    return {
      'initialBudgetCapEgp': budget.initialBudgetCapEgp,
      'initialStatus': budget.initialStatus.name,
      'settings': budget.settings.toJson(),
    };
  }

  Future<MonthlyBudget> _fromStorageMap(Map<String, dynamic> map) async {
    final cap = (map['initialBudgetCapEgp'] as num?)?.toDouble();
    final statusName = map['initialStatus'] as String?;
    final settingsJson = map['settings'] is Map
        ? Map<String, dynamic>.from(map['settings'] as Map)
        : null;

    return _mergeWithDefaults(
      cap: cap,
      statusName: statusName,
      settingsJson: settingsJson,
    );
  }

  Future<MonthlyBudget> _fromSupabaseRow(
      Map<String, dynamic> row, {
        MonthlyBudget? fallback,
      }) async {
    final cap = (row['total_budget'] as num?)?.toDouble();
    final allocations = row['allocations'] is Map
        ? Map<String, dynamic>.from(row['allocations'] as Map)
        : <String, dynamic>{};
    final statusName = allocations['initial_status'] as String?;
    final settingsJson = allocations['settings'] is Map
        ? Map<String, dynamic>.from(allocations['settings'] as Map)
        : null;

    return _mergeWithDefaults(
      cap: cap,
      statusName: statusName,
      settingsJson: settingsJson,
      base: fallback,
    );
  }

  Future<MonthlyBudget> _mergeWithDefaults({
    double? cap,
    String? statusName,
    Map<String, dynamic>? settingsJson,
    MonthlyBudget? base,
  }) async {
    final template = base ?? await demoDataSource.getMonthlyBudget();

    final resolvedStatus = switch (statusName) {
      final name? => BudgetStatus.values.firstWhere(
            (s) => s.name == name,
        orElse: () => template.initialStatus,
      ),
      null => template.initialStatus,
    };

    final resolvedSettings = settingsJson != null
        ? budgetSettingsFromJson(settingsJson)
        : template.settings;

    return MonthlyBudget(
      initialBudgetCapEgp: cap ?? template.initialBudgetCapEgp,
      initialStatus: resolvedStatus,
      scenarios: template.scenarios,
      settings: resolvedSettings,
      endOfCycleProjection: template.endOfCycleProjection,
      householdSavingsTip: template.householdSavingsTip,
    );
  }

  Map<String, dynamic>? _readLocalMap(String key) {
    final raw = prefs.getString(key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  Future<void> _writeLocalMap(String key, Map<String, dynamic> value) async {
    await prefs.setString(key, jsonEncode(value));
  }
}