// lib/features/reports/widgets/siswa_data_tab_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import '../services/report_service.dart';

class SiswaDataTabWidget extends StatefulWidget {
  final String documentId;
  final Map<String, dynamic> initialData;
  final ReportService reportService;
  final int bulan;
  final int tahun;
  final String lokasiPondasi;

  const SiswaDataTabWidget({
    super.key,
    required this.documentId,
    required this.initialData,
    required this.reportService,
    required this.bulan,
    required this.tahun,
    required this.lokasiPondasi,
  });

  @override
  State<SiswaDataTabWidget> createState() => _SiswaDataTabWidgetState();
}

class _SiswaDataTabWidgetState extends State<SiswaDataTabWidget> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isFetchingPrevMonthData = true;

  late TextEditingController _awalBulanController;
  late TextEditingController _baruMasukController;
  late TextEditingController _lulusKeluarController;
  int _akhirBulan = 0;

  @override
  void initState() {
    super.initState();
    _awalBulanController = TextEditingController();
    _baruMasukController = TextEditingController();
    _lulusKeluarController = TextEditingController();

    _loadInitialData();

    _awalBulanController.addListener(_hitungTotal);
    _baruMasukController.addListener(_hitungTotal);
    _lulusKeluarController.addListener(_hitungTotal);
  }

  Future<void> _loadInitialData() async {
    final data = widget.initialData;

    if (data.isNotEmpty && data['awalBulan'] != null) {
      _awalBulanController.text = (data['awalBulan'] ?? 0).toString();
      _baruMasukController.text = (data['baruMasuk'] ?? 0).toString();
      _lulusKeluarController.text = (data['lulusKeluar'] ?? 0).toString();
      _hitungTotal();
      if (mounted) setState(() => _isFetchingPrevMonthData = false);
    } else {
      try {
        final jumlahAkhirBulanLalu =
            await widget.reportService.getJumlahSiswaAkhirBulanLalu(
          lokasiPondasi: widget.lokasiPondasi,
          bulanIni: widget.bulan,
          tahunIni: widget.tahun,
        );
        if (mounted) {
          setState(() {
            _awalBulanController.text = jumlahAkhirBulanLalu.toString();
            _baruMasukController.text = '0';
            _lulusKeluarController.text = '0';
            _isFetchingPrevMonthData = false;
            _hitungTotal();
          });
        }
      } catch (e) {
        print("Error load data bulan lalu: $e");
        if (mounted) setState(() => _isFetchingPrevMonthData = false);
      }
    }
  }

  @override
  void dispose() {
    _awalBulanController.dispose();
    _baruMasukController.dispose();
    _lulusKeluarController.dispose();
    super.dispose();
  }

  void _hitungTotal() {
    final awal = int.tryParse(_awalBulanController.text) ?? 0;
    final masuk = int.tryParse(_baruMasukController.text) ?? 0;
    final keluar = int.tryParse(_lulusKeluarController.text) ?? 0;
    setState(() {
      _akhirBulan = awal + masuk - keluar;
    });
  }

  Future<void> _simpanDataSiswa() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final dataToSave = {
        'awalBulan': int.tryParse(_awalBulanController.text) ?? 0,
        'baruMasuk': int.tryParse(_baruMasukController.text) ?? 0,
        'lulusKeluar': int.tryParse(_lulusKeluarController.text) ?? 0,
        'akhirBulan': _akhirBulan,
      };

      try {
        await widget.reportService
            .updateDataSiswa(widget.documentId, dataToSave);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.green.shade600,
            content: Row(children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 10),
              Text("Data siswa berhasil disimpan!",
                  style: GoogleFonts.poppins())
            ]),
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.red.shade600,
              content:
                  Text("Gagal menyimpan: $e", style: GoogleFonts.poppins())));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isFetchingPrevMonthData) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // 1. Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5))
                        ],
                      ),
                      child: Column(
                        children: [
                          Text("Total Siswa Akhir Bulan",
                              style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14)),
                          const SizedBox(height: 5),
                          Text(_akhirBulan.toString(),
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text("Otomatis Dihitung",
                                style: GoogleFonts.poppins(
                                    color: Colors.white, fontSize: 10)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text("Rincian Data",
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200)),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            _buildNumberInput(
                                controller: _awalBulanController,
                                label: 'Peserta Lama (Awal)',
                                icon: Icons.history_edu_rounded,
                                color: Colors.orange),
                            const SizedBox(height: 16),
                            _buildNumberInput(
                                controller: _baruMasukController,
                                label: 'Peserta Baru Masuk (+)',
                                icon: Icons.person_add_alt_1_rounded,
                                color: Colors.green),
                            const SizedBox(height: 16),
                            _buildNumberInput(
                                controller: _lulusKeluarController,
                                label: 'Siswa Lulus/Keluar (-)',
                                icon: Icons.person_remove_alt_1_rounded,
                                color: Colors.red),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),

          // 2. Tombol Simpan (Sticky)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4)),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _isLoading
                    ? const SizedBox(
                        height: 50,
                        child: Center(child: CircularProgressIndicator()))
                    : ElevatedButton.icon(
                        onPressed: _simpanDataSiswa,
                        icon:
                            const Icon(Icons.save_rounded, color: Colors.white),
                        label: const Text("Simpan Data Siswa"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberInput(
      {required TextEditingController controller,
      required String label,
      required IconData icon,
      required Color color}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 14),
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty)
          return 'Harap diisi (0 jika tidak ada)';
        return null;
      },
    );
  }
}
