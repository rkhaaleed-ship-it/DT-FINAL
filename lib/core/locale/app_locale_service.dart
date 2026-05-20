import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../session/app_state.dart';

/// Independent language surfaces — each keeps its own Arabic/English preference.
enum AppLocaleScope {
  shared,
  patient,
  doctorMobile,
  doctorDashboard,
}

/// Persists and applies locale per [AppLocaleScope] (patient ≠ doctor ≠ dashboard).
abstract final class AppLocaleService {
  static const _legacyKey = 'app_locale';
  static const _lastScopeKey = 'locale_last_scope';

  static String _keyFor(AppLocaleScope scope) => switch (scope) {
        AppLocaleScope.shared => 'locale_shared',
        AppLocaleScope.patient => 'locale_patient',
        AppLocaleScope.doctorMobile => 'locale_doctor_mobile',
        AppLocaleScope.doctorDashboard => 'locale_doctor_dashboard',
      };

  static Future<AppLocaleScope> loadBootScope() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(_lastScopeKey);
    if (last == null) return AppLocaleScope.shared;
    for (final scope in AppLocaleScope.values) {
      if (scope.name == last) return scope;
    }
    return AppLocaleScope.shared;
  }

  @Deprecated('Use loadBootScope()')
  static AppLocaleScope bootScope() => AppLocaleScope.shared;

  static bool isArabic(Locale locale) => locale.languageCode == 'ar';

  static Locale _localeFromCode(String? code) =>
      code == 'ar' ? const Locale('ar') : const Locale('en');

  /// Reads saved locale for [scope]. Migrates legacy global key on first access.
  static Future<Locale> loadLocale(AppLocaleScope scope) async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = prefs.getString(_keyFor(scope));
    if (scoped != null) return _localeFromCode(scoped);

    if (scope != AppLocaleScope.shared) {
      final legacy = prefs.getString(_legacyKey);
      if (legacy != null) {
        await prefs.setString(_keyFor(scope), legacy);
        return _localeFromCode(legacy);
      }
    }

    return const Locale('en');
  }

  static Future<void> setLanguage(
    BuildContext context, {
    required AppLocaleScope scope,
    required bool arabic,
  }) {
    return applyLocale(
      context,
      scope,
      arabic ? const Locale('ar') : const Locale('en'),
    );
  }

  /// User changed language inside [scope] settings — persist for that surface only.
  static Future<void> applyLocale(
    BuildContext context,
    AppLocaleScope scope,
    Locale locale,
  ) async {
    await context.setLocale(locale);
    if (!context.mounted) return;
    context.read<AppState>().setRtlLayout(isArabic(locale));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFor(scope), locale.languageCode);
    await prefs.setString(_lastScopeKey, scope.name);
  }

  /// Entering a surface — restore its saved language without touching other scopes.
  static Future<void> syncScope(BuildContext context, AppLocaleScope scope) async {
    final locale = await loadLocale(scope);
    if (!context.mounted) return;

    context.read<AppState>().setRtlLayout(isArabic(locale));
    if (context.locale.languageCode != locale.languageCode) {
      await context.setLocale(locale);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastScopeKey, scope.name);
  }

  static String scopeSubtitleKey(AppLocaleScope scope) => switch (scope) {
        AppLocaleScope.patient => 'Language saved for Patient app only.',
        AppLocaleScope.doctorMobile =>
          'Language saved for Doctor mobile app only.',
        AppLocaleScope.doctorDashboard =>
          'Language saved for Clinical dashboard only.',
        AppLocaleScope.shared =>
          'Applies to this device (Provider + Directionality).',
      };
}
