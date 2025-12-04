// lib/core/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String nama;
  final String username;
  final String email;
  final String role;
  String status;
  final String lokasiPondasi;
  final String provinsi;
  final String tahunDimulai;
  final String koordinator;
  final String? photoUrl; // <-- TAMBAHAN

  UserModel({
    required this.uid,
    required this.nama,
    required this.username,
    required this.email,
    required this.role,
    required this.status,
    required this.lokasiPondasi,
    required this.provinsi,
    required this.tahunDimulai,
    required this.koordinator,
    this.photoUrl, // <-- TAMBAHAN
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      nama: data['nama'] ?? '',
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'guru',
      status: data['status'] ?? 'Non Aktif',
      lokasiPondasi: data['lokasiPondasi'] ?? '',
      provinsi: data['provinsi'] ?? '',
      tahunDimulai: data['tahunDimulai'] ?? '',
      koordinator: data['koordinator'] ?? '',
      photoUrl: data['photoUrl'], // <-- TAMBAHAN
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'username': username,
      'email': email,
      'role': role,
      'status': status,
      'lokasiPondasi': lokasiPondasi,
      'provinsi': provinsi,
      'tahunDimulai': tahunDimulai,
      'koordinator': koordinator,
      'photoUrl': photoUrl, // <-- TAMBAHAN
    };
  }
}
