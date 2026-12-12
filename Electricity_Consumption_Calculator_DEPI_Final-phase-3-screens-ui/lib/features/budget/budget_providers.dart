import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/datasources/budget_demo_data_source.dart';
import 'data/repositories/demo_budget_repository.dart';
import 'data/repositories/synced_budget_repository.dart';
import 'domain/entities/monthly_budget.dart';
import 'domain/repositories/budget_repository.dart';

/// عميل Supabase (يمكن عمل override له في الاختبارات).
final supabaseClientProvider = Provider<SupabaseClient>(
      (ref) => Supabase.instance.client,
);

/// يراقب تغيّر حالة تسجيل الدخول والخروج لحظيًا من Supabase.
final authUserStreamProvider = StreamProvider<User?>(
      (ref) {
    final client = ref.watch(supabaseClientProvider);
    return client.auth.onAuthStateChange.map(
          (authState) => authState.session?.user,
    );
  },
);

/// المستخدم الحالي (يأخذ من الستريم أولًا ثم يرجع للقيمة الحالية كاحتياط).
final currentBudgetUserProvider = Provider<User?>(
      (ref) {
    final client = ref.watch(supabaseClientProvider);
    return ref.watch(authUserStreamProvider).asData?.value ??
        client.auth.currentUser;
  },
);

/// Composition boundary for the current Budget data source.
final budgetDemoDataSourceProvider = Provider<BudgetDemoDataSource>(
      (ref) => const BudgetDemoDataSource(),
);

/// يوفر SharedPreferences عند تهيئتها في main.dart (أو عبر override في الاختبارات).
final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
      (ref) => SharedPreferences.getInstance(),
);

/// Presentation-facing repository dependency.
final budgetRepositoryProvider = Provider<BudgetRepository>(
      (ref) {
    ref.watch(currentBudgetUserProvider);
    final prefsAsync = ref.watch(sharedPreferencesProvider);
    final demoDataSource = ref.watch(budgetDemoDataSourceProvider);
    final supabaseClient = ref.watch(supabaseClientProvider);

    final prefs = prefsAsync.asData?.value;
    if (prefs != null) {
      return SyncedBudgetRepository(
        demoDataSource: demoDataSource,
        supabaseClient: supabaseClient,
        prefs: prefs,
      );
    }

    return DemoBudgetRepository(dataSource: demoDataSource);
  },
);

/// Loads the monthly budget through its domain repository contract.
final monthlyBudgetProvider = FutureProvider<MonthlyBudget>(
      (ref) {
    ref.watch(currentBudgetUserProvider);
    return ref.watch(budgetRepositoryProvider).getMonthlyBudget();
  },
);