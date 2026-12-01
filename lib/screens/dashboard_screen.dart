import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:support_client/widgets/ticket_card.dart';
import '../providers/settings_provider.dart';
import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/stat_widget.dart';
import '../providers/notification_provider.dart';
/// 05 - Accueil Client (Dashboard)
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final tp = context.watch<TicketProvider>();
    final name = user?.name.trim() ?? '';
    final firstName = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
    final unread = context.watch<NotificationProvider>().unreadCount;
    final notifOn = context.watch<SettingsProvider>().notificationsEnabled;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          // --- En-tête ---
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initials(name),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, $firstName 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.dark,
                      ),
                    ),
                    const Text(
                      'Comment pouvons-nous vous aider ?',
                      style: TextStyle(fontSize: 12, color: AppColors.dark),
                    ),
                  ],
                ),
              ),
                          IconButton(
                onPressed: () => context.push(AppRoutes.notifications),
                icon: Badge(
                    isLabelVisible: notifOn && unread > 0,
                  label: Text(unread > 9 ? '9+' : '$unread'),
                  child: const Icon(Icons.notifications,
                      color: AppColors.primary, size: 28),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // --- Statistiques ---
          Row(
            children: [
              Expanded(
                child: StatWidget(
                  icon: Icons.description_outlined,
                  color: TicketStatus.nouveau.color,
                  count: tp.countOf(TicketStatus.nouveau),
                  label: 'Nouveau',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatWidget(
                  icon: Icons.access_time,
                  color: TicketStatus.enCours.color,
                  count: tp.countOf(TicketStatus.enCours),
                  label: 'En Cours',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatWidget(
                  icon: Icons.check,
                  color: TicketStatus.resolu.color,
                  count: tp.countOf(TicketStatus.resolu),
                  label: 'Résolu',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatWidget(
                  icon: Icons.lock,
                  color: TicketStatus.ferme.color,
                  count: tp.countOf(TicketStatus.ferme),
                  label: 'Fermé',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- Bouton Nouveau ticket ---
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => context.push(AppRoutes.newTicket),
              icon: const Icon(Icons.add, size: 22),
              label: const Text(
                'Nouveau ticket',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Tickets récents ---
          Row(
            children: [
              const Icon(Icons.confirmation_number_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Tickets récents',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => context.go(AppRoutes.tickets),
                child: const Text(
                  'Voir tout →',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (tp.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                tp.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (tp.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (tp.recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text(
                "Aucun ticket pour le moment.\nCréez votre premier ticket !",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.grey),
              ),
            )
          else
                        ...tp.recent.map((t) => TicketCard(
                  ticket: t,
                  onTap: () => context.go(AppRoutes.ticketDetail(t.id)),
                )),
        ],
      ),
    );
  }
}