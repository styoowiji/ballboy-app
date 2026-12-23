import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';
import '../utils/formatters.dart';

class BookingPricing {
  final int total;
  final int dp;
  final int sisa;

  const BookingPricing({
    required this.total,
    required this.dp,
    required this.sisa,
  });

  factory BookingPricing.calculate({
    required int tarifPerJam,
    required int durasi,
  }) {
    final total = tarifPerJam * durasi;
    final dp = (total * AppConstants.dpPercentage).round();
    final sisa = total - dp;
    return BookingPricing(total: total, dp: dp, sisa: sisa);
  }
}

class BookingModel {
  final String id;
  final String userId;
  final String ballboyId;
  final DateTime waktuMulai;
  final int durasi;
  final String lokasi;
  final String catatan;
  final int total;
  final int dp;
  final int sisa;
  final String status;
  final String? namaPengirim;
  final String? alasanPenolakan;
  final String? pengembalianDp;
  final String? metodePelunasan;
  final DateTime? createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.ballboyId,
    required this.waktuMulai,
    required this.durasi,
    required this.lokasi,
    required this.catatan,
    required this.total,
    required this.dp,
    required this.sisa,
    required this.status,
    this.namaPengirim,
    this.alasanPenolakan,
    this.pengembalianDp,
    this.metodePelunasan,
    this.createdAt,
  });

  DateTime get waktuSelesai => waktuMulai.add(Duration(hours: durasi));

  bool get isActive => BookingStatus.isActive(status);

  bool get canCancel => BookingStatus.canCancel(status);

  bool get needsDpRefundRecord =>
      status == BookingStatus.dibatalkan &&
      pengembalianDp != null &&
      pengembalianDp!.toLowerCase().contains('menunggu pengembalian');

  bool overlapsWith(DateTime otherStart, int otherDurationHours) {
    final otherEnd = otherStart.add(Duration(hours: otherDurationHours));
    return waktuMulai.isBefore(otherEnd) && otherStart.isBefore(waktuSelesai);
  }

  /// Menghitung catatan pengembalian DP sesuai aturan pembatalan.
  String buildRefundNote({
    required String reasonType,
    DateTime? now,
  }) {
    if (!BookingStatus.dpSubmittedStatuses.contains(status)) {
      return 'Tidak ada DP yang perlu dikembalikan';
    }

    final dpLabel = AppFormatters.rupiah(dp);
    switch (reasonType) {
      case CancellationReasonType.ballboy:
        return 'Menunggu pengembalian DP penuh ($dpLabel) - ballboy batal';
      case CancellationReasonType.hujan:
        return 'Menunggu pengembalian DP penuh ($dpLabel) - hujan';
      case CancellationReasonType.pelanggan:
      default:
        final reference = now ?? DateTime.now();
        final difference = waktuMulai.difference(reference);
        if (difference > const Duration(hours: 24)) {
          return 'Menunggu pengembalian DP penuh ($dpLabel) - pelanggan batal > 24 jam';
        }
        return 'DP hangus ($dpLabel) - pelanggan batal <= 24 jam';
    }
  }

  factory BookingModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return BookingModel(
      id: doc.id,
      userId: (data['userId'] ?? '').toString(),
      ballboyId: (data['ballboyId'] ?? '').toString(),
      waktuMulai: _toDateTime(data['waktuMulai']) ?? DateTime.now(),
      durasi: _toInt(data['durasi']),
      lokasi: (data['lokasi'] ?? '').toString(),
      catatan: (data['catatan'] ?? '').toString(),
      total: _toInt(data['total']),
      dp: _toInt(data['dp']),
      sisa: _toInt(data['sisa']),
      status: (data['status'] ?? BookingStatus.menungguKonfirmasi).toString(),
      namaPengirim: _nullableString(data['namaPengirim']),
      alasanPenolakan: _nullableString(data['alasanPenolakan']),
      pengembalianDp: _nullableString(data['pengembalianDp']),
      metodePelunasan: _nullableString(data['metodePelunasan']),
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'userId': userId,
        'ballboyId': ballboyId,
        'waktuMulai': Timestamp.fromDate(waktuMulai),
        'durasi': durasi,
        'lokasi': lokasi.trim(),
        'catatan': catatan.trim(),
        'total': total,
        'dp': dp,
        'sisa': sisa,
        'status': BookingStatus.menungguKonfirmasi,
        'namaPengirim': null,
        'alasanPenolakan': null,
        'pengembalianDp': null,
        'metodePelunasan': null,
        'createdAt': FieldValue.serverTimestamp(),
      };

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
