import 'package:material_ui/material_ui.dart' show Color;
import 'package:survey_kit/survey_kit.dart';

import '../utils/token_manager.dart';
import 'environment_config.dart';

// Top-level finals are initialised lazily on first use, which is after
// EnvironmentConfig.initialize() has run in main().
final surveyKitConfig = SurveyKitConfig(
  baseUrl: EnvironmentConfig.baseUrl,
  personId: TokenManager.getUserId,
  fontFamily: 'Figtree',
  colors: const SurveyColors(primary: Color(0xFFDEAAFF)),
  enableLogging: EnvironmentConfig.enableLogging,
);
