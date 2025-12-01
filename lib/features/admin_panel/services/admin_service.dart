// lib/features/admin_panel/services/admin_service.dart

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import '../../../core/models/request_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/recap_model.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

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

  Future<String> createProfileAndClearRequest({
    required String uid,
    required String requestId,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      final batch = _firestore.batch();
      final userDocRef = _firestore.collection('users').doc(uid);
      batch.set(userDocRef, profileData);
      final requestDocRef =
          _firestore.collection('registration_requests').doc(requestId);
      batch.delete(requestDocRef);
      await batch.commit();
      return "Profil guru berhasil dibuat dan permintaan dihapus.";
    } catch (e) {
      return "Gagal memproses: $e";
    }
  }

  // --- FUNGSI BARU UNTUK OTOMATISASI PENUH ---
  Future<String> approveRegistration(RequestModel request) async {
    try {
      // --- PERBAIKAN DIMULAI DARI SINI ---

      // 1. Dapatkan user yang sedang login saat ini
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // Ini seharusnya tidak akan pernah terjadi jika sudah lolos AuthGate
        return "Error Kritis: Tidak ada user yang login di aplikasi.";
      }

      // 2. PAKSA REFRESH TOKEN
      // Ini adalah kunci untuk memperbaiki error 'UNAUTHENTICATED'
      // Kita minta token baru ke Firebase sebelum memanggil function
      print('Memaksa refresh token sebelum memanggil function...');
      await user.getIdToken(true); // 'true' berarti paksa refresh
      print('Token berhasil di-refresh.');

      // --- AKHIR PERBAIKAN ---

      // 3. Panggil Cloud Function (kode ini tetap sama)
      final HttpsCallable callable =
          _functions.httpsCallable('processRegistrationAndSendEmail');

      final String username =
          request.email.split('@').first.replaceAll('.', '_');

      final result = await callable.call(<String, dynamic>{
        'requestId': request.id,
        'email': request.email,
        'nama': request.nama,
        'username': username,
        'lokasiPondasi': request.lokasiPondasi,
        'provinsi': request.provinsi,
        'tahunDimulai': request.tahunDimulai,
        'koordinator': request.koordinator,
      });

      return result.data['message'] as String? ??
          'Proses berhasil tanpa pesan.';
    } on FirebaseFunctionsException catch (e) {
      print('Functions Error: ${e.code} - ${e.message}');
      return e.message ?? 'Error dari Cloud Function.';
    } catch (e) {
      print('General Error: $e');
      return 'Terjadi error: $e';
    }
  }

  // --- FUNGSI UNTUK MANAJEMEN GURU ---
  Stream<List<UserModel>> getGuruList() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    });
  }

  Future<String> updateUserProfile(
      String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return "Profil berhasil diupdate.";
    } catch (e) {
      return "Gagal mengupdate profil: $e";
    }
  }

  // --- FUNGSI UNTUK MASTER DATA ---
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
      await _firestore.collection('master_data').doc(docId).update({
        'list': FieldValue.arrayUnion([newItem])
      });
      return "'$newItem' berhasil ditambahkan.";
    } catch (e) {
      if (e is FirebaseException && e.code == 'not-found') {
        await _firestore.collection('master_data').doc(docId).set({
          'list': [newItem]
        });
        return "'$newItem' berhasil ditambahkan.";
      }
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

  // --- FUNGSI UNTUK DASHBOARD STATISTIK ---
  Future<int> countGuruAktif() async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .where('status', isEqualTo: 'Aktif')
        .count()
        .get();
    return querySnapshot.count ?? 0;
  }

  Future<int> countPendaftaranPending() async {
    final querySnapshot = await _firestore
        .collection('registration_requests')
        .where('status', isEqualTo: 'pending')
        .count()
        .get();
    return querySnapshot.count ?? 0;
  }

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

  Future<List<ReportModel>> getReportsForYear(int tahun) async {
    final querySnapshot = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: tahun)
        .get();
    return querySnapshot.docs
        .map((doc) => ReportModel.fromFirestore(doc))
        .toList();
  }

  // --- FUNGSI UNTUK PENINJAUAN & EXPORT LAPORAN ---
  Future<List<String>> getUniqueLokasi() async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .get();
    final lokasiSet = <String>{};
    for (var doc in querySnapshot.docs) {
      final lokasi = doc.data()['lokasiPondasi'] as String?;
      if (lokasi != null && lokasi.isNotEmpty) {
        lokasiSet.add(lokasi);
      }
    }
    return lokasiSet.toList()..sort();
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

    try {
      // 2. Simpan file CSV ke direktori temporer aplikasi
      final directory = await getTemporaryDirectory();
      final path = directory.path;
      final fileName =
          "Laporan_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv";
      final file = File('$path/$fileName');
      await file.writeAsString(csvData);

      // 3. Gunakan share_plus untuk membagikan file tersebut
      final xfile = XFile(file.path);
      await Share.shareXFiles([xfile],
          text: 'Berikut adalah hasil export laporan.');

      return "Silakan pilih aplikasi untuk menyimpan file.";
    } catch (e) {
      return "Gagal membagikan file: $e";
    }
  }

  // Tambahkan fungsi ini di dalam class AdminService

  // --- FUNGSI UNTUK REKAP TAHUNAN ---
  Future<List<RecapModel>> generateAnnualRecap(int tahun) async {
    // 1. Ambil semua laporan di tahun yang dipilih
    final reportSnapshot = await _firestore
        .collection('laporan_bulanan')
        .where('tahun', isEqualTo: tahun)
        .get();

    final allReports = reportSnapshot.docs.map((doc) => doc.data()).toList();

    // 2. Ambil semua lokasi unik dari master data
    final lokasiDoc =
        await _firestore.collection('master_data').doc('lokasi').get();
    final allLokasi = List<String>.from(lokasiDoc.data()?['list'] ?? []);

    List<RecapModel> recapList = [];

    // 3. Lakukan perhitungan untuk setiap lokasi
    for (String lokasi in allLokasi) {
      // Filter laporan hanya untuk lokasi ini
      final reportsForLokasi = allReports
          .where((report) => report['lokasiPondasi'] == lokasi)
          .toList();

      if (reportsForLokasi.isNotEmpty) {
        int totalPesertaBaru = 0;
        int totalLulus = 0;
        int totalPesertaPelatihan = 0;
        int pesertaLama = 0;

        // Ambil data peserta lama dari laporan bulan pertama yang ditemukan (misal: Januari)
        reportsForLokasi.sort((a, b) => a['bulan'].compareTo(b['bulan']));
        final firstReportDataSiswa = reportsForLokasi.first['dataSiswa'];
        if (firstReportDataSiswa != null) {
          pesertaLama = firstReportDataSiswa['awalBulan'] ?? 0;
        }

        // Jumlahkan data dari semua laporan bulanan
        for (var report in reportsForLokasi) {
          final dataSiswa = report['dataSiswa'];
          if (dataSiswa != null) {
            totalPesertaBaru += (dataSiswa['baruMasuk'] as int?) ?? 0;
            totalLulus += (dataSiswa['lulusKeluar'] as int?) ?? 0;
            totalPesertaPelatihan +=
                (dataSiswa['pesertaPelatihan'] as int?) ?? 0;
          }
        }

        final jumlahKeseluruhan = pesertaLama + totalPesertaBaru;

        recapList.add(RecapModel(
          lokasi: lokasi,
          pesertaBaru: totalPesertaBaru,
          pesertaLama: pesertaLama,
          lulus: totalLulus,
          jumlahKeseluruhan: jumlahKeseluruhan,
          pesertaPelatihan: totalPesertaPelatihan,
        ));
      }
    }

    return recapList;
  }
}
