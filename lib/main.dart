import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'provider/auth_provider.dart';
import 'router/app_router.dart';
import 'utils/api_helper.dart';
import 'config/environment_config.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final String envName = const String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'production',
  );

  final env = envName == 'production'
      ? Environment.production
      : Environment.development;

  EnvironmentConfig.initialize(env: env);
  // apiCall();
  ApiHelper.initializeInterceptors();
  runApp(const MyApp());
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Survey state is provided by survey_kit's routes, not here.
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp.router(
        title: 'Autographa Survey',
        debugShowCheckedModeBanner: EnvironmentConfig.isDevelopment(),
        theme: ThemeData(
          primaryColor: Color(0XffDEAAFF),
          canvasColor: Color(0XffF9FAFB),
          scaffoldBackgroundColor: Color(0XffF9FAFB),
          useMaterial3: true,
          brightness: Brightness.light,
          fontFamily: GoogleFonts.figtree().fontFamily,
        ),
        // Using the router configuration
        routeInformationProvider: appRouter.routeInformationProvider,
        routeInformationParser: appRouter.routeInformationParser,
        routerDelegate: appRouter.routerDelegate,
      ),
    );
  }
}
