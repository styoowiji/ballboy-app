import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/ballboy_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class BallboyProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  StreamSubscription<List<BallboyModel>>? _sub;
  List<BallboyModel> _ballboys = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  BallboyProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  List<BallboyModel> get ballboys => _ballboys;
  List<BallboyModel> get activeBallboys =>
      _ballboys.where((b) => b.aktif).toList();
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  BallboyModel? findById(String id) {
    for (final ballboy in _ballboys) {
      if (ballboy.id == id) return ballboy;
    }
    return null;
  }

  void startListening() {
    if (_sub != null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _sub = _firestoreService.streamBallboys().listen(
      (items) {
        _ballboys = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat daftar ballboy.';
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _sub?.cancel();
    _sub = null;
    _ballboys = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> saveBallboy(BallboyModel ballboy) async {
    _isSaving = true;
    notifyListeners();
    try {
      if (ballboy.id.isEmpty) {
        await _firestoreService.addBallboy(ballboy);
      } else {
        await _firestoreService.updateBallboy(ballboy);
      }
      return null;
    } on AppException catch (e) {
      return e.message;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> toggleActive(BallboyModel ballboy) async {
    _isSaving = true;
    notifyListeners();
    try {
      await _firestoreService.setBallboyActive(ballboy.id, !ballboy.aktif);
      return null;
    } on AppException catch (e) {
      return e.message;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
