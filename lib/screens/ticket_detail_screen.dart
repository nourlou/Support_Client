import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/auth_background.dart';
import '../widgets/dashed_border.dart';
import '../widgets/status_badge.dart';

/// 08 - Détail du ticket
class TicketDetailScreen extends StatelessWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TicketProvider>();
    final uid = context.watch<AuthProvider>().user?.id;
    final ticket = tp.byId(ticketId);

    return Scaffold(
      body: AuthBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- En-tête ---
              Row(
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
                          : context.go(AppRoutes.tickets),
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Icon(Icons.chevron_left,
                            color: AppColors.primary, size: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Détail du ticket',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              if (ticket == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: tp.isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Ticket introuvable.',
                            style: TextStyle(color: AppColors.grey)),
                  ),
                )
              else ...[
                _HeaderCard(ticket: ticket),
                _DescriptionCard(text: ticket.description),
                _AttachmentsCard(ticketId: ticket.id),
                _HistoryCard(ticket: ticket, currentUid: uid),
                const SizedBox(height: 6),
                              SizedBox(
                  width: double.infinity,   // ← AJOUTER : le bouton prend toute la largeur
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO (étape suivante) : fil de discussion du ticket
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Discussion : bientôt')),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline, size: 22),
                    label: const Text(
                      'Envoyer un message',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Briques communes
// ---------------------------------------------------------------------------

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SectionTitle(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Carte d'en-tête : référence, statut, titre, catégorie, date, priorité
// ---------------------------------------------------------------------------

class _HeaderCard extends StatelessWidget {
  final Ticket ticket;
  const _HeaderCard({required this.ticket});

  static String _priorityLabel(TicketPriority p) => switch (p) {
        TicketPriority.haute => 'Haute',
        TicketPriority.moyenne => 'Moyenne',
        TicketPriority.basse => 'Basse',
      };

  static Color _priorityBg(TicketPriority p) => switch (p) {
        TicketPriority.haute => const Color(0xFFFAC5A5),
        TicketPriority.moyenne => const Color(0xFFFFD6A8),
        TicketPriority.basse => const Color(0xFF9BEBA9),
      };

  static IconData _priorityIcon(TicketPriority p) => switch (p) {
        TicketPriority.haute => Icons.error,
        TicketPriority.moyenne => Icons.remove_circle,
        TicketPriority.basse => Icons.arrow_circle_down,
      };

  @override
  Widget build(BuildContext context) {
    final p = ticket.priority;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.blob,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  TicketCategory.icon(ticket.category),
                  color: AppColors.dark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.blob,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ticket.reference,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        const Spacer(),
                        StatusBadge(status: ticket.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ticket.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.folder_outlined,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            ticket.category,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 16,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          color: AppColors.border,
                        ),
                        const Icon(Icons.calendar_today_outlined,
                            size: 15, color: AppColors.dark),
                        const SizedBox(width: 4),
                        Text(
                          formatDate(ticket.createdAt),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _priorityBg(p),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_priorityIcon(p), size: 18, color: p.color),
                const SizedBox(width: 6),
                Text(
                  'Priorité : ${_priorityLabel(p)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: p.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Description
// ---------------------------------------------------------------------------

class _DescriptionCard extends StatelessWidget {
  final String text;
  const _DescriptionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(Icons.description_outlined, 'Description'),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.dark,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pièces jointes (sous-collection tickets/{id}/attachments)
// ---------------------------------------------------------------------------

class _Attachment {
  final String name;
  final String mimeType;
  final Uint8List bytes;

  const _Attachment({
    required this.name,
    required this.mimeType,
    required this.bytes,
  });

  bool get isImage => mimeType.startsWith('image/');

  factory _Attachment.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    Uint8List bytes;
    try {
      bytes = base64Decode(m['data'] ?? '');
    } catch (_) {
      bytes = Uint8List(0);
    }
    return _Attachment(
      name: m['name'] ?? '',
      mimeType: m['mimeType'] ?? '',
      bytes: bytes,
    );
  }
}

class _AttachmentsCard extends StatefulWidget {
  final String ticketId;
  const _AttachmentsCard({required this.ticketId});

  @override
  State<_AttachmentsCard> createState() => _AttachmentsCardState();
}

class _AttachmentsCardState extends State<_AttachmentsCard> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  List<_Attachment>? _items;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _sub = FirebaseFirestore.instance
        .collection('tickets')
        .doc(widget.ticketId)
        .collection('attachments')
        .snapshots()
        .listen(
      (snap) {
        final list = snap.docs.map(_Attachment.fromDoc).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        if (mounted) setState(() {
          _items = list;
          _error = false;
        });
      },
      onError: (_) {
        if (mounted) setState(() => _error = true);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _showAll() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final a in _items!) _Thumb(att: a)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    Widget body;

    if (_error) {
      body = const Text('Pièces jointes indisponibles.',
          style: TextStyle(color: AppColors.grey));
    } else if (items == null) {
      body = const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (items.isEmpty) {
      body = const Text('Aucune pièce jointe.',
          style: TextStyle(color: AppColors.grey));
    } else {
      body = Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final a in items.take(2)) _Thumb(att: a),
          if (items.length > 2) _MoreTile(onTap: _showAll),
        ],
      );
    }

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(Icons.attach_file, 'Pièces jointes'),
          const SizedBox(height: 12),
          body,
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final _Attachment att;
  const _Thumb({required this.att});

  void _open(BuildContext context) {
    if (att.isImage && att.bytes.isNotEmpty) {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: InteractiveViewer(child: Image.memory(att.bytes)),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aperçu des PDF bientôt disponible.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        width: 84,
        height: 96,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.blob,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: att.isImage && att.bytes.isNotEmpty
            ? Image.memory(
                att.bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.picture_as_pdf_outlined,
                      color: AppColors.primary, size: 30),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      att.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final VoidCallback onTap;
  const _MoreTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: AppColors.primary.withValues(alpha: 0.5),
          radius: 12,
        ),
        child: Container(
          width: 84,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.blob.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: AppColors.primary, size: 26),
              SizedBox(height: 2),
              Text(
                'Voir plus',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Historique (le plus récent en haut)
// ---------------------------------------------------------------------------

class _HistoryCard extends StatelessWidget {
  final Ticket ticket;
  final String? currentUid;
  const _HistoryCard({required this.ticket, required this.currentUid});

  @override
  Widget build(BuildContext context) {
    final entries = ticket.history.reversed.toList();

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(Icons.history, 'Historique du ticket'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  children: [
                    for (int i = 0; i < entries.length; i++)
                      _TimelineItem(
                        title:
                            '${entries[i].label} par ${entries[i].actorId == currentUid ? 'vous' : entries[i].actorName}',
                        date: formatDateTime(entries[i].at),
                        current: i == 0,
                        isLast: i == entries.length - 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: ticket.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String title;
  final String date;
  final bool current;
  final bool isLast;

  const _TimelineItem({
    required this.title,
    required this.date,
    required this.current,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: current ? AppColors.primary : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: current ? AppColors.primary : AppColors.grey,
                      width: 1.6,
                    ),
                  ),
                  child: current
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: AppColors.blob),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 11, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}