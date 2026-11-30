import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/user.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _uid;
  List<AppNotification> _items = [];
  bool _loading = true;
  bool _disposed = false;
  String? _error;

  List<AppNotification> get items => _items;
  bool get isLoading => _loading;
  String? get error => _error;
  int get unreadCount => _items.where((n) => !n.read).length;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  /// Appelée par le ProxyProvider à chaque changement d'utilisateur.
  void bindUser(AppUser? user) {
    final uid = user?.id;
    if (uid == _uid) return;
    _uid = uid;

    _sub?.cancel();
    _sub = null;
    _items = [];
    _error = null;

    if (uid == null) {
      _loading = false;
      _scheduleNotify();
      return;
    }

    _loading = true;
    _sub = _col(uid).snapshots().listen(
      (snap) {
        _items = snap.docs.map(AppNotification.fromDoc).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = (e is FirebaseException && e.code == 'permission-denied')
            ? 'Accès refusé : publiez les règles Firestore (notifications).'
            : 'Impossible de charger les notifications.';
        notifyListeners();
      },
    );
    _scheduleNotify();
  }

  Future<void> markRead(String id) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _col(uid).doc(id).update({'read': true});
    } catch (e) {
      debugPrint('markRead: $e');
    }
  }

  Future<void> markAllRead() async {
    final uid = _uid;
    if (uid == null) return;
    final unread = _items.where((n) => !n.read).take(400).toList();
    if (unread.isEmpty) return;
    try {
      final batch = _db.batch();
      for (final n in unread) {
        batch.update(_col(uid).doc(n.id), {'read': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('markAllRead: $e');
    }
  }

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