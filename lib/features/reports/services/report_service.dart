// lib/features/reports/services/report_service.dart
import 'dart:io';
import 'dart:convert'; // Import baru untuk JSON
import 'dart:math'; // Untuk random

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import baru untuk Cache

import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // --- FUNGSI BANNER DENGAN CACHE (DIPINDAHKAN DARI UI) ---
  Future<List<String>> getBannerImagesWithCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const String keyTime = 'last_banner_fetch_time';
      const String keyData = 'banner_images_cache';

      // 1. Cek Cache Lokal
      final String? lastTimeStr = prefs.getString(keyTime);
      final String? cachedDataStr = prefs.getString(keyData);

      if (lastTimeStr != null && cachedDataStr != null) {
        final lastTime = DateTime.parse(lastTimeStr);
        // Jika cache belum 6 jam, pakai data lokal
        if (DateTime.now().difference(lastTime).inHours < 6) {
          final List<dynamic> decoded = jsonDecode(cachedDataStr);
          if (decoded.isNotEmpty) {
            // Konversi dynamic list ke List<String>
            return decoded.cast<String>();
          }
        }
      }

      // 2. Jika Cache Expired/Kosong, Ambil dari Firestore
      // Kita panggil fungsi internal yang sudah ada
      final List<String> newImages = await getRandomActivityImages(count: 5);

      // 3. Simpan ke Cache jika ada data
      if (newImages.isNotEmpty) {
        await prefs.setString(keyTime, DateTime.now().toIso8601String());
        await prefs.setString(keyData, jsonEncode(newImages));
      }

      return newImages;
    } catch (e) {
      print("Error di ReportService (getBanner): $e");
      return []; // Return list kosong agar UI tidak error/crash
    }
  }

  // Fungsi helper untuk menghapus cache (Berguna saat pull-to-refresh)
  Future<void> clearBannerCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('last_banner_fetch_time');
    await prefs.remove('banner_images_cache');
  }

  // --- FUNGSI GAMBAR ---
  Future<XFile?> pilihGambar(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      return pickedFile;
    } catch (e) {
      print("Error memilih gambar: $e");
      return null;
    }
  }

  Future<String> uploadGambarKegiatan(
      String documentId, String minggu, XFile imageFile) async {
    try {
      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      final String filePath = 'laporan_bulanan/$documentId/$minggu/$fileName';
      final Reference storageRef = _storage.ref().child(filePath);

      final UploadTask uploadTask = storageRef.putFile(File(imageFile.path));
      final TaskSnapshot snapshot = await uploadTask;

      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('laporan_bulanan').doc(documentId).update({
        'gambarKegiatan.$minggu': FieldValue.arrayUnion([downloadUrl]),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      return "Gambar berhasil diupload.";
    } catch (e) {
      print("Error upload gambar: $e");
      throw Exception("Gagal mengupload gambar: $e");
    }
  }

  Future<String> hapusGambarKegiatan(
      String documentId, String minggu, String urlGambar) async {
    try {
      await _firestore.collection('laporan_bulanan').doc(documentId).update({
        'gambarKegiatan.$minggu': FieldValue.arrayRemove([urlGambar]),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      final Reference storageRef = _storage.refFromURL(urlGambar);
      await storageRef.delete();

      return "Gambar berhasil dihapus.";
    } catch (e) {
      print("Error hapus gambar: $e");
      if (e is FirebaseException && e.code == 'object-not-found') {
        return "Gambar berhasil dihapus (file di storage tidak ditemukan).";
      }
      throw Exception("Gagal menghapus gambar: $e");
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile() async {
    if (_auth.currentUser == null) {
      throw Exception("User tidak login.");
    }
    return await _firestore
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .get();
  }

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

  Future<String> createReportForMonthYear({
    required String lokasiPondasi,
    required int bulan,
    required int tahun,
  }) async {
    final docId = '${lokasiPondasi}_${bulan}_$tahun';
    final docRef = _firestore.collection('laporan_bulanan').doc(docId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      throw Exception("Laporan untuk bulan dan tahun tersebut sudah ada.");
    }

    final userProfile = await getUserProfile();
    final namaGuru = userProfile.data()?['nama'] as String? ?? 'N/A';
    final koordinator = userProfile.data()?['koordinator'] as String? ?? 'N/A';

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
      'catatanBulanan': '',
      'namaGuru': namaGuru,
      'koordinator': koordinator,
      'dataSiswa': {},
      'gambarKegiatan': {
        'minggu1': [],
        'minggu2': [],
        'minggu3': [],
        'minggu4': [],
        'minggu5': []
      }
    });

    return "Laporan berhasil dibuat!";
  }

  Stream<DocumentSnapshot> getReportDetail(String documentId) {
    return _firestore.collection('laporan_bulanan').doc(documentId).snapshots();
  }

  Future<void> updateKegiatan(
      String documentId, String minggu, List<Map<String, dynamic>> data) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'kegiatan.$minggu': data,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCatatan(String documentId, String catatan) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'catatanBulanan': catatan,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReport(String documentId) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).delete();
  }

  Stream<QuerySnapshot> getPengumumanStream({int limit = 3}) {
    return _firestore
        .collection('pengumuman')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }

  Future<int> getJumlahSiswaAkhirBulanLalu({
    required String lokasiPondasi,
    required int bulanIni,
    required int tahunIni,
  }) async {
    int bulanLalu = bulanIni - 1;
    int tahunLalu = tahunIni;
    if (bulanLalu == 0) {
      bulanLalu = 12;
      tahunLalu = tahunIni - 1;
    }

    final docIdLalu = '${lokasiPondasi}_${bulanLalu}_$tahunLalu';

    try {
      final docSnapshot =
          await _firestore.collection('laporan_bulanan').doc(docIdLalu).get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        final dataSiswa = data['dataSiswa'] as Map<String, dynamic>?;
        return dataSiswa?['akhirBulan'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print("Error mengambil data bulan lalu: $e");
      return 0;
    }
  }

  Future<void> updateDataSiswa(
      String documentId, Map<String, int> dataSiswa) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'dataSiswa': dataSiswa,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<String> uploadProfilePicture(XFile imageFile) async {
    try {
      final String uid = _auth.currentUser!.uid;
      final String filePath = 'profile_images/$uid.jpg';
      final Reference storageRef = _storage.ref().child(filePath);

      final UploadTask uploadTask = storageRef.putFile(File(imageFile.path));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('users').doc(uid).update({
        'photoUrl': downloadUrl,
      });

      return downloadUrl;
    } catch (e) {
      throw Exception("Gagal upload foto profil: $e");
    }
  }

  Future<List<String>> getRandomActivityImages({int count = 5}) async {
    try {
      final querySnapshot = await _firestore
          .collection('laporan_bulanan')
          .orderBy('lastUpdated', descending: true)
          .limit(20)
          .get();

      List<String> allImages = [];

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final gambarMap = data['gambarKegiatan'] as Map<String, dynamic>?;

        if (gambarMap != null) {
          gambarMap.forEach((key, value) {
            if (value is List) {
              for (var url in value) {
                if (url is String && url.isNotEmpty) {
                  allImages.add(url);
                }
              }
            }
          });
        }
      }

      allImages.shuffle(Random());
      return allImages.take(count).toList();
    } catch (e) {
      print("Error fetching random images: $e");
      return [];
    }
  }
}
