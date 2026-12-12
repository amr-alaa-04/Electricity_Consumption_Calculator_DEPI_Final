import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/database/app_database_scope.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/secure_key_value_store.dart';

/// Authenticated user profile stored locally on the device.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: (json['id'] as String?) ??
            ((json['email'] as String?)?.isNotEmpty == true
                ? (json['email'] as String)
                : 'local_user'),
        fullName: (json['fullName'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
      );
}

/// Manages authentication state (Supabase Auth / local fallback vs. Guest mode)
/// using GetX, with per-session token persistence and database isolation.
class AuthController extends GetxController {
  AuthController({KeyValueStore? store})
      : _store = store ??
            const SecureKeyValueStore(
              FlutterSecureStorage(
                aOptions: AndroidOptions(resetOnError: true),
                iOptions: IOSOptions(
                  accessibility: KeychainAccessibility.first_unlock_this_device,
                ),
              ),
            );

  static const _sessionKey = 'auth_current_session_v1';
  static const _accountsKey = 'auth_registered_accounts_v1';

  final KeyValueStore _store;

  final isAuthenticated = false.obs;
  final isGuest = false.obs;
  final isLoading = false.obs;
  final currentUser = Rxn<AuthUser>();
  final errorMessage = RxnString();

  bool get canAccessBudget => isAuthenticated.value && !isGuest.value;

  String get currentScopeId =>
      canAccessBudget && currentUser.value != null
          ? currentUser.value!.id
          : 'guest';

  sb.SupabaseClient? get _supabase {
    try {
      return sb.Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Restores a previously persisted Supabase or local session on startup.
  Future<void> restoreSession() async {
    final client = _supabase;
    if (client != null) {
      final session = client.auth.currentSession;
      final sbUser = session?.user ?? client.auth.currentUser;
      if (session != null && sbUser != null) {
        final user = _fromSupabaseUser(sbUser);
        currentUser.value = user;
        isAuthenticated.value = true;
        isGuest.value = false;
        return;
      }
    }

    try {
      final raw = await _store.read(_sessionKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      currentUser.value = AuthUser.fromJson(decoded);
      isAuthenticated.value = true;
      isGuest.value = false;
    } catch (_) {
      // Ignore corrupt session data and start unauthenticated.
    }
  }

  /// Signs in with email or phone number and password.
  Future<bool> login({
    required String identifier,
    required String password,
    bool rememberMe = true,
  }) async {
    errorMessage.value = null;
    final trimmedId = identifier.trim();
    if (trimmedId.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please enter your email/phone and password.';
      return false;
    }

    isLoading.value = true;
    try {
      final client = _supabase;
      if (client != null) {
        final isEmail = trimmedId.contains('@');
        final response = await client.auth.signInWithPassword(
          email: isEmail ? trimmedId : null,
          phone: isEmail ? null : trimmedId,
          password: password,
        );
        final sbUser = response.user;
        if (sbUser == null) {
          errorMessage.value = 'Sign in failed. Please check your credentials.';
          return false;
        }
        final user = _fromSupabaseUser(sbUser);
        await _setAuthenticated(user, rememberMe: rememberMe);
        await AppDatabaseScope.switchScope(user.id);
        return true;
      }

      // Local fallback when Supabase is not configured (e.g. offline/tests).
      final accounts = await _loadAccounts();
      final normalizedId = trimmedId.toLowerCase();

      Map<String, dynamic>? matched;
      for (final account in accounts) {
        final email = (account['email'] as String? ?? '').toLowerCase();
        final phone = (account['phone'] as String? ?? '').toLowerCase();
        if (email == normalizedId || phone == normalizedId) {
          matched = account;
          break;
        }
      }

      if (matched != null) {
        final storedPassword = matched['password'] as String? ?? '';
        if (storedPassword != password) {
          errorMessage.value = 'Incorrect password. Please try again.';
          return false;
        }
        final user = AuthUser.fromJson(matched);
        await _setAuthenticated(user, rememberMe: rememberMe);
        await AppDatabaseScope.switchScope(user.id);
        return true;
      }

      if (password.length < 4) {
        errorMessage.value = 'Password must be at least 4 characters.';
        return false;
      }

      final isEmail = trimmedId.contains('@');
      final derivedName = isEmail ? trimmedId.split('@').first : 'User';
      final user = AuthUser(
        id: normalizedId,
        fullName: derivedName.isEmpty ? 'User' : derivedName,
        email: isEmail ? trimmedId : '',
        phone: isEmail ? '' : trimmedId,
      );
      await _setAuthenticated(user, rememberMe: rememberMe);
      await AppDatabaseScope.switchScope(user.id);
      return true;
    } on sb.AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Registers a new account in Supabase (or local fallback) and signs in.
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    errorMessage.value = null;
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();

    if (trimmedName.isEmpty ||
        trimmedEmail.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      errorMessage.value = 'Please fill in all required fields.';
      return false;
    }
    if (!trimmedEmail.contains('@')) {
      errorMessage.value = 'Please enter a valid email address.';
      return false;
    }
    if (password.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters.';
      return false;
    }
    if (password != confirmPassword) {
      errorMessage.value = 'Passwords do not match.';
      return false;
    }

    isLoading.value = true;
    try {
      final client = _supabase;
      if (client != null) {
        final response = await client.auth.signUp(
          email: trimmedEmail,
          password: password,
          data: {
            'full_name': trimmedName,
            if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
          },
        );
        final sbUser = response.user;
        if (sbUser == null) {
          errorMessage.value = 'Unable to create account. Please try again.';
          return false;
        }
        if (response.session == null) {
          errorMessage.value =
              'Account created. Please verify your email, then log in.';
          return false;
        }
        final user = _fromSupabaseUser(
          sbUser,
          fallbackName: trimmedName,
          fallbackPhone: trimmedPhone,
        );
        await _setAuthenticated(user, rememberMe: true);
        await AppDatabaseScope.switchScope(user.id);
        return true;
      }

      // Local fallback when Supabase is not configured.
      final accounts = await _loadAccounts();
      final normalizedEmail = trimmedEmail.toLowerCase();
      final exists = accounts.any(
        (a) => (a['email'] as String? ?? '').toLowerCase() == normalizedEmail,
      );
      if (exists) {
        errorMessage.value = 'An account with this email already exists.';
        return false;
      }

      final newAccount = {
        'id': normalizedEmail,
        'fullName': trimmedName,
        'email': trimmedEmail,
        'phone': trimmedPhone,
        'password': password,
      };
      accounts.add(newAccount);
      await _store.write(_accountsKey, jsonEncode(accounts));

      final user = AuthUser(
        id: normalizedEmail,
        fullName: trimmedName,
        email: trimmedEmail,
        phone: trimmedPhone,
      );
      await _setAuthenticated(user, rememberMe: true);
      await AppDatabaseScope.switchScope(user.id);
      return true;
    } on sb.AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to create account. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Enters the app in Guest Mode without signing in, isolated to Guest DB.
  Future<void> enterGuestMode() async {
    errorMessage.value = null;
    try {
      await _supabase?.auth.signOut();
    } catch (_) {}
    isAuthenticated.value = false;
    isGuest.value = true;
    currentUser.value = null;
    try {
      await _store.delete(_sessionKey);
    } catch (_) {}
    await AppDatabaseScope.switchScope('guest');
  }

  /// Signs out of the current session (or exits Guest Mode) and resets DB scope.
  Future<void> logout() async {
    errorMessage.value = null;
    try {
      await _supabase?.auth.signOut();
    } catch (_) {}
    isAuthenticated.value = false;
    isGuest.value = false;
    currentUser.value = null;
    try {
      await _store.delete(_sessionKey);
    } catch (_) {}
    await AppDatabaseScope.switchScope('guest');
  }

  AuthUser _fromSupabaseUser(
    sb.User sbUser, {
    String fallbackName = '',
    String fallbackPhone = '',
  }) {
    final metadata = sbUser.userMetadata ?? const <String, dynamic>{};
    final fullName = (metadata['full_name'] as String?)?.trim();
    final phone = (metadata['phone'] as String?)?.trim() ?? sbUser.phone ?? '';
    final email = sbUser.email ?? '';
    final derivedName = (fullName != null && fullName.isNotEmpty)
        ? fullName
        : (fallbackName.isNotEmpty
            ? fallbackName
            : (email.isNotEmpty ? email.split('@').first : 'User'));
    return AuthUser(
      id: sbUser.id,
      fullName: derivedName,
      email: email,
      phone: phone.isNotEmpty ? phone : fallbackPhone,
    );
  }

  Future<void> _setAuthenticated(
    AuthUser user, {
    required bool rememberMe,
  }) async {
    currentUser.value = user;
    isAuthenticated.value = true;
    isGuest.value = false;
    if (rememberMe) {
      try {
        await _store.write(_sessionKey, jsonEncode(user.toJson()));
      } catch (_) {}
    } else {
      try {
        await _store.delete(_sessionKey);
      } catch (_) {}
    }
  }

  Future<List<Map<String, dynamic>>> _loadAccounts() async {
    try {
      final raw = await _store.read(_accountsKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}
