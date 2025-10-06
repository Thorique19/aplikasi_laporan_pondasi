// lib/features/admin_panel/services/admin_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/request_model.dart';
import 'package:aplikasi_laporan/core/models/user_model.dart';
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'dart:typed_data'; // Untuk konversi data
import 'package:intl/intl.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mengambil daftar master data (lokasi atau koordinator)
  Stream<List<String>> getMasterDataList(String docId) {
    return _firestore
        .collection('master_data')
        .doc(docId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data()!.containsKey('list')) {
        return List<String>.from(snapshot.data()!['list']);
      }
      return [];
    });
  }

// Menambah item baru ke daftar master data
  Future<String> addMasterDataItem(String docId, String newItem) async {
    try {
      await _firestore.collection('master_data').doc(docId).update({
        'list': FieldValue.arrayUnion([newItem])
      });
      return "'$newItem' berhasil ditambahkan.";
    } catch (e) {
      return "Gagal menambah: $e";
    }
  }

// Menghapus item dari daftar master data
  Future<String> removeMasterDataItem(String docId, String itemToRemove) async {
    try {
      await _firestore.collection('master_data').doc(docId).update({
        'list': FieldValue.arrayRemove([itemToRemove])
      });
      return "'$itemToRemove' berhasil dihapus.";
    } catch (e) {
      return "Gagal menghapus: $e";
    }
  }

  // --- FUNGSI UNTUK PENGUMUMAN ---
  Future<String> kirimPengumuman({
    required String judul,
    required String isi,
    required String namaAdmin,
  }) async {
    try {
      await _firestore.collection('pengumuman').add({
        'judul': judul,
        'isi': isi,
        'dibuatOleh': namaAdmin,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return "Pengumuman berhasil dikirim.";
    } catch (e) {
      return "Gagal mengirim pengumuman: $e";
    }
  }

  Stream<List<RequestModel>> getRegistrationRequests() {
    return _firestore
        .collection('registration_requests')
        .where('status', isEqualTo: 'pending')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RequestModel.fromFirestore(doc))
          .toList();
    });
  }

  // --- FUNGSI BARU UNTUK ALUR HYBRID ---
  Future<String> createProfileAndClearRequest({
    required String uid,
    required String requestId,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      // Gunakan 'WriteBatch' untuk memastikan kedua operasi berhasil atau gagal bersamaan
      final batch = _firestore.batch();

      // Operasi 1: Buat dokumen baru di 'users' dengan UID spesifik
      final userDocRef = _firestore.collection('users').doc(uid);
      batch.set(userDocRef, profileData);

      // Operasi 2: Hapus dokumen dari 'registration_requests'
      final requestDocRef =
          _firestore.collection('registration_requests').doc(requestId);
      batch.delete(requestDocRef);

      // Jalankan kedua operasi
      await batch.commit();

      return "Profil guru berhasil dibuat dan permintaan dihapus.";
    } catch (e) {
      return "Gagal memproses: $e";
    }
  }

  // Mengambil daftar semua guru yang sudah ada
  Stream<List<UserModel>> getGuruList() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    });
  }

  // Mengupdate data profil guru
  Future<String> updateUserProfile(
      String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return "Profil berhasil diupdate.";
    } catch (e) {
      return "Gagal mengupdate profil: $e";
    }
  }

  // Tambahkan fungsi-fungsi ini di dalam class AdminService

  // Fungsi untuk mendapatkan daftar semua lokasi pondasi yang unik
  Future<List<String>> getUniqueLokasi() async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .get();
    // Gunakan Set untuk otomatis menghilangkan duplikat
    final lokasiSet = <String>{};
    for (var doc in querySnapshot.docs) {
      final lokasi = doc.data()['lokasiPondasi'] as String?;
      if (lokasi != null && lokasi.isNotEmpty) {
        lokasiSet.add(lokasi);
      }
    }
    return lokasiSet.toList()..sort(); // Kembalikan sebagai list yang terurut
  }

  // Fungsi utama untuk mengambil laporan dengan filter
  Stream<List<ReportModel>> getFilteredReports(
      {String? lokasi, int? bulan, int? tahun}) {
    // Mulai dengan query dasar
    Query query = _firestore.collection('laporan_bulanan');

    // Terapkan filter jika ada
    if (lokasi != null && lokasi != 'Semua Lokasi') {
      query = query.where('lokasiPondasi', isEqualTo: lokasi);
    }
    if (bulan != null && bulan != 0) {
      query = query.where('bulan', isEqualTo: bulan);
    }
    if (tahun != null && tahun != 0) {
      query = query.where('tahun', isEqualTo: tahun);
    }

    // Selalu urutkan agar konsisten
    query = query
        .orderBy('tahun', descending: true)
        .orderBy('bulan', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ReportModel.fromFirestore(doc))
          .toList();
    });
  }

  // Gantikan seluruh fungsi exportReportsToCsv dengan versi baru ini
  Future<String> exportReportsToCsv(List<ReportModel> reports) async {
    if (reports.isEmpty) {
      return "Tidak ada data untuk diekspor.";
    }

    // 1. Siapkan data CSV (langkah ini sama)
    List<List<dynamic>> rows = [];
    rows.add([
      "ID Laporan",
      "Bulan",
      "Tahun",
      "Lokasi Pondasi",
      "Nama Guru",
      "Koordinator",
      "Terakhir Diupdate"
    ]);
    for (var report in reports) {
      rows.add([
        report.id,
        report.namaBulan,
        report.tahun,
        report.lokasiPondasi,
        report.namaGuru,
        report.koordinator,
        DateFormat('yyyy-MM-dd HH:mm').format(report.lastUpdated.toDate())
      ]);
    }
    String csvData = const ListToCsvConverter().convert(rows);

    // 2. Ubah String menjadi format Bytes
    final Uint8List bytes = Uint8List.fromList(csvData.codeUnits);
    final fileName =
        "Laporan_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv";

    // 3. Gunakan file_saver untuk menyimpan
    try {
      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: bytes,
        ext: 'csv',
        mimeType: MimeType.csv,
      );
      return "Berhasil! File sedang disimpan...";
    } catch (e) {
      return "Gagal menyimpan file: $e";
    }
  }

  // --- FUNGSI UNTUK DASHBOARD STATISTIK ---

  // Menghitung jumlah guru aktif
  Future<int> countGuruAktif() async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .where('status', isEqualTo: 'Aktif')
        .count()
        .get();
    return querySnapshot.count ?? 0;
  }

  // Menghitung jumlah pendaftaran yang masih pending
  Future<int> countPendaftaranPending() async {
    final querySnapshot = await _firestore
        .collection('registration_requests')
        .where('status', isEqualTo: 'pending')
        .count()
        .get();
    return querySnapshot.count ?? 0;
  }

  // Menghitung jumlah laporan yang masuk bulan ini
  Future<int> countLaporanBulanIni() async {
    final now = DateTime.now();
    final querySnapshot = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: now.year)
        .where('bulan', isEqualTo: now.month)
        .count()
        .get();
    return querySnapshot.count ?? 0;
  }

  // Mengambil beberapa laporan terbaru
  Stream<List<ReportModel>> getRecentReports({int limit = 5}) {
    return _firestore
        .collection('laporan_bulanan')
        .orderBy('lastUpdated', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportModel.fromFirestore(doc))
            .toList());
  }
}
