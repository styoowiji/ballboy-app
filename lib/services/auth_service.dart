import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  Stream<UserModel?> streamUserProfile(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromDoc(doc) : null);
  }

  Future<UserModel> registerPelanggan({
    required String nama,
    required String noHp,
    required String email,
    required String password,
  }) async {
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      final normalizedPhone = AppValidators.normalizePhone(noHp);
      final user = UserModel(
        uid: uid,
        nama: nama.trim(),
        noHp: normalizedPhone,
        role: AppConstants.rolePelanggan,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .set(user.toMap());

      return user;
    } on FirebaseAuthException catch (e) {
      throw AppException(mapAuthError(e));
    } catch (e) {
      // Hapus akun auth bila pembuatan dokumen profil Firestore gagal.
      if (credential?.user != null) {
        try {
          await credential!.user!.delete();
        } catch (_) {}
      }
      if (e is AppException) rethrow;
      throw const AppException('Gagal mendaftar akun. Silakan coba lagi.');
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      final profile = await getUserProfile(uid);
      if (profile == null) {
        throw const AppException(
          'Profil pengguna tidak ditemukan di Firestore. Pastikan dokumen users/{uid} tersedia.',
        );
      }
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AppException(mapAuthError(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw const AppException('Gagal masuk. Periksa koneksi internet Anda.');
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String nama,
    required String noHp,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({
        'nama': nama.trim(),
        'noHp': AppValidators.normalizePhone(noHp),
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal memperbarui profil.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  static String mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }
}
