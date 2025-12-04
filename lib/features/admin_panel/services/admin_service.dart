// lib/features/admin_panel/services/admin_service.dart

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import '../../../core/models/request_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/recap_model.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'asia-southeast2');

  // --- FUNGSI UNTUK PENDAFTARAN ---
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

  // --- REVISI: CREATE PROFILE + UPDATE MASTER DATA ---
  Future<String> createProfileAndClearRequest({
    required String uid,
    required String requestId,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      final batch = _firestore.batch();

      // 1. Simpan Profil User
      final userDocRef = _firestore.collection('users').doc(uid);
      batch.set(userDocRef, profileData);

      // 2. Hapus Request
      final requestDocRef =
          _firestore.collection('registration_requests').doc(requestId);
      batch.delete(requestDocRef);

      // 3. --- UPDATE OTOMATIS MASTER DATA (Firestore Transaction like) ---
      // Gunakan SetOptions(merge: true) agar jika dokumen belum ada, akan dibuat

      // Tambah Lokasi
      if (profileData['lokasiPondasi'] != null) {
        final masterLokasiRef =
            _firestore.collection('master_data').doc('lokasi');
        batch.set(
            masterLokasiRef,
            {
              'list': FieldValue.arrayUnion([profileData['lokasiPondasi']])
            },
            SetOptions(merge: true));
      }

      // Tambah Koordinator
      if (profileData['koordinator'] != null) {
        final masterKoorRef =
            _firestore.collection('master_data').doc('koordinator');
        batch.set(
            masterKoorRef,
            {
              'list': FieldValue.arrayUnion([profileData['koordinator']])
            },
            SetOptions(merge: true));
      }
      // -----------------------------------------------------------

      await batch.commit();
      return "Profil guru berhasil dibuat dan Master Data diperbarui.";
    } catch (e) {
      return "Gagal memproses: $e";
    }
  }

// --- FUNGSI CLOUD FUNCTION (APPROVE OTOMATIS) ---
  Future<String> approveRegistration(RequestModel request) async {
    try {
      // Refresh Token agar permission Admin terbaca
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.getIdToken(true);
      }

      final HttpsCallable callable =
          _functions.httpsCallable('processRegistrationAndSendEmail');

      // --- LOGIKA USERNAME BARU (LOKASI + 2 DIGIT TAHUN) ---
      // 1. Bersihkan nama lokasi: Hapus spasi, ubah ke huruf kecil
      // Contoh: "Bandung Barat" -> "bandungbarat"
      final String cleanLokasi =
          request.lokasiPondasi.trim().replaceAll(' ', '').toLowerCase();

      // 2. Ambil 2 digit terakhir tahun dimulai
      // Contoh: "2025" -> "25"
      String yearSuffix = request.tahunDimulai.trim();
      if (yearSuffix.length >= 4) {
        yearSuffix = yearSuffix.substring(yearSuffix.length - 2);
      }

      // 3. Gabungkan
      // Hasil: "bandungbarat25"
      final String username = '$cleanLokasi$yearSuffix';
      // -----------------------------------------------------

      final result = await callable.call(<String, dynamic>{
        'requestId': request.id,
        'email': request.email,
        'nama': request.nama,
        'username': username, // Username yang dikirim sekarang format baru
        'lokasiPondasi': request.lokasiPondasi,
        'provinsi': request.provinsi,
        'tahunDimulai': request.tahunDimulai,
        'koordinator': request.koordinator,
      });

      return result.data['message'] as String? ?? 'Proses berhasil.';
    } on FirebaseFunctionsException catch (e) {
      print('Cloud Function Error: ${e.code} - ${e.message}');
      return e.message ?? 'Gagal memproses di server.';
    } catch (e) {
      return 'Terjadi error aplikasi: $e';
    }
  }

  // --- CRUD GURU & LAINNYA (Tidak Berubah Signifikan) ---

  Stream<List<UserModel>> getGuruList() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    });
  }

