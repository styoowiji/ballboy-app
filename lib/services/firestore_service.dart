import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ballboy_model.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'auth_service.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get _ballboysRef =>
      _firestore.collection(AppConstants.ballboysCollection);

  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _firestore.collection(AppConstants.bookingsCollection);

  // ---------------------- USERS ----------------------

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  Stream<List<UserModel>> streamUsers() {
    return _usersRef.snapshots().map(
          (snap) => snap.docs.map(UserModel.fromDoc).toList(),
        );
  }

  // -------------------- BALLBOYS ---------------------

  Stream<List<BallboyModel>> streamBallboys() {
    return _ballboysRef.snapshots().map((snap) {
      final list = snap.docs.map(BallboyModel.fromDoc).toList();
      list.sort((a, b) {
        if (a.aktif != b.aktif) return a.aktif ? -1 : 1;
        return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
      });
      return list;
    });
  }

  Future<void> addBallboy(BallboyModel ballboy) async {
    try {
      await _ballboysRef.add(ballboy.toMap());
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menambahkan ballboy.');
    }
  }

  Future<void> updateBallboy(BallboyModel ballboy) async {
    try {
      await _ballboysRef.doc(ballboy.id).update(ballboy.toMap());
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal memperbarui data ballboy.');
    }
  }

  Future<void> setBallboyActive(String ballboyId, bool aktif) async {
    try {
      await _ballboysRef.doc(ballboyId).update({'aktif': aktif});
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal mengubah status ballboy.');
    }
  }

  // -------------------- BOOKINGS ---------------------

  /// Stream pesanan milik satu pelanggan, diurutkan lokal untuk menghindari
  /// kebutuhan composite index Firestore di tahap MVP.
  Stream<List<BookingModel>> streamUserBookings(String userId) {
    return _bookingsRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(BookingModel.fromDoc).toList();
      _sortBookingsNewestFirst(list);
      return list;
    });
  }

  /// Stream seluruh pesanan untuk admin.
  Stream<List<BookingModel>> streamAllBookings() {
    return _bookingsRef.snapshots().map((snap) {
      final list = snap.docs.map(BookingModel.fromDoc).toList();
      _sortBookingsNewestFirst(list);
      return list;
    });
  }

  Stream<BookingModel?> streamBookingById(String bookingId) {
    return _bookingsRef.doc(bookingId).snapshots().map(
          (doc) => doc.exists ? BookingModel.fromDoc(doc) : null,
        );
  }

  Future<String> createBooking({
    required String userId,
    required BallboyModel ballboy,
    required DateTime waktuMulai,
    required int durasi,
    required String lokasi,
    required String catatan,
  }) async {
    if (!ballboy.aktif) {
      throw const AppException('Ballboy ini sedang nonaktif dan tidak bisa dipesan.');
    }
    if (!waktuMulai.isAfter(DateTime.now())) {
      throw const AppException('Jadwal tidak boleh di waktu lampau.');
    }

    // Pastikan tarif terbaru dari Firestore cocok saat membuat booking.
    final latestDoc = await _ballboysRef.doc(ballboy.id).get();
    if (!latestDoc.exists) {
      throw const AppException('Data ballboy tidak ditemukan.');
    }
    final latestBallboy = BallboyModel.fromDoc(latestDoc);
    if (!latestBallboy.aktif) {
      throw const AppException('Ballboy baru saja dinonaktifkan.');
    }

    final pricing = BookingPricing.calculate(
      tarifPerJam: latestBallboy.tarifPerJam,
      durasi: durasi,
    );

    final booking = BookingModel(
      id: '',
      userId: userId,
      ballboyId: latestBallboy.id,
      waktuMulai: waktuMulai,
      durasi: durasi,
      lokasi: lokasi,
      catatan: catatan,
      total: pricing.total,
      dp: pricing.dp,
      sisa: pricing.sisa,
      status: BookingStatus.menungguKonfirmasi,
    );

    try {
      final docRef = await _bookingsRef.add(booking.toCreateMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal membuat pesanan.');
    }
  }

  /// Pelanggan mengirim konfirmasi pembayaran DP beserta nama pengirim.
  Future<void> submitDpPayment({
    required String bookingId,
    required String namaPengirim,
  }) async {
    final trimmed = namaPengirim.trim();
    if (trimmed.isEmpty) {
      throw const AppException('Nama pengirim wajib diisi.');
    }
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.verifikasiDp,
        'namaPengirim': trimmed,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal mengirim konfirmasi DP.');
    }
  }

  /// Pelanggan mengirim konfirmasi pelunasan sisa biaya.
  Future<void> submitPelunasan(String bookingId) async {
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.verifikasiPelunasan,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal mengirim konfirmasi pelunasan.');
    }
  }

  /// Pembatalan pesanan oleh pelanggan atau admin sebelum pekerjaan selesai.
  Future<void> cancelBooking({
    required BookingModel booking,
    required String reasonType,
    required String alasan,
  }) async {
    if (!booking.canCancel) {
      throw const AppException(
        'Pesanan tidak dapat dibatalkan karena pekerjaan sudah selesai atau status sudah final.',
      );
    }

    final refundNote = booking.buildRefundNote(reasonType: reasonType);
    final label = alasan.trim();

    try {
      await _bookingsRef.doc(booking.id).update({
        'status': BookingStatus.dibatalkan,
        'alasanPenolakan': label.isEmpty ? 'Dibatalkan ($reasonType)' : label,
        'pengembalianDp': refundNote,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal membatalkan pesanan.');
    }
  }

  /// Admin menerima pesanan (Menunggu Konfirmasi -> Menunggu DP), cek bentrok jadwal.
  Future<void> acceptBooking(BookingModel booking) async {
    await _ensureNoScheduleConflict(
      ballboyId: booking.ballboyId,
      waktuMulai: booking.waktuMulai,
      durasi: booking.durasi,
      excludeBookingId: booking.id,
    );
    try {
      await _bookingsRef.doc(booking.id).update({
        'status': BookingStatus.menungguDp,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menerima pesanan.');
    }
  }

  /// Admin menolak pesanan (Menunggu Konfirmasi -> Ditolak).
  Future<void> rejectBooking({
    required String bookingId,
    required String alasan,
  }) async {
    if (alasan.trim().isEmpty) {
      throw const AppException('Alasan penolakan wajib diisi.');
    }
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.ditolak,
        'alasanPenolakan': alasan.trim(),
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menolak pesanan.');
    }
  }

  /// Admin memvalidasi DP -> Terjadwal (cek bentrok jadwal lagi).
  Future<void> verifyDpValid(BookingModel booking) async {
    await _ensureNoScheduleConflict(
      ballboyId: booking.ballboyId,
      waktuMulai: booking.waktuMulai,
      durasi: booking.durasi,
      excludeBookingId: booking.id,
    );
    try {
      await _bookingsRef.doc(booking.id).update({
        'status': BookingStatus.terjadwal,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal memverifikasi DP.');
    }
  }

  /// Admin menolak verifikasi DP -> kembali ke Menunggu DP.
  Future<void> verifyDpInvalid({
    required String bookingId,
    required String alasan,
  }) async {
    if (alasan.trim().isEmpty) {
      throw const AppException('Alasan penolakan DP wajib diisi.');
    }
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.menungguDp,
        'alasanPenolakan': alasan.trim(),
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menolak verifikasi DP.');
    }
  }

  /// Admin menandai pekerjaan selesai -> Menunggu Pelunasan.
  Future<void> markJobDone(String bookingId) async {
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.menungguPelunasan,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menandai pekerjaan selesai.');
    }
  }

  /// Admin mengonfirmasi pelunasan (transfer atau tunai) -> Selesai.
  Future<void> confirmPelunasan({
    required String bookingId,
    required String metode,
  }) async {
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.selesai,
        'metodePelunasan': metode,
        'alasanPenolakan': null,
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal mengonfirmasi pelunasan.');
    }
  }

  /// Admin menolak verifikasi pelunasan -> kembali ke Menunggu Pelunasan.
  Future<void> rejectPelunasan({
    required String bookingId,
    required String alasan,
  }) async {
    if (alasan.trim().isEmpty) {
      throw const AppException('Alasan penolakan pelunasan wajib diisi.');
    }
    try {
      await _bookingsRef.doc(bookingId).update({
        'status': BookingStatus.menungguPelunasan,
        'alasanPenolakan': alasan.trim(),
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menolak verifikasi pelunasan.');
    }
  }

  /// Admin menjadwalkan ulang karena hujan (cek bentrok jadwal).
  Future<void> rescheduleBooking({
    required BookingModel booking,
    required DateTime newStartTime,
    required String catatan,
  }) async {
    if (!newStartTime.isAfter(DateTime.now())) {
      throw const AppException('Jadwal baru tidak boleh di waktu lampau.');
    }
    await _ensureNoScheduleConflict(
      ballboyId: booking.ballboyId,
      waktuMulai: newStartTime,
      durasi: booking.durasi,
      excludeBookingId: booking.id,
    );
    try {
      await _bookingsRef.doc(booking.id).update({
        'waktuMulai': Timestamp.fromDate(newStartTime),
        'alasanPenolakan': catatan.trim().isEmpty
            ? 'Dijadwalkan ulang karena hujan'
            : 'Dijadwalkan ulang: ${catatan.trim()}',
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal menjadwalkan ulang pesanan.');
    }
  }

  /// Admin mencatat pengembalian DP manual yang sudah ditransfer.
  Future<void> recordDpRefund({
    required String bookingId,
    required String catatanTransfer,
  }) async {
    if (catatanTransfer.trim().isEmpty) {
      throw const AppException('Catatan pengembalian DP wajib diisi.');
    }
    try {
      await _bookingsRef.doc(bookingId).update({
        'pengembalianDp': catatanTransfer.trim(),
      });
    } on FirebaseException catch (e) {
      throw AppException(e.message ?? 'Gagal mencatat pengembalian DP.');
    }
  }

  Future<void> _ensureNoScheduleConflict({
    required String ballboyId,
    required DateTime waktuMulai,
    required int durasi,
    required String excludeBookingId,
  }) async {
    final snap =
        await _bookingsRef.where('ballboyId', isEqualTo: ballboyId).get();
    for (final doc in snap.docs) {
      if (doc.id == excludeBookingId) continue;
      final existing = BookingModel.fromDoc(doc);
      if (!BookingStatus.blockingScheduleStatuses.contains(existing.status)) {
        continue;
      }
      if (existing.overlapsWith(waktuMulai, durasi)) {
        final range = AppFormatters.scheduleRange(
          existing.waktuMulai,
          existing.durasi,
        );
        throw AppException(
          'Jadwal bentrok dengan pesanan lain (${existing.status}) pada $range.',
        );
      }
    }
  }

  void _sortBookingsNewestFirst(List<BookingModel> list) {
    list.sort((a, b) {
      final timeA = a.createdAt ?? a.waktuMulai;
      final timeB = b.createdAt ?? b.waktuMulai;
      return timeB.compareTo(timeA);
    });
  }
}
