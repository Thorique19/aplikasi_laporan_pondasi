// lib/core/models/request_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  final String id;
  final String nama;
  final String email;
  final String lokasiPondasi;
  final String provinsi;
  final String tahunDimulai;
  final String koordinator;
  final Timestamp timestamp;

  RequestModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.lokasiPondasi,
    required this.provinsi,
    required this.tahunDimulai,
    required this.koordinator,
    required this.timestamp,
  });

  // Factory constructor untuk membuat instance RequestModel dari dokumen Firestore
  factory RequestModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RequestModel(
      id: doc.id,
      nama: data['nama'] ?? '',
      email: data['email'] ?? '',
      lokasiPondasi: data['lokasiPondasi'] ?? '',
      provinsi: data['provinsi'] ?? '',
      tahunDimulai: data['tahunDimulai'] ?? '',
      koordinator: data['koordinator'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }
}
