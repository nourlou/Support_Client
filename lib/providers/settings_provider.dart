import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences locales de l'utilisateur (conservées sur l'appareil).
class SettingsProvider extends ChangeNotifier {
  bool _notifications = true;
  bool get notificationsEnabled => _notifications;

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _notifications = p.getBool('notifications') ?? true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('notifications', value);
    } catch (_) {}
  }
}