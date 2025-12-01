// lib/features/reports/services/report_service.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // --- FUNGSI BARU UNTUK GAMBAR ---
// Fungsi untuk memilih gambar
  Future<XFile?> pilihGambar(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // Kompres sedikit kualitas gambar
        maxWidth: 1080, // Batasi lebar gambar
      );
      return pickedFile;
    } catch (e) {
      print("Error memilih gambar: $e");
      return null;
    }
  }

// Fungsi untuk upload gambar dan update Firestore
  Future<String> uploadGambarKegiatan(
      String documentId, String minggu, XFile imageFile) async {
    try {
      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      final String filePath = 'laporan_bulanan/$documentId/$minggu/$fileName';
      final Reference storageRef = _storage.ref().child(filePath);

      // Upload file
      final UploadTask uploadTask = storageRef.putFile(File(imageFile.path));
      final TaskSnapshot snapshot = await uploadTask;

      // Dapatkan URL download
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      // Update Firestore: Tambahkan URL ke array minggu yang sesuai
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

// Fungsi untuk menghapus gambar dari Firestore dan Storage
  Future<String> hapusGambarKegiatan(
      String documentId, String minggu, String urlGambar) async {
    try {
      // 1. Hapus URL dari Firestore
      await _firestore.collection('laporan_bulanan').doc(documentId).update({
        'gambarKegiatan.$minggu': FieldValue.arrayRemove([urlGambar]),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      // 2. Hapus file dari Firebase Storage
      final Reference storageRef = _storage.refFromURL(urlGambar);
      await storageRef.delete();

      return "Gambar berhasil dihapus.";
    } catch (e) {
      print("Error hapus gambar: $e");
      // Jika error terjadi saat hapus dari storage, URL di Firestore mungkin sudah terhapus.
      // Kita anggap saja berhasil agar tidak membingungkan user.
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

  // --- FUNGSI BARU UNTUK MENGAMBIL DATA SISWA BULAN LALU ---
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
      return 0; // Jika laporan bulan lalu tidak ada, mulai dari 0
    } catch (e) {
      print("Error mengambil data bulan lalu: $e");
      return 0;
    }
  }

  // --- FUNGSI BARU UNTUK DATA SISWA ---
  Future<void> updateDataSiswa(
      String documentId, Map<String, int> dataSiswa) async {
    await _firestore.collection('laporan_bulanan').doc(documentId).update({
      'dataSiswa': dataSiswa,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }
}
