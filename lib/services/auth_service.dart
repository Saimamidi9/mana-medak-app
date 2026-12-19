import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'preferences_service.dart';

/// Google Sign-In only service (no password login anywhere in this app).
class AuthService extends ChangeNotifier {
  AuthService({required PreferencesService prefs}) : _prefs = prefs;

  final PreferencesService _prefs;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>['email', 'profile'],
  );

  String? _displayName;
  String? _email;
  String? _photoUrl;
  bool _busy = false;
  String? _lastError;

  String? get displayName => _displayName;
  String? get email => _email;
  String? get photoUrl => _photoUrl;
  bool get isSignedIn => _email != null && _email!.isNotEmpty;
  bool get isBusy => _busy;
  String? get lastError => _lastError;

  Future<void> init() async {
    final saved = await _prefs.loadGoogleProfile();
    _displayName = saved['name'];
    _email = saved['email'];
    notifyListeners();
    try {
      final account = await _googleSignIn.signInSilently();
      if (account != null) {
        await _applyAccount(account);
      }
    } catch (_) {
      // Silent sign-in may fail when offline or before SHA-1 setup.
    }
  }

  Future<bool> signInWithGoogle() async {
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        // User canceled the sign-in dialog.
        _busy = false;
        notifyListeners();
        return false;
      }
      await _applyAccount(account);
      _busy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError =
          'Google Sign-In could not complete. Ensure Google Play Services and Android OAuth SHA-1 are configured. ($e)';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _busy = true;
    notifyListeners();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Continue clearing local state even if offline.
    }
    _displayName = null;
    _email = null;
    _photoUrl = null;
    await _prefs.saveGoogleProfile(name: null, email: null);
    _busy = false;
    notifyListeners();
  }

  Future<void> _applyAccount(GoogleSignInAccount account) async {
    _displayName = account.displayName ?? account.email.split('@').first;
    _email = account.email;
    _photoUrl = account.photoUrl;
    await _prefs.saveGoogleProfile(name: _displayName, email: _email);
  }
}
