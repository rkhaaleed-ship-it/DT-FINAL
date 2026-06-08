import 'app_config.dart';

/// Azure / CKM backend endpoints (override at build time with --dart-define).
abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'CKM_API_BASE_URL',
    defaultValue: 'https://ckm-twin-api.azurewebsites.net',
  );

  static const simulatePath = String.fromEnvironment(
    'CKM_SIMULATE_PATH',
    defaultValue: '/api/simulate',
  );

  static const snapshotPath = String.fromEnvironment(
    'CKM_SNAPSHOT_PATH',
    defaultValue: '/api/snapshot',
  );

  /// Optional — set when Azure BFF requires Bearer auth.
  static const bearerToken = String.fromEnvironment(
    'CKM_API_BEARER_TOKEN',
    defaultValue: '',
  );

  static const requestTimeout = Duration(seconds: 45);

  static bool get isConfigured => baseUrl.trim().isNotEmpty;

  static Map<String, String> get jsonHeaders {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = bearerToken.trim();
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Release builds never use simulation mock fallback unless explicitly enabled.
  static bool get useMockSimulationFallback {
    if (AppConfig.offlineReviewMode) return true;

    const allow = bool.fromEnvironment('CKM_ALLOW_MOCK_FALLBACK');
    if (allow) return true;

    const deny = bool.fromEnvironment('CKM_DISABLE_MOCK_FALLBACK');
    if (deny) return false;

    return false;
  }

  static Uri simulateUri() => Uri.parse('$baseUrl$simulatePath');

  static Uri snapshotUri() => Uri.parse('$baseUrl$snapshotPath');
}
