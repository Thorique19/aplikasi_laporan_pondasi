// lib/features/reports/screens/report_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

// Import Tema Global
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

// Import widget-widget tab
import 'package:aplikasi_laporan/features/reports/widgets/kegiatan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/siswa_data_tab_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/catatan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/summary_tab_widget.dart';

class ReportDetailScreen extends StatefulWidget {
  final String documentId;
  const ReportDetailScreen({super.key, required this.documentId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen>
    with SingleTickerProviderStateMixin {
  final ReportService _reportService = ReportService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _reportService.getReportDetail(widget.documentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(),
              body: const Center(child: Text("Laporan tidak ditemukan.")));
        }

        final reportData = snapshot.data!.data() as Map<String, dynamic>;
        final bulan = reportData['bulan'] as int? ?? 0;
        final tahun = reportData['tahun'] as int? ?? 0;

        // Mapping nama bulan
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
        final namaBulan = bulanMap[bulan] ?? 'N/A';

        // Ambil data gambar untuk dikirim ke widget kegiatan
        final Map<String, dynamic> gambarData =
            Map<String, dynamic>.from(reportData['gambarKegiatan'] ?? {});

        return Scaffold(
          backgroundColor: AppColors.background, // Background tema
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 20, color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                Text(
                  "Detail Laporan",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "$namaBulan $tahun",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            // --- TAB BAR MODERN ---
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: Container(
                height: 60,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background, // Sesuaikan dengan background
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,

                  // WARNA AKTIF (HIJAU PONDASI)
                  labelColor: AppColors.primary,
                  // WARNA TIDAK AKTIF (ABU)
                  unselectedLabelColor: AppColors.textGrey,

                  labelStyle: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w600),
                  unselectedLabelStyle: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w500),

                  tabs: const [
                    Tab(
                      icon: Icon(Icons.assignment_rounded, size: 20),
                      text: "Kegiatan",
                      iconMargin: EdgeInsets.only(bottom: 2),
                    ),
                    Tab(
                      icon: Icon(Icons.groups_rounded, size: 20),
                      text: "Siswa",
                      iconMargin: EdgeInsets.only(bottom: 2),
                    ),
                    Tab(
                      icon: Icon(Icons.edit_note_rounded, size: 20),
                      text: "Catatan",
                      iconMargin: EdgeInsets.only(bottom: 2),
                    ),
                    Tab(
                      icon: Icon(Icons.pie_chart_rounded, size: 20),
                      text: "Ringkasan",
                      iconMargin: EdgeInsets.only(bottom: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              // 1. Tab Kegiatan
              KegiatanFormWidget(
                documentId: widget.documentId,
                initialData: Map<String, List<dynamic>>.from(
                    reportData['kegiatan'] ?? {}),
                reportService: _reportService,
                initialGambarData: gambarData,
              ),

              // 2. Tab Data Siswa
              SiswaDataTabWidget(
                documentId: widget.documentId,
                initialData:
                    Map<String, dynamic>.from(reportData['dataSiswa'] ?? {}),
                reportService: _reportService,
                bulan: bulan,
                tahun: tahun,
                lokasiPondasi: reportData['lokasiPondasi'] ?? '',
              ),

              // 3. Tab Catatan
              CatatanFormWidget(
                documentId: widget.documentId,
                initialCatatan: reportData['catatanBulanan'] ?? '',
                reportService: _reportService,
              ),

              // 4. Tab Ringkasan
              SummaryTabWidget(
                reportData: reportData,
              ),
            ],
          ),
        );
      },
    );
  }
}
