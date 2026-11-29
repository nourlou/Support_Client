import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/create_ticket_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/placeholder_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/welcome_screen.dart';

class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot-password';
  static const home = '/home';
  static const tickets = '/tickets';
  static const faq = '/faq';
  static const profile = '/profile';
  static const newTicket = '/new-ticket';

  static const authRoutes = [welcome, login, register, forgot];
}

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      if (auth.initializing) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final inAuth = AppRoutes.authRoutes.contains(loc);

      if (!auth.isAuthenticated) {
        return inAuth ? null : AppRoutes.welcome;
      }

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

      // Écrans avec barre de navigation du bas
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.home, builder: (_, __) => const _HomeTab()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.tickets,
              builder: (_, __) => const PlaceholderScreen(
                title: 'Mes tickets',
                icon: Icons.confirmation_number_outlined,
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.faq,
              builder: (_, __) => const PlaceholderScreen(
                title: 'FAQ',
                icon: Icons.help_outline,
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),

      // Plein écran, sans barre du bas
      GoRoute(path: AppRoutes.newTicket, builder: (_, __) => const CreateTicketScreen()),
    ],
  );
}

/// Onglet Accueil : dashboard client, ou espace support (à venir).
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isSupport) {
      return const PlaceholderScreen(
        title: 'Espace Support',
        icon: Icons.support_agent,
        subtitle: 'Le tableau de bord admin arrive bientôt.',
      );
    }
    return const DashboardScreen();
  }
}