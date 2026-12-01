import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// No optional analytics are loaded by default. This value is available to
/// future analytics integrations and must be checked before initializing them.
class ConsentService extends ChangeNotifier {
  static const _key = 'adriel_cookie_consent_v1';
  SharedPreferences? _prefs;
  bool? _allowed;
  bool? get allowed => _allowed;
  bool get hasChoice => _allowed != null;

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final saved = _prefs!.getString(_key);
      if (saved == 'accept') _allowed = true;
      if (saved == 'decline') _allowed = false;
    } catch (_) {
      // Private browsing can disable persistent storage.
      _allowed = null;
    }
    notifyListeners();
  }

  Future<void> choose(bool accepted) async {
    _allowed = accepted;
    notifyListeners();
    try {
      await _prefs?.setString(_key, accepted ? 'accept' : 'decline');
    } catch (_) {/* Consent still applies to current session. */}
  }

  Future<void> reset() async {
    _allowed = null;
    notifyListeners();
    try {
      await _prefs?.remove(_key);
    } catch (_) {}
  }
}
