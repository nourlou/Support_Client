import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Statut
// ---------------------------------------------------------------------------

enum TicketStatus {
  nouveau('Nouveau', Color(0xFF5AA7F5), Color(0xFFE3E1F8), Color(0xFF4535C9)),
  enCours('En cours', Color(0xFFFFB820), Color(0xFFFFE0B2), Color(0xFFC76A00)),
  resolu('Résolu', Color(0xFF3DDC84), Color(0xFFB9F0C6), Color(0xFF1E7A34)),
  ferme('Fermé', Color(0xFF9A98B5), Color(0xFFE4E4EE), Color(0xFF6B6B80));

  final String label;
  final Color color; // cercle de la carte statistique
  final Color badgeBg;
  final Color badgeFg;
  const TicketStatus(this.label, this.color, this.badgeBg, this.badgeFg);

  static TicketStatus parse(String? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => nouveau);
}

// ---------------------------------------------------------------------------
// Priorité
// ---------------------------------------------------------------------------

enum TicketPriority {
  haute('Haut', Icons.arrow_upward, Color(0xFFE53935)),
  moyenne('Moyenne', Icons.remove, Color(0xFF4535C9)),
  basse('Basse', Icons.arrow_downward, Color(0xFF2E9E4F));

  final String label;
  final IconData icon;
  final Color color;
  const TicketPriority(this.label, this.icon, this.color);

  static TicketPriority parse(String? v) =>
      values.firstWhere((p) => p.name == v, orElse: () => moyenne);
}

// ---------------------------------------------------------------------------
// Catégories
// ---------------------------------------------------------------------------

class TicketCategory {
  static const all = ['Technique', 'Scolarité', 'Accès / Compte', 'Autre'];

  static Color color(String c) => switch (c) {
        'Technique' => const Color(0xFF4535C9),
        'Scolarité' => const Color(0xFFF59E0B),
        'Accès / Compte' => const Color(0xFF22A559),
        _ => const Color(0xFF9A98B5),
      };

  static IconData icon(String c) => switch (c) {
        'Technique' => Icons.laptop_mac,
        'Scolarité' => Icons.school_outlined,
        'Accès / Compte' => Icons.settings,
        _ => Icons.help_outline,
      };
}

// ---------------------------------------------------------------------------
// Historique : une étape (création, changement de statut, ...)
// ---------------------------------------------------------------------------

class HistoryEntry {
  final String label;
  final String actorId;
  final String actorName;
  final DateTime at;

  const HistoryEntry({
    required this.label,
    required this.actorId,
    required this.actorName,
    required this.at,
  });

  factory HistoryEntry.fromMap(Map<String, dynamic> m) => HistoryEntry(
        label: m['label'] ?? '',
        actorId: m['actorId'] ?? '',
        actorName: m['actorName'] ?? '',
        at: (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  /// Données à écrire dans Firestore. On utilise Timestamp.now() car un
  /// FieldValue.serverTimestamp() n'est pas autorisé à l'intérieur d'un tableau.
  static Map<String, dynamic> newEntry({
    required String label,
    required String actorId,
    required String actorName,
  }) =>
      {
        'label': label,
        'actorId': actorId,
        'actorName': actorName,
        'at': Timestamp.now(),
      };
}

// ---------------------------------------------------------------------------
// Ticket
// ---------------------------------------------------------------------------

class Ticket {
  final String id;
  final String title;
  final String description;
  final String category;
  final TicketPriority priority;
  final TicketStatus status;
  final String authorId;
  final String authorName;
  final String? assignedTo;
  final DateTime createdAt;
  final List<HistoryEntry> history;

  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.authorId,
    required this.authorName,
    this.assignedTo,
    required this.createdAt,
    this.history = const [],
  });

  /// Référence courte affichée à l'écran, ex: #TK-A9F3
  String get reference {
    final short = id.length >= 4 ? id.substring(0, 4) : id;
    return '#TK-${short.toUpperCase()}';
  }

  factory Ticket.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    // null un instant juste après la création (timestamp serveur en attente)
    final createdAt =
        (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    final history = ((m['history'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => HistoryEntry.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    // Anciens tickets sans historique : on reconstruit l'étape de création
    if (history.isEmpty) {
      history.add(HistoryEntry(
        label: 'Ticket créé',
        actorId: m['authorId'] ?? '',
        actorName: m['authorName'] ?? '',
        at: createdAt,
      ));
    }
    history.sort((a, b) => a.at.compareTo(b.at));

    return Ticket(
      id: doc.id,
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      category: m['category'] ?? 'Autre',
      priority: TicketPriority.parse(m['priority']),
      status: TicketStatus.parse(m['status']),
      authorId: m['authorId'] ?? '',
      authorName: m['authorName'] ?? '',
      assignedTo: m['assignedTo'],
      createdAt: createdAt,
      history: history,
    );
  }
}