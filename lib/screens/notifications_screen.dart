import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/app_notification.dart';
import '../providers/notification_provider.dart';

enum _Filter {
  toutes('Toutes'),
  nonLues('Non lues'),
  reponses('Réponses'),
  status('Status');

  final String label;
  const _Filter(this.label);
}

/// 10 - Notifications
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _Filter _filter = _Filter.toutes;

  List<AppNotification> _apply(List<AppNotification> all) => all
      .where((n) => switch (_filter) {
            _Filter.toutes => true,
            _Filter.nonLues => !n.read,
            _Filter.reponses => n.type == NotifType.reply,
            _Filter.status => n.type == NotifType.status,
          })
      .toList();

  static String _group(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(d.year, d.month, d.day)).inDays;
    if (diff <= 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    return 'Plus ancien';
  }

  static String _timeLabel(DateTime d) => switch (_group(d)) {
        "Aujourd'hui" => formatHour(d),
        'Hier' => 'Hier, ${formatHour(d)}',
        _ => formatDate(d),
      };

  void _open(AppNotification n) {
    context.read<NotificationProvider>().markRead(n.id);
    final id = n.ticketId;
    if (id == null || id.isEmpty) return;
    context.push(
      n.type == NotifType.reply
          ? AppRoutes.ticketChat(id)
          : AppRoutes.ticketDetail(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    final items = _apply(np.items);

    // Liste à plat : séparateurs (String) et notifications
    final entries = <Object>[];
    String? last;
    for (final n in items) {
      final g = _group(n.createdAt);
      if (g != last) {
        entries.add(g);
        last = g;
      }
      entries.add(n);
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -70,
            left: -80,
            child: Container(
              width: 230,
              height: 230,
              decoration: const BoxDecoration(
                color: AppColors.blob,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- En-tête ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 2,
                        shadowColor: AppColors.primary.withValues(alpha: 0.25),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.home),
                          child: const SizedBox(
                            width: 38,
                            height: 38,
                            child: Icon(Icons.chevron_left,
                                color: AppColors.primary, size: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: np.unreadCount == 0 ? null : np.markAllRead,
                        child: Text(
                          'Tout marquer comme lu',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: np.unreadCount == 0
                                ? AppColors.grey
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // --- Filtres ---
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final f in _Filter.values)
                        _FilterChip(
                          label: f.label,
                          selected: _filter == f,
                          onTap: () => setState(() => _filter = f),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // --- Contenu ---
                Expanded(child: _body(np, entries, items.isEmpty)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(NotificationProvider np, List<Object> entries, bool empty) {
    if (np.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(np.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red)),
        ),
      );
    }
    if (np.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (empty) return const _EmptyState();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        if (e is String) return _GroupSeparator(label: e);
        final n = e as AppNotification;
        return _NotifCard(
          notification: n,
          time: _timeLabel(n.createdAt),
          onTap: () => _open(n),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Composants
// ---------------------------------------------------------------------------

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: selected ? 14 : 12.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupSeparator extends StatelessWidget {
  final String label;
  const _GroupSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.blob,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final AppNotification notification;
  final String time;
  final VoidCallback onTap;
  const _NotifCard({
    required this.notification,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = notification;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: n.read ? null : const Color(0xFFF6F5FE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: n.read
                    ? AppColors.border
                    : AppColors.primary.withValues(alpha: 0.35),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.blob,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(n.type.icon, color: n.type.color, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                          if (!n.read) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.dark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 14, color: AppColors.dark),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.dark),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Icon(Icons.chevron_right,
                      color: AppColors.primary, size: 26),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 150,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.blob,
                    borderRadius: BorderRadius.circular(60),
                  ),
                ),
                const Icon(Icons.notifications_active,
                    color: Color(0xFFFFB820), size: 64),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Aucune notification pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Vous serez notifié dès qu'il y aura une nouvelle activité.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.dark),
            ),
          ],
        ),
      ),
    );
  }
}