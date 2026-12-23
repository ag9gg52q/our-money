import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/application/auth_controller.dart';
import 'features/auth/data/user.dart';
import 'features/auth/presentation/finish_on_web_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/shell/app_shell.dart';

final _log = Logger('Router');

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const finishOnWeb = '/finish-on-web';
  static const home = '/home';
}

const _entryRoutes = {Routes.splash, Routes.login, Routes.finishOnWeb};

String? resolveRedirect(AsyncValue<User?> auth, String location) {
  final String target;
  if (auth.isLoading || auth.hasError) {
    target = Routes.splash;
  } else if (auth.value == null) {
    target = Routes.login;
  } else if (!auth.value!.hasRole) {
    target = Routes.finishOnWeb;
  } else if (_entryRoutes.contains(location)) {
    target = Routes.home;
  } else {
    target = location;
  }
  return target == location ? null : target;
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ValueNotifier<AsyncValue<User?>>(const AsyncLoading());
  ref.listen(
    authControllerProvider,
    (previous, next) => authState.value = next,
    fireImmediately: true,
  );
  ref.onDispose(authState.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: authState,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final target = resolveRedirect(authState.value, location);
      if (target != null) {
        _log.fine('$location → $target (${_describe(authState.value)})');
      }
      return target;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.finishOnWeb,
        builder: (context, state) => const FinishOnWebScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) => const HomeScreen(),
          ),
        ],
      ),
    ],
  );
});

String _describe(AsyncValue<User?> auth) {
  if (auth.isLoading) return 'se verifică sesiunea';
  if (auth.hasError) return 'eroare la verificare';
  final user = auth.value;
  if (user == null) return 'nelogat';
  return user.hasRole
      ? 'user ${user.id}, rol ${user.role}'
      : 'user ${user.id}, fără rol';
}
