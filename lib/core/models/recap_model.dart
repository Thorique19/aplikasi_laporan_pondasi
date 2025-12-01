// lib/core/models/recap_model.dart

class RecapModel {
  final String lokasi;
  final int pesertaBaru;
  final int pesertaLama;
  final int lulus;
  final int jumlahKeseluruhan;
  final int pesertaPelatihan;

  RecapModel({
    required this.lokasi,
    this.pesertaBaru = 0,
    this.pesertaLama = 0,
    this.lulus = 0,
    this.jumlahKeseluruhan = 0,
    this.pesertaPelatihan = 0,
  });
}
