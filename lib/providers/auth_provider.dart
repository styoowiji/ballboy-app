import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _profileSub;

  User? _firebaseUser;
  UserModel? _userProfile;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _listenAuthChanges();
  }

  User? get firebaseUser => _firebaseUser;
  UserModel? get userProfile => _userProfile;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null && _userProfile != null;
  bool get isAdmin => _userProfile?.isAdmin ?? false;
  String? get errorMessage => _errorMessage;

  void _listenAuthChanges() {
    _authSub = _authService.authStateChanges.listen((user) {
      _firebaseUser = user;
      _profileSub?.cancel();
      _errorMessage = null;

      if (user == null) {
        _userProfile = null;
        _isInitializing = false;
        notifyListeners();
        return;
      }

      _profileSub = _authService.streamUserProfile(user.uid).listen(
        (profile) {
          _userProfile = profile;
          if (profile == null) {
            _errorMessage =
                'Profil pengguna tidak ditemukan di Firestore (users/${user.uid}).';
          }
          _isInitializing = false;
          notifyListeners();
        },
        onError: (_) {
          _errorMessage = 'Gagal memuat profil pengguna.';
          _isInitializing = false;
          notifyListeners();
        },
      );
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> register({
    required String nama,
    required String noHp,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final profile = await _authService.registerPelanggan(
        nama: nama,
        noHp: noHp,
        email: email,
        password: password,
      );
      _userProfile = profile;
      _errorMessage = null;
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final profile = await _authService.login(
        email: email,
        password: password,
      );
      _userProfile = profile;
      _errorMessage = null;
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String nama,
    required String noHp,
  }) async {
    final uid = _firebaseUser?.uid;
    if (uid == null) return false;
    _setLoading(true);
    try {
      await _authService.updateProfile(uid: uid, nama: nama, noHp: noHp);
      _errorMessage = null;
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
