// lib/features/reports/services/report_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Mengambil profil user untuk mendapatkan data penting seperti lokasi, nama, dan koordinator
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile() async {
    if (_auth.currentUser == null) {
      throw Exception("User tidak login.");
    }
    return await _firestore
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .get();
  }

  /// Mengambil daftar laporan bulanan untuk lokasi user
  Stream<List<ReportModel>> getMonthlyReports(String lokasiPondasi) {
    return _firestore
        .collection('laporan_bulanan')
        .where('lokasiPondasi', isEqualTo: lokasiPondasi)
        .orderBy('tahun', descending: true)
        .orderBy('bulan', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportModel.fromFirestore(doc))
            .toList());
  }

  /// Fungsi baru untuk membuat laporan berdasarkan pilihan bulan dan tahun
  Future<String> createReportForMonthYear({
    required String lokasiPondasi,
    required int bulan,
    required int tahun,
  }) async {
    final docId = '${lokasiPondasi}_${bulan}_$tahun';
    final docRef = _firestore.collection('laporan_bulanan').doc(docId);

    final docSnapshot = await docRef.get();

    // Cek apakah laporan untuk bulan dan tahun itu sudah ada
    if (docSnapshot.exists) {
      throw Exception("Laporan untuk bulan dan tahun tersebut sudah ada.");
    }

    // Ambil data profil user yang sedang login untuk dicatat di laporan
    final userProfile = await getUserProfile();
    final namaGuru =
        userProfile.data()?['nama'] as String? ?? 'Nama Guru Tidak Ada';
    final koordinator = userProfile.data()?['koordinator'] as String? ??
        'Koordinator Tidak Ada';

    // Buat dokumen baru dengan data lengkap
    await docRef.set({
      'lokasiPondasi': lokasiPondasi,
      'guruId': _auth.currentUser!.uid,
      'bulan': bulan,
      'tahun': tahun,
      'lastUpdated': FieldValue.serverTimestamp(),
      'kegiatan': {
        'minggu1': [],
        'minggu2': [],
        'minggu3': [],
        'minggu4': [],
        'minggu5': []
      },
      'keuangan': {
        'minggu1': [],
        'minggu2': [],
        'minggu3': [],
        'minggu4': [],
        'minggu5': []
      },
      'catatanBulanan': '',
      'namaGuru': namaGuru,
      'koordinator': koordinator,
    });

    return "Laporan berhasil dibuat!";
  }

  /// Fungsi untuk mendapatkan detail satu laporan secara real-time
  Stream<DocumentSnapshot> getReportDetail(String documentId) {
    return _firestore.collection('laporan_bulanan').doc(documentId).snapshots();
  }

  /// Fungsi untuk menyimpan data kegiatan mingguan
  Future<void> updateKegiatan(
      String documentId, String minggu, List<Map<String, dynamic>> data) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'kegiatan.$minggu': data,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// Fungsi untuk menyimpan data keuangan mingguan
  Future<void> updateKeuangan(
      String documentId, String minggu, List<Map<String, dynamic>> data) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'keuangan.$minggu': data,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// Fungsi untuk menyimpan catatan bulanan
  Future<void> updateCatatan(String documentId, String catatan) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'catatanBulanan': catatan,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// Fungsi untuk menghapus dokumen laporan
  Future<void> deleteReport(String documentId) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).delete();
  }

  // Mengambil beberapa pengumuman terbaru
  Stream<QuerySnapshot> getPengumumanStream({int limit = 3}) {
    return _firestore
        .collection('pengumuman')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }
}
