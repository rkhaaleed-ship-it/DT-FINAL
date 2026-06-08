/// Build-time & feature flags (swap for Firebase / remote config later).
abstract final class AppConfig {
  /// Twin / AI engine labels shown in doctor AI screens.
  static const modelVersion = 'CKM-Twin Pro v3.2.1';
  static const twinBuildId = 'build-2026.04.27';

  /// Forecast cadence copy (matches product spec: vitals / labs).
  static const predictionScheduleVitals = 'Vitals forecast: every 12 h';
  static const predictionScheduleLabs = 'Labs & markers: every 6 h';

  /// Disable AI-heavy UI for safe demos (feature flag).
  static bool get enableAiSimulation =>
      const bool.fromEnvironment('ENABLE_AI', defaultValue: true);

  static bool get enableWhatIf =>
      const bool.fromEnvironment('ENABLE_WHATIF', defaultValue: true);

  /// Never log raw PHI in release (see [SafeLog]).
  static const logPhiInDebugOnly = true;

  /// Production release should set CKM_DISABLE_MOCK_FALLBACK=true at build time.
  static bool get productionSimulation =>
      const bool.fromEnvironment('CKM_DISABLE_MOCK_FALLBACK', defaultValue: false);

  /// Review/demo mode: local patient registry + mock AI/simulation without cloud.
  /// Set CKM_PRODUCTION=true at build time to require live Firebase/API.
  static bool get offlineReviewMode {
    const production = bool.fromEnvironment('CKM_PRODUCTION');
    if (production) return false;
    return const bool.fromEnvironment(
      'CKM_OFFLINE_REVIEW',
      defaultValue: true,
    );
  }
}
