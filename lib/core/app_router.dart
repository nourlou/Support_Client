import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/welcome_screen.dart';

class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot-password';
  static const home = '/home';

  static const authRoutes = [welcome, login, register, forgot];
}

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // 1. Firebase vérifie encore la session
      if (auth.initializing) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final inAuth = AppRoutes.authRoutes.contains(loc);

      // 2. Non connecté : seulement les écrans d'authentification
      if (!auth.isAuthenticated) {
        return inAuth ? null : AppRoutes.welcome;
      }

      // 3. Connecté : on quitte splash / écrans d'auth
      if (inAuth || loc == AppRoutes.splash) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(path: AppRoutes.welcome, builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.forgot, builder: (_, __) => const ForgotPasswordScreen()),
      // Placeholder : sera remplacé par dashboard_screen / admin_dashboard_screen
      GoRoute(
        path: AppRoutes.home,
        builder: (context, __) {
          final user = auth.user;
          return Scaffold(
            appBar: AppBar(
              title: Text('Accueil (${user?.role.label ?? ''})'),
              actions: [
                IconButton(icon: const Icon(Icons.logout), onPressed: auth.logout),
              ],
            ),
            body: Center(child: Text('Bienvenue ${user?.name ?? ''}')),
          );
        },
      ),
    ],
  );
}