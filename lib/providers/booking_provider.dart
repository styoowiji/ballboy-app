import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/ballboy_model.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class BookingProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  StreamSubscription<List<BookingModel>>? _bookingsSub;
  StreamSubscription<List<UserModel>>? _usersSub;

  String? _listeningKey;
  List<BookingModel> _bookings = [];
  Map<String, UserModel> _usersById = {};
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  BookingProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  List<BookingModel> get bookings => _bookings;
  List<BookingModel> get activeBookings =>
      _bookings.where((b) => b.isActive).toList();
  List<BookingModel> get historyBookings =>
      _bookings.where((b) => !b.isActive).toList();
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  BookingModel? findById(String id) {
    for (final booking in _bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  UserModel? findUserById(String uid) => _usersById[uid];

  int countByStatus(String status) {
    return _bookings.where((b) => b.status == status).length;
  }

  void listenForPelanggan(String userId) {
    final key = 'pelanggan:$userId';
    if (_listeningKey == key) return;
    _cancelSubscriptions();
    _listeningKey = key;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _bookingsSub = _firestoreService.streamUserBookings(userId).listen(
      (items) {
        _bookings = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data pesanan Anda.';
        notifyListeners();
      },
    );
  }

  void listenForAdmin() {
    const key = 'admin:all';
    if (_listeningKey == key) return;
    _cancelSubscriptions();
    _listeningKey = key;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _bookingsSub = _firestoreService.streamAllBookings().listen(
      (items) {
        _bookings = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat daftar pesanan.';
        notifyListeners();
      },
    );

    _usersSub = _firestoreService.streamUsers().listen(
      (users) {
        _usersById = {for (final user in users) user.uid: user};
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void stopListening() {
    _cancelSubscriptions();
    _listeningKey = null;
    _bookings = [];
    _usersById = {};
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<({String? bookingId, String? error})> createBooking({
    required String userId,
    required BallboyModel ballboy,
    required DateTime waktuMulai,
    required int durasi,
    required String lokasi,
    required String catatan,
  }) async {
    _setSubmitting(true);
    try {
      final id = await _firestoreService.createBooking(
        userId: userId,
        ballboy: ballboy,
        waktuMulai: waktuMulai,
        durasi: durasi,
        lokasi: lokasi,
        catatan: catatan,
      );
      return (bookingId: id, error: null);
    } on AppException catch (e) {
      return (bookingId: null, error: e.message);
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> runAction(Future<void> Function() action) async {
    _setSubmitting(true);
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> submitDpPayment({
    required String bookingId,
    required String namaPengirim,
  }) =>
      runAction(() => _firestoreService.submitDpPayment(
            bookingId: bookingId,
            namaPengirim: namaPengirim,
          ));

  Future<String?> submitPelunasan(String bookingId) =>
      runAction(() => _firestoreService.submitPelunasan(bookingId));

  Future<String?> cancelBooking({
    required BookingModel booking,
    required String reasonType,
    required String alasan,
  }) =>
      runAction(() => _firestoreService.cancelBooking(
            booking: booking,
            reasonType: reasonType,
            alasan: alasan,
          ));

  Future<String?> acceptBooking(BookingModel booking) =>
      runAction(() => _firestoreService.acceptBooking(booking));

  Future<String?> rejectBooking({
    required String bookingId,
    required String alasan,
  }) =>
      runAction(() => _firestoreService.rejectBooking(
            bookingId: bookingId,
            alasan: alasan,
          ));

  Future<String?> verifyDpValid(BookingModel booking) =>
      runAction(() => _firestoreService.verifyDpValid(booking));

  Future<String?> verifyDpInvalid({
    required String bookingId,
    required String alasan,
  }) =>
      runAction(() => _firestoreService.verifyDpInvalid(
            bookingId: bookingId,
            alasan: alasan,
          ));

  Future<String?> markJobDone(String bookingId) =>
      runAction(() => _firestoreService.markJobDone(bookingId));

  Future<String?> confirmPelunasan({
    required String bookingId,
    required String metode,
  }) =>
      runAction(() => _firestoreService.confirmPelunasan(
            bookingId: bookingId,
            metode: metode,
          ));

  Future<String?> rejectPelunasan({
    required String bookingId,
    required String alasan,
  }) =>
      runAction(() => _firestoreService.rejectPelunasan(
            bookingId: bookingId,
            alasan: alasan,
          ));

  Future<String?> rescheduleBooking({
    required BookingModel booking,
    required DateTime newStartTime,
    required String catatan,
  }) =>
      runAction(() => _firestoreService.rescheduleBooking(
            booking: booking,
            newStartTime: newStartTime,
            catatan: catatan,
          ));

  Future<String?> recordDpRefund({
    required String bookingId,
    required String catatanTransfer,
  }) =>
      runAction(() => _firestoreService.recordDpRefund(
            bookingId: bookingId,
            catatanTransfer: catatanTransfer,
          ));

  void _setSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  void _cancelSubscriptions() {
    _bookingsSub?.cancel();
    _bookingsSub = null;
    _usersSub?.cancel();
    _usersSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
