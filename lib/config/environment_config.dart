import 'package:flutter/foundation.dart';

enum Environment { staging, production }

/// Build-time configuration, passed in with `--dart-define-from-file`
/// (`.env.staging` / `.env.production`) or `--dart-define`.
///
/// Keys:
/// - `APP_ENV`         `staging` (default) or `production`
/// - `SURVEY_API_URL`  survey backend, used by survey_kit
/// - `AUTH_API_URL`    login / token refresh API
/// - `ENABLE_LOGGING`  `true` to log every request and response
///
/// A key that is not given falls back to the value for `APP_ENV`, so a
/// build without any defines is a staging build.
class EnvironmentConfig {
  static const String _appEnv =
      String.fromEnvironment('APP_ENV', defaultValue: 'staging');
  static const String _surveyApiUrl = String.fromEnvironment('SURVEY_API_URL');
  static const String _authApiUrl = String.fromEnvironment('AUTH_API_URL');
  static const String _enableLogging = String.fromEnvironment('ENABLE_LOGGING');

  static Environment get environment =>
      _appEnv == 'production' ? Environment.production : Environment.staging;

  static bool isStaging() => environment == Environment.staging;
  static bool isProduction() => environment == Environment.production;

  /// Survey backend (survey_kit).
  static String get baseUrl => _surveyApiUrl.isNotEmpty
      ? _surveyApiUrl
      : isProduction()
          ? 'https://backend.autographa.io/survey'
          : 'https://backend.staging.autographa.io/survey';

  /// Auth API (login, token refresh).
  static String get baseUrl2 => _authApiUrl.isNotEmpty
      ? _authApiUrl
      : isProduction()
          ? 'https://api.autographa.io'
          : 'https://api.staging.autographa.io';

  static bool get enableLogging =>
      _enableLogging.isNotEmpty ? _enableLogging == 'true' : isStaging();

  /// Prints the configuration in debug builds.
  static void initialize() {
    debugPrint('Environment: ${environment.name}');
    debugPrint('Survey API: $baseUrl');
    debugPrint('Auth API: $baseUrl2');
  }
}
