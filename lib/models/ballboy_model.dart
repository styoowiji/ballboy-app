import 'package:cloud_firestore/cloud_firestore.dart';

class BallboyModel {
  final String id;
  final String nama;
  final int usia;
  final String keahlian;
  final String pengalaman;
  final int tarifPerJam;
  final bool aktif;

  const BallboyModel({
    required this.id,
    required this.nama,
    required this.usia,
    required this.keahlian,
    required this.pengalaman,
    required this.tarifPerJam,
    required this.aktif,
  });

  /// Mengubah string keahlian dipisah koma menjadi daftar untuk chip UI.
  List<String> get daftarKeahlian => keahlian
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  factory BallboyModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawKeahlian = data['keahlian'];
    final keahlianText = rawKeahlian is List
        ? rawKeahlian.map((e) => e.toString()).join(', ')
        : (rawKeahlian ?? '').toString();

    return BallboyModel(
      id: doc.id,
      nama: (data['nama'] ?? '').toString(),
      usia: _toInt(data['usia']),
      keahlian: keahlianText,
      pengalaman: (data['pengalaman'] ?? '').toString(),
      tarifPerJam: _toInt(data['tarifPerJam']),
      aktif: data['aktif'] is bool ? data['aktif'] as bool : true,
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama.trim(),
        'usia': usia,
        'keahlian': keahlian.trim(),
        'pengalaman': pengalaman.trim(),
        'tarifPerJam': tarifPerJam,
        'aktif': aktif,
      };

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
