// lib/features/reports/models/report_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final int bulan;
  final int tahun;
  final String lokasiPondasi;
  final Timestamp lastUpdated;
  final String namaGuru; // <-- TAMBAHAN
  final String koordinator; // <-- TAMBAHAN
  final Map<String, dynamic> dataSiswa;

  ReportModel({
    required this.id,
    required this.bulan,
    required this.tahun,
    required this.lokasiPondasi,
    required this.lastUpdated,
    required this.namaGuru,
    required this.koordinator,
    required this.dataSiswa,
  });

  factory ReportModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ReportModel(
      id: doc.id,
      bulan: data['bulan'] ?? 0,
      tahun: data['tahun'] ?? 0,
      lokasiPondasi: data['lokasiPondasi'] ?? '',
      lastUpdated: data['lastUpdated'] ?? Timestamp.now(),
      namaGuru: data['namaGuru'] ?? 'N/A',
      koordinator: data['koordinator'] ?? 'N/A',
      dataSiswa: data['dataSiswa'] ?? {},
    );
  }

  String get namaBulan {
    const bulanMap = {
      1: 'Januari',
      2: 'Februari',
      3: 'Maret',
      4: 'April',
      5: 'Mei',
      6: 'Juni',
      7: 'Juli',
      8: 'Agustus',
      9: 'September',
      10: 'Oktober',
      11: 'November',
      12: 'Desember'
    };
    return bulanMap[bulan] ?? 'Tidak Diketahui';
  }
}