// --- FUNGSI HAPUS USER (MENGGUNAKAN CLOUD FUNCTIONS) ---
  Future<String> deleteUser(String uid) async {
    try {
      // Memanggil fungsi 'deleteUserAccount' di Cloud Functions
      final HttpsCallable callable =
          _functions.httpsCallable('deleteUserAccount');

      final result = await callable.call(<String, dynamic>{
        'uid': uid,
      });

      // Mengembalikan pesan sukses dari server
      return result.data['message'] as String? ?? "Data guru berhasil dihapus.";
    } on FirebaseFunctionsException catch (e) {
      // Menangkap error spesifik dari Cloud Functions (misal: permission-denied)
      print('Cloud Function Error: ${e.code} - ${e.message}');
      return "Gagal: ${e.message}";
    } catch (e) {
      // Error umum (koneksi, dll)
      return "Terjadi kesalahan: $e";
    }
  }

  Future<String> updateUserProfile(
      String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return "Profil berhasil diupdate.";
    } catch (e) {
      return "Gagal update: $e";
    }
  }

  // --- MASTER DATA ---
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

  Future<String> addMasterDataItem(String docId, String newItem) async {
    try {
      await _firestore.collection('master_data').doc(docId).set({
        'list': FieldValue.arrayUnion([newItem])
      }, SetOptions(merge: true)); // Gunakan set merge agar aman
      return "'$newItem' berhasil ditambahkan.";
    } catch (e) {
      return "Gagal menambah: $e";
    }
  }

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

  // --- PENGUMUMAN ---
  Stream<QuerySnapshot> getAllAnnouncements() {
    return _firestore
        .collection('pengumuman')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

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
      return "Gagal: $e";
    }
  }

  Future<String> updateAnnouncement(
      String docId, String judul, String isi) async {
    try {
      await _firestore.collection('pengumuman').doc(docId).update({
        'judul': judul,
        'isi': isi,
      });
      return "Update berhasil.";
    } catch (e) {
      return "Gagal update: $e";
    }
  }

  Future<String> deleteAnnouncement(String docId) async {
    try {
      await _firestore.collection('pengumuman').doc(docId).delete();
      return "Berhasil dihapus.";
    } catch (e) {
      return "Gagal hapus: $e";
    }
  }

  // --- STATISTIK & EXPORT ---
  Future<int> countGuruAktif() async {
    final qs = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .where('status', isEqualTo: 'Aktif')
        .count()
        .get();
    return qs.count ?? 0;
  }

  Future<int> countPendaftaranPending() async {
    final qs = await _firestore
        .collection('registration_requests')
        .where('status', isEqualTo: 'pending')
        .count()
        .get();
    return qs.count ?? 0;
  }

  Future<int> countLaporanBulanIni() async {
    final now = DateTime.now();
    final qs = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: now.year)
        .where('bulan', isEqualTo: now.month)
        .count()
        .get();
    return qs.count ?? 0;
  }

  Stream<List<ReportModel>> getRecentReports({int limit = 5}) {
    return _firestore
        .collection('laporan_bulanan')
        .orderBy('lastUpdated', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map((d) => ReportModel.fromFirestore(d)).toList());
  }

  Future<List<ReportModel>> getReportsForYear(int tahun) async {
    final qs = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: tahun)
        .get();
    return qs.docs.map((d) => ReportModel.fromFirestore(d)).toList();
  }

  Future<List<String>> getUniqueLokasi() async {
    final doc = await _firestore.collection('master_data').doc('lokasi').get();
    if (doc.exists && doc.data()!.containsKey('list')) {
      final list = List<String>.from(doc.data()!['list']);
      list.sort();
      return list;
    }
    return [];
  }

  Stream<List<ReportModel>> getFilteredReports(
      {String? lokasi, int? bulan, int? tahun}) {
    Query query = _firestore.collection('laporan_bulanan');
    if (lokasi != null && lokasi != 'Semua Lokasi') {
      query = query.where('lokasiPondasi', isEqualTo: lokasi);
    }
    if (bulan != null && bulan != 0) {
      query = query.where('bulan', isEqualTo: bulan);
    }
    if (tahun != null && tahun != 0) {
      query = query.where('tahun', isEqualTo: tahun);
    }
    // Batasi hasil agar tidak berat
    return query
        .orderBy('lastUpdated', descending: true)
        .limit(100)
        .snapshots()
        .map((s) => s.docs.map((d) => ReportModel.fromFirestore(d)).toList());
  }

  Future<String> exportReportsToCsv(List<ReportModel> reports) async {
    if (reports.isEmpty) return "Tidak ada data.";
    List<List<dynamic>> rows = [];
    rows.add(
        ["ID", "Bulan", "Tahun", "Lokasi", "Guru", "Koordinator", "Update"]);
    for (var r in reports) {
      rows.add([
        r.id,
        r.namaBulan,
        r.tahun,
        r.lokasiPondasi,
        r.namaGuru,
        r.koordinator,
        r.lastUpdated.toDate().toString()
      ]);
    }
    String csvData = const ListToCsvConverter().convert(rows);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/Laporan_Pondasi.csv');
      await file.writeAsString(csvData);
      await Share.shareXFiles([XFile(file.path)], text: 'Export Laporan');
      return "Membuka menu share...";
    } catch (e) {
      return "Gagal export: $e";
    }
  }

  Future<List<RecapModel>> generateAnnualRecap(int tahun) async {
    final reportSnapshot = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: tahun)
        .get();

    // Ambil Lokasi dari Master Data agar lengkap (walaupun belum ada laporan)
    final lokasiDoc =
        await _firestore.collection('master_data').doc('lokasi').get();
    List<String> allLokasi = [];
    if (lokasiDoc.exists) {
      allLokasi = List<String>.from(lokasiDoc.data()?['list'] ?? []);
    }

    List<RecapModel> recapList = [];
    final allReports = reportSnapshot.docs.map((d) => d.data()).toList();

    for (String lokasi in allLokasi) {
      final reportsForLokasi =
          allReports.where((r) => r['lokasiPondasi'] == lokasi).toList();

      int totalBaru = 0;
      int totalLulus = 0;
      int pesertaLama = 0; // Bisa diambil dari bulan Januari jika ada

      if (reportsForLokasi.isNotEmpty) {
        // Logic sederhana: Ambil data 'awalBulan' dari laporan bulan terkecil yg ada
        reportsForLokasi
            .sort((a, b) => (a['bulan'] as int).compareTo(b['bulan']));
        final first =
            reportsForLokasi.first['dataSiswa'] as Map<String, dynamic>?;
        if (first != null) pesertaLama = first['awalBulan'] ?? 0;

        for (var r in reportsForLokasi) {
          final d = r['dataSiswa'] as Map<String, dynamic>?;
          if (d != null) {
            totalBaru += (d['baruMasuk'] as int?) ?? 0;
            totalLulus += (d['lulusKeluar'] as int?) ?? 0;
            // Jika ada field lain silakan ditambahkan
          }
        }
      }

      recapList.add(RecapModel(
        lokasi: lokasi,
        pesertaBaru: totalBaru,
        pesertaLama: pesertaLama,
        lulus: totalLulus,
        jumlahKeseluruhan:
            pesertaLama + totalBaru - totalLulus, // Rumus sederhana
      ));
    }

    // Urutkan berdasarkan nama lokasi
    recapList.sort((a, b) => a.lokasi.compareTo(b.lokasi));

    return recapList;
  }
}
