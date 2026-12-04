import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:survey_kit/survey_kit.dart';

import '../config/survey_kit_setup.dart';
import '../provider/auth_provider.dart';
import '../view/home_screen.dart';
import '../view/login_screen.dart';

class ScreenPaths {
  static const String splash = '/';
  static const String login = '/login';

  /// Survey list; the survey pages live under it (see SurveyKit.routes).
  static const String home = '/home';
}

final appRouter = GoRouter(
  initialLocation: ScreenPaths.splash,
  debugLogDiagnostics: true,
  // Add redirect timeout to prevent the app from getting stuck
  redirectLimit: 5,
  routes: [
    GoRoute(
      path: ScreenPaths.splash,
      redirect: (_, _) => ScreenPaths.login,
    ),
    GoRoute(
      path: ScreenPaths.login,
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    SurveyKit.routes(
      config: surveyKitConfig,
      basePath: ScreenPaths.home,
      listPageBuilder: (context, surveyList) => HomeScreen(body: surveyList),
    ),
  ],
  errorBuilder: (context, state) => const PageNotFound(),
  redirect: handleRedirect,
);

class PageNotFound extends StatelessWidget {
  const PageNotFound({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Page not found',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(ScreenPaths.login),
              child: const Text('Go to Login'),
            ),
            TextButton(
                onPressed: () {
                  final authProvider =
                      Provider.of<AuthProvider>(context, listen: false);
                  authProvider.logout();
                },
                child: const Text('Logout'))
          ],
        ),
      ),
    );
  }
}

String? get initialDeeplink => _initialDeeplink;
String? _initialDeeplink;

Future<String?> handleRedirect(
    BuildContext context, GoRouterState state) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  await authProvider.initAuthState();
  final bool isUserSignedIn = authProvider.isAuthenticated;
  debugPrint('handleRedirect called');
  debugPrint('isUserSignedIn: $isUserSignedIn');
  debugPrint('state.uri.path: ${state.uri.path}');

  // Always redirect from splash to login
  if (state.uri.path == ScreenPaths.splash) {
    debugPrint('Redirecting from splash to login');
    return ScreenPaths.login;
  }

  // If not logged in and not on login page, go to login
  if (state.uri.path != ScreenPaths.login && !isUserSignedIn) {
    debugPrint('Redirecting from ${state.uri.path} to ${ScreenPaths.login}.');
    _initialDeeplink ??= state.uri.toString();
    return ScreenPaths.login;
  }

  // If logged in and on login page, go to home
  if (isUserSignedIn && state.uri.path == ScreenPaths.login) {
    debugPrint('Redirecting from ${state.uri.path} to ${ScreenPaths.home}');
    return ScreenPaths.home;
  }

  debugPrint('No redirect needed');
  return null;
}
