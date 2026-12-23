import 'constants.dart';

class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email wajib diisi';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? phoneNumber(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) return 'Nomor HP wajib diisi';
    final regex = RegExp(r'^(08|\+628|628)\d{7,12}$');
    if (!regex.hasMatch(cleaned)) {
      return 'Gunakan nomor HP valid (contoh: 081234567890)';
    }
    return null;
  }

  static String normalizePhone(String value) {
    final cleaned = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.startsWith('+62')) {
      return '0${cleaned.substring(3)}';
    }
    if (cleaned.startsWith('62')) {
      return '0${cleaned.substring(2)}';
    }
    return cleaned;
  }

  static String? ballboyAge(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Usia wajib diisi';
    final age = int.tryParse(trimmed);
    if (age == null) return 'Usia harus berupa angka';
    if (age < AppConstants.minBallboyAge) {
      return 'Usia minimal ${AppConstants.minBallboyAge} tahun';
    }
    if (age > 70) return 'Usia tidak valid';
    return null;
  }

  static String? hourlyRate(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 'Tarif per jam wajib diisi';
    final rate = int.tryParse(digits);
    if (rate == null || rate <= 0) return 'Tarif harus lebih dari 0';
    return null;
  }

  static String? futureSchedule(DateTime? dateTime) {
    if (dateTime == null) return 'Tanggal dan jam mulai wajib dipilih';
    if (!dateTime.isAfter(DateTime.now())) {
      return 'Jadwal tidak boleh di waktu lampau';
    }
    return null;
  }
}
