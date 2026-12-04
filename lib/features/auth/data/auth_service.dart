import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/auth_user.dart';

/// Mock authentication service.
/// Does not connect to any external database (per prompt requirement:
/// "dont connect that to any datbase just make that as mock for now they should give gmail and password it should enter")
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String _storageKey = 'igotuu_auth_user_v1';

  final ValueNotifier<AuthUser?> currentUserNotifier = ValueNotifier<AuthUser?>(null);

  AuthUser? get currentUser => currentUserNotifier.value;
  bool get isLoggedIn => currentUserNotifier.value != null;
  bool get isWorker => currentUserNotifier.value?.isWorker ?? false;
  bool get isCustomer => currentUserNotifier.value?.isCustomer ?? false;

  /// Initialize and load any cached session
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        currentUserNotifier.value = AuthUser.fromJson(map);
      }
    } catch (e) {
      debugPrint('AuthService init error: $e');
    }
  }

  /// Mock login with gmail and password
  Future<bool> login({
    required String email,
    required String password,
    required UserRole role,
    String trade = 'Plumber',
    String? name,
  }) async {
    // Basic mock validation: email should contain @gmail.com or @ and password non-empty
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return false;
    }
    if (password.trim().isEmpty) {
      return false;
    }

    // Generate nice name from email if not provided
    final displayName = name ?? _deriveNameFromEmail(cleanEmail, role);

    final user = AuthUser(
      id: 'mock-${role.name}-${DateTime.now().millisecondsSinceEpoch}',
      email: cleanEmail,
      name: displayName,
      role: role,
      trade: trade,
      phone: role == UserRole.worker ? '+91 98421 88990' : '+91 97902 11223',
      isOnline: true,
    );

    currentUserNotifier.value = user;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(user.toJson()));
    } catch (e) {
      debugPrint('Error saving session: $e');
    }

    return true;
  }

  /// Update worker active trade
  void updateWorkerTrade(String newTrade) {
    final current = currentUserNotifier.value;
    if (current != null && current.isWorker) {
      final updated = current.copyWith(trade: newTrade);
      currentUserNotifier.value = updated;
      _persist(updated);
    }
  }

  /// Update worker online availability
  void updateWorkerOnline(bool isOnline) {
    final current = currentUserNotifier.value;
    if (current != null && current.isWorker) {
      final updated = current.copyWith(isOnline: isOnline);
      currentUserNotifier.value = updated;
      _persist(updated);
    }
  }

  /// Sign out
  Future<void> logout() async {
    currentUserNotifier.value = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  void _persist(AuthUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  String _deriveNameFromEmail(String email, UserRole role) {
    final prefix = email.split('@').first.replaceAll(RegExp(r'[^a-zA-Z]'), ' ').trim();
    if (prefix.isEmpty) {
      return role == UserRole.worker ? 'Murugan S.' : 'Priya Raman';
    }
    final words = prefix.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) {
      return role == UserRole.worker ? 'Murugan S.' : 'Priya Raman';
    }
    return words.map((w) => '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
  }
}
