import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'dart:convert';
import '../models/attachment_draft.dart';
import '../services/notification_service.dart';
import '../models/ticket.dart';
import '../models/user.dart';

/// Tickets en temps réel : le client voit les siens, le support voit tout.
class TicketProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  AppUser? _user;
  List<Ticket> _tickets = [];
  bool _loading = true;
  bool _disposed = false;
  String? _error;

  List<Ticket> get tickets => _tickets;
  List<Ticket> get recent => _tickets.take(3).toList();
  bool get isLoading => _loading;
  String? get error => _error;

  int countOf(TicketStatus s) => _tickets.where((t) => t.status == s).length;

  Ticket? byId(String id) {
    for (final t in _tickets) {
      if (t.id == id) return t;
    }
    return null;
  }
  /// Appelée par le ProxyProvider à chaque changement d'utilisateur.
  void bindUser(AppUser? user) {
    final same = user?.id == _user?.id && user?.role == _user?.role;
    _user = user;
    if (same) return;

    _sub?.cancel();
    _sub = null;
    _tickets = [];
    _error = null;

    if (user == null) {
      _loading = false;
      _scheduleNotify();
      return;
    }

    _loading = true;
    final col = _db.collection('tickets');
    final Query<Map<String, dynamic>> query = user.role == UserRole.support
        ? col
        : col.where('authorId', isEqualTo: user.id);

    // Tri côté Dart : évite de créer un index composite dans Firestore
    _sub = query.snapshots().listen(
      (snap) {
        _tickets = snap.docs.map(Ticket.fromDoc).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = (e is FirebaseException && e.code == 'permission-denied')
            ? 'Accès refusé : publiez les règles Firestore pour "tickets".'
            : 'Impossible de charger les tickets.';
        notifyListeners();
      },
    );
    _scheduleNotify();
  }

  /// Réservé au support : change le statut, alimente l'historique et notifie le client.
  Future<void> updateStatus(Ticket t, TicketStatus status) async {
    final u = _user;
    if (u == null || u.role != UserRole.support || t.status == status) return;

    final batch = _db.batch();
    batch.update(_db.collection('tickets').doc(t.id), {
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
      'history': FieldValue.arrayUnion([
        HistoryEntry.newEntry(
          label: 'Passé en « ${status.label} »',
          actorId: u.id,
          actorName: u.name,
        ),
      ]),
    });

    if (t.authorId.isNotEmpty && t.authorId != u.id) {
      batch.set(
        NotificationService.newRef(t.authorId),
        NotificationService.build(
          type: 'status',
          title: 'Changement de statut',
          body: 'Votre ticket ${t.reference} est maintenant « ${status.label} ».',
          fromId: u.id,
          ticketId: t.id,
        ),
      );
    }
    await batch.commit();
  }

  
  Future<String?> createTicket({
    required String title,
    required String description,
    required String category,
    required TicketPriority priority,
    List<AttachmentDraft> attachments = const [],
  }) async {
    final u = _user;
    if (u == null) return null;

    final ref = await _db.collection('tickets').add({
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.name,
      'status': TicketStatus.nouveau.name,
      'authorId': u.id,
      'authorName': u.name,
      'assignedTo': null,
      'attachmentCount': attachments.length,
      'history': [
        HistoryEntry.newEntry(
          label: 'Ticket créé',
          actorId: u.id,
          actorName: u.name,
        ),
      ],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Pièces jointes : sous-collection tickets/{id}/attachments
    for (final a in attachments) {
      await ref.collection('attachments').add({
        'name': a.name,
        'size': a.size,
        'mimeType': a.mimeType,
        'data': base64Encode(a.bytes),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return ref.id;
  }

  // notifyListeners() pendant un build est interdit : on le décale
  void _scheduleNotify() => Future.microtask(() {
        if (!_disposed) notifyListeners();
      });

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}