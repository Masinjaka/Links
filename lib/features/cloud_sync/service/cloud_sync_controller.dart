import 'dart:async';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';
import 'package:linkvault/features/cloud_sync/repository/appwrite_auth_repository.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'cloud_error_message.dart';
import 'library_sync_engine.dart';

class CloudSyncController extends ChangeNotifier {
  CloudSyncController(
    this.auth,
    this.local,
    this.engine,
    this.onPreferencesChanged,
  );
  final AppwriteAuthRepository auth;
  final DriftSyncStore local;
  final LibrarySyncEngine engine;
  final VoidCallback onPreferencesChanged;
  models.User? user;
  ({String email, String userId})? pendingLogin;
  bool get verified => user?.emailVerification == true;
  bool busy = false;
  String? error;
  DateTime? lastSynced;
  Timer? _retry;
  Timer? _debounce;
  StreamSubscription? _changes;
  bool _disposed = false;
  bool _restorePending = false;

  Future<void> start() async {
    busy = true;
    try {
      await _restoreSession();
    } catch (_) {
      _restorePending = true;
      user = null;
      error = 'Cloud unavailable. Your library is available offline.';
    }
    busy = false;
    if (_disposed) return;
    _retry = Timer.periodic(const Duration(minutes: 1), (_) => sync());
    _changes = local.database.tableUpdates().listen((updates) {
      // Debounce library changes; journal writes are filtered by the baseline.
      if (updates.any(
        (u) => {
          'links',
          'collections',
          'link_tags',
          'collection_links',
          'tags',
          'setting_items',
        }.contains(u.table),
      )) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(seconds: 2), _syncLocalChanges);
      }
    });
    notifyListeners();
    if (user != null) await sync();
  }

  Future<void> _syncLocalChanges() async {
    if (_disposed || busy || !verified) return;
    try {
      final current = await local.snapshot();
      final baseline = await local.baseline();
      final pending = {
        ...current.keys,
        ...baseline.keys,
      }.any((key) => (current[key] ?? 'null') != (baseline[key] ?? 'null'));
      if (pending) await sync();
    } catch (_) {
      if (!_disposed) {
        error = 'Could not sync. Your library stays on this device.';
        notifyListeners();
      }
    }
  }

  Future<void> requestCode(String email) async {
    if (busy || user != null) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      // Resolve a persisted session before asking Appwrite for a new one.
      if (_restorePending) {
        await _restoreSession();
        _restorePending = false;
      }
      if (user == null) {
        final address = email.trim();
        final id = await auth.requestCode(address);
        pendingLogin = (email: address, userId: id);
      }
    } catch (e) {
      error = cloudErrorMessage(e);
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  void changeEmail() {
    if (busy) return;
    pendingLogin = null;
    error = null;
    notifyListeners();
  }

  Future<void> confirmCode(String code) async {
    final challenge = pendingLogin;
    if (busy || challenge == null) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await auth.exchangeCode(challenge.userId, code);
      pendingLogin = null;
      // The code is consumed. If the connection drops, restore the new session.
      _restorePending = true;
      await _restoreSession();
      _restorePending = false;
    } catch (e) {
      error = cloudErrorMessage(e);
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
    if (verified) await sync();
  }

  Future<void> _restoreSession() async {
    final account = await auth.currentUser();
    if (account == null) return;
    final owner = await local.preferences.readString('cloud_owner');
    if (owner != account.$id) {
      // New account or project: reset the baseline so the library merges in.
      if (owner != null) await local.saveBaseline(const {});
      await local.preferences.writeString('cloud_owner', account.$id);
    }
    user = account;
  }

  Future<void> sync() async {
    if (_disposed || busy) return;
    if (_restorePending) {
      _restorePending = false;
      busy = true;
      try {
        await _restoreSession();
      } catch (_) {
        _restorePending = true;
      }
      busy = false;
    }
    if (!verified) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final preferencesChanged = await engine.sync(user!.$id);
      lastSynced = DateTime.now();
      if (preferencesChanged) onPreferencesChanged();
    } catch (_) {
      error =
          'Could not sync. Changes stay on this device and will retry automatically.';
    }
    busy = false;
    if (!_disposed) notifyListeners();
  }

  Future<void> signOut() async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await auth.signOut();
      user = null;
      error = null;
      lastSynced = null;
    } catch (_) {
      error = 'Could not sign out. Please try again when connected.';
    }
    busy = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _debounce?.cancel();
    _changes?.cancel();
    super.dispose();
  }
}
