import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';

class UserModel {
  final String uid;
  final String nama;
  final String noHp;
  final String role;

  const UserModel({
    required this.uid,
    required this.nama,
    required this.noHp,
    required this.role,
  });

  bool get isAdmin => role == AppConstants.roleAdmin;

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel(
      uid: doc.id,
      nama: (data['nama'] ?? '').toString(),
      noHp: (data['noHp'] ?? '').toString(),
      role: (data['role'] ?? AppConstants.rolePelanggan).toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'noHp': noHp,
        'role': role,
      };

  UserModel copyWith({
    String? nama,
    String? noHp,
    String? role,
  }) {
    return UserModel(
      uid: uid,
      nama: nama ?? this.nama,
      noHp: noHp ?? this.noHp,
      role: role ?? this.role,
    );
  }
}
