import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Ballboy App';
  static const double dpPercentage = 0.30;
  static const int minBallboyAge = 18;
  static const int minDurationHours = 1;
  static const int maxDurationHours = 8;

  /// Ganti nilai ini dengan rekening bank / QRIS Anda yang sebenarnya.
  static const String dataPembayaran = '[DATA_PEMBAYARAN]';

  // Koleksi Firestore
  static const String usersCollection = 'users';
  static const String ballboysCollection = 'ballboys';
  static const String bookingsCollection = 'bookings';

  // Peran pengguna
  static const String rolePelanggan = 'pelanggan';
  static const String roleAdmin = 'admin';

  // Metode pelunasan
  static const String metodeTransfer = 'transfer';
  static const String metodeTunai = 'tunai';

  static const String aturanBookingRingkas =
      '• Pesanan baru akan dikonfirmasi admin sebelum pembayaran DP.\n'
      '• DP 30% dibayarkan manual melalui transfer/QRIS setelah pesanan diterima.\n'
      '• Pelunasan sisa 70% dilakukan setelah pekerjaan selesai (transfer/tunai).\n'
      '• Pembatalan bisa dilakukan sebelum pekerjaan selesai.\n'
      '• Pelanggan batal > 24 jam sebelum jadwal: DP kembali penuh.\n'
      '• Pelanggan batal <= 24 jam sebelum jadwal: DP hangus.\n'
      '• Ballboy batal: DP kembali penuh.\n'
      '• Hujan: jadwal dapat dijadwalkan ulang atau DP kembali penuh.\n'
      '• Pengembalian DP ditransfer manual dan dicatat oleh admin.';
}

class BookingStatus {
  BookingStatus._();

  static const String menungguKonfirmasi = 'Menunggu Konfirmasi';
  static const String menungguDp = 'Menunggu DP';
  static const String verifikasiDp = 'Verifikasi DP';
  static const String terjadwal = 'Terjadwal';
  static const String menungguPelunasan = 'Menunggu Pelunasan';
  static const String verifikasiPelunasan = 'Verifikasi Pelunasan';
  static const String selesai = 'Selesai';
  static const String ditolak = 'Ditolak';
  static const String dibatalkan = 'Dibatalkan';

  static const List<String> all = [
    menungguKonfirmasi,
    menungguDp,
    verifikasiDp,
    terjadwal,
    menungguPelunasan,
    verifikasiPelunasan,
    selesai,
    ditolak,
    dibatalkan,
  ];

  static const List<String> activeStatuses = [
    menungguKonfirmasi,
    menungguDp,
    verifikasiDp,
    terjadwal,
    menungguPelunasan,
    verifikasiPelunasan,
  ];

  static const List<String> historyStatuses = [
    selesai,
    ditolak,
    dibatalkan,
  ];

  /// Status yang dapat dibatalkan (sebelum pekerjaan selesai).
  static const List<String> cancellableStatuses = [
    menungguKonfirmasi,
    menungguDp,
    verifikasiDp,
    terjadwal,
  ];

  /// Status yang mengunci jadwal ballboy agar tidak bentrok.
  static const List<String> blockingScheduleStatuses = [
    menungguDp,
    verifikasiDp,
    terjadwal,
  ];

  /// Status yang sudah melibatkan pembayaran DP dari pelanggan.
  static const List<String> dpSubmittedStatuses = [
    verifikasiDp,
    terjadwal,
  ];

  static const List<String> mainFlow = [
    menungguKonfirmasi,
    menungguDp,
    verifikasiDp,
    terjadwal,
    menungguPelunasan,
    verifikasiPelunasan,
    selesai,
  ];

  static bool isActive(String status) => activeStatuses.contains(status);

  static bool canCancel(String status) => cancellableStatuses.contains(status);

  static Color colorOf(String status) {
    switch (status) {
      case menungguKonfirmasi:
        return const Color(0xFFD97706); // amber
      case menungguDp:
        return const Color(0xFFEA580C); // orange
      case verifikasiDp:
        return const Color(0xFF7C3AED); // purple
      case terjadwal:
        return const Color(0xFF0284C7); // sky blue
      case menungguPelunasan:
        return const Color(0xFF0D9488); // teal
      case verifikasiPelunasan:
        return const Color(0xFF4F46E5); // indigo
      case selesai:
        return const Color(0xFF16A34A); // green
      case ditolak:
        return const Color(0xFFDC2626); // red
      case dibatalkan:
        return const Color(0xFF64748B); // slate
      default:
        return const Color(0xFF475569);
    }
  }

  static Color backgroundColorOf(String status) {
    return colorOf(status).withValues(alpha: 0.12);
  }

  static IconData iconOf(String status) {
    switch (status) {
      case menungguKonfirmasi:
        return Icons.hourglass_top_rounded;
      case menungguDp:
        return Icons.payments_outlined;
      case verifikasiDp:
        return Icons.fact_check_outlined;
      case terjadwal:
        return Icons.event_available_rounded;
      case menungguPelunasan:
        return Icons.account_balance_wallet_outlined;
      case verifikasiPelunasan:
        return Icons.verified_outlined;
      case selesai:
        return Icons.check_circle_rounded;
      case ditolak:
        return Icons.cancel_rounded;
      case dibatalkan:
        return Icons.block_rounded;
      default:
        return Icons.receipt_long_outlined;
    }
  }
}

class CancellationReasonType {
  CancellationReasonType._();

  static const String pelanggan = 'pelanggan';
  static const String ballboy = 'ballboy';
  static const String hujan = 'hujan';
}
