import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/create_ticket_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/notifications_screen.dart';
import '../screens/placeholder_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/ticket_chat_screen.dart';
import '../screens/ticket_detail_screen.dart';
import '../screens/tickets_list_screen.dart';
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
  static const notifications = '/notifications';

  static String ticketDetail(String id) => '/tickets/$id';
  static String ticketChat(String id) => '/chat/$id';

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
          // 1. Accueil
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.home, builder: (_, __) => const _HomeTab()),
          ]),

          // 2. Mes tickets (+ détail)
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.tickets,
              builder: (_, __) => const TicketsListScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => TicketDetailScreen(
                    ticketId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ]),

          // 3. FAQ
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.faq,
              builder: (_, __) => const PlaceholderScreen(
                title: 'FAQ',
                icon: Icons.help_outline,
              ),
            ),
          ]),

          // 4. Profil
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),

      // Plein écran, sans barre du bas
      GoRoute(
        path: AppRoutes.newTicket,
        builder: (_, __) => const CreateTicketScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (_, state) =>
            TicketChatScreen(ticketId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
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