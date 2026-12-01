import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';

/// Authentification Firebase + profil/rôle dans Firestore (users/{uid}).
class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription<User?>? _sub;

  AppUser? _user;
  bool _initializing = true; // true tant que Firebase n'a pas donné l'état de la session
  bool _isLoading = false;
  bool _registering = false;
  String? _error;

  AppUser? get user => _user;
  bool get initializing => _initializing;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isSupport => _user?.role == UserRole.support;
  String? get error => _error;

  AuthProvider() {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? fbUser) async {
    if (_registering) return; // register() gère lui-même l'état
    _user = fbUser == null ? null : await _loadUser(fbUser);
    _initializing = false;
    notifyListeners();
  }

  Future<AppUser> _loadUser(User fbUser) async {
    try {
      final doc = await _db.collection('users').doc(fbUser.uid).get();
      if (doc.exists) return AppUser.fromMap(fbUser.uid, doc.data()!);
    } catch (e) {
      debugPrint('Erreur chargement profil: $e');
    }
    // Profil absent ou hors-ligne : accès client par défaut
    return AppUser(
      id: fbUser.uid,
      name: fbUser.displayName ?? fbUser.email?.split('@').first ?? '',
      email: fbUser.email ?? '',
      role: UserRole.client,
    );
  }

  Future<bool> login(String email, String password, {bool remember = false}) {
    // Sur mobile, Firebase garde la session automatiquement ("remember" non nécessaire)
    return _run(() async {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    return _run(() async {
      _registering = true;
      try {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await cred.user!.updateDisplayName(name);
        // SÉCURITÉ : le rôle réel est toujours "client".
        // Le choix "Support" est enregistré comme demande (requestedRole),
        // à valider manuellement dans la console Firestore.
        await _db.collection('users').doc(cred.user!.uid).set({
          'name': name,
          'email': email.trim(),
          'role': 'client',
          'requestedRole': role.name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        _user = await _loadUser(cred.user!);
        _initializing = false;
      } finally {
        _registering = false;
      }
    });
  }

  Future<bool> sendResetLink(String email) {
    return _run(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  Future<void> logout() => _auth.signOut();

  /// Gère loading + erreurs pour chaque action.
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authMessage(e.code);
      return false;
    } on FirebaseException catch (e) {
      _error = 'Erreur serveur (${e.code}).';
      return false;
    } catch (e) {
      _error = 'Une erreur est survenue.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
    /// Faux pour un compte Google : son mot de passe se gère chez Google.
  bool get canChangePassword =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ??
      false;

  /// Met à jour le profil. Les champs non fournis (null) restent inchangés.
  Future<bool> updateProfile({
    String? name,
    String? studentId,
    String? field,
  }) {
    return _run(() async {
      final fb = _auth.currentUser;
      if (fb == null) return;

      final data = <String, dynamic>{};
      if (name != null) {
        data['name'] = name;
        await fb.updateDisplayName(name);
      }
      if (studentId != null) data['studentId'] = studentId;
      if (field != null) data['field'] = field;
      if (data.isEmpty) return;

      await _db
          .collection('users')
          .doc(fb.uid)
          .set(data, SetOptions(merge: true));
      _user = await _loadUser(fb);
    });
  }

  /// Ré-authentifie avec l'ancien mot de passe, puis change le mot de passe.
  Future<bool> changePassword({
    required String current,
    required String next,
  }) {
    return _run(() async {
      final fb = _auth.currentUser;
      final email = fb?.email;
      if (fb == null || email == null) return;
      final cred = EmailAuthProvider.credential(email: email, password: current);
      await fb.reauthenticateWithCredential(cred);
      await fb.updatePassword(next);
    });
  }

  String _authMessage(String code) => switch (code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'E-mail ou mot de passe incorrect.',
        'email-already-in-use' => 'Cet e-mail est déjà utilisé.',
        'weak-password' => 'Mot de passe trop faible (6 caractères min.).',
        'invalid-email' => 'Adresse e-mail invalide.',
        'network-request-failed' => 'Problème de connexion internet.',
        'too-many-requests' => 'Trop de tentatives, réessayez plus tard.',
        'requires-recent-login' => 'Par sécurité, déconnectez-vous puis reconnectez-vous.',
        _ => 'Une erreur est survenue ($code).',
      };

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}