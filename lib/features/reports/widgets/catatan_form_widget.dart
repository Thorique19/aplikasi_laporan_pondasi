// lib/features/reports/widgets/catatan_form_widget.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

class CatatanFormWidget extends StatefulWidget {
  final String documentId;
  final String initialCatatan;
  final ReportService reportService;

  const CatatanFormWidget({
    super.key,
    required this.documentId,
    required this.initialCatatan,
    required this.reportService,
  });

  @override
  State<CatatanFormWidget> createState() => _CatatanFormWidgetState();
}

class _CatatanFormWidgetState extends State<CatatanFormWidget> {
  late final TextEditingController _catatanController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _catatanController = TextEditingController(text: widget.initialCatatan);
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _simpanCatatan() async {
    setState(() => _isLoading = true);
    try {
      await widget.reportService.updateCatatan(
        widget.documentId,
        _catatanController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.green.shade600,
              content: Row(children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 10),
                Text("Catatan berhasil disimpan!", style: GoogleFonts.poppins())
              ])),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red.shade600,
              content: Text("Gagal menyimpan catatan: $e",
                  style: GoogleFonts.poppins())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // 1. Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.edit_note_rounded,
                            color: Colors.orange.shade700, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Catatan & Evaluasi",
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87)),
                            Text(
                                "Tuliskan kendala, saran, atau rangkuman kegiatan bulan ini.",
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200)),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: TextFormField(
                        controller: _catatanController,
                        maxLines: 20,
                        minLines: 10,
                        style: GoogleFonts.poppins(
                            fontSize: 14, height: 1.5, color: Colors.black87),
                        decoration: InputDecoration(
                          hintText: "Mulai menulis catatan di sini...",
                          hintStyle:
                              GoogleFonts.poppins(color: Colors.grey[400]),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.all(20),
                          fillColor: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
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
                    offset: const Offset(0, -4))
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
                        icon:
                            const Icon(Icons.save_rounded, color: Colors.white),
                        label: const Text("Simpan Catatan"),
                        onPressed: _simpanCatatan,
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
}
