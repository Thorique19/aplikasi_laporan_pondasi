// lib/features/reports/screens/report_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/report_service.dart';
import 'package:aplikasi_laporan/features/reports/widgets/catatan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/kegiatan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/siswa_data_tab_widget.dart';
import 'package:aplikasi_laporan/features/reports/screens/tabs/summary_tab.dart';

class ReportDetailScreen extends StatefulWidget {
  final String documentId;
  const ReportDetailScreen({Key? key, required this.documentId})
      : super(key: key);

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
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final reportData = snapshot.data!.data() as Map<String, dynamic>;
        final bulan = reportData['bulan'] as int? ?? 0;
        final tahun = reportData['tahun'] as int? ?? 0;
        final lokasiPondasi = reportData['lokasiPondasi'] as String? ?? '';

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
        final Map<String, dynamic> gambarData =
            Map<String, dynamic>.from(reportData['gambarKegiatan'] ?? {});

        return Scaffold(
          appBar: AppBar(
            title: Text("Laporan $namaBulan $tahun"),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: const [
                Tab(icon: Icon(Icons.assignment), text: "Kegiatan"),
                Tab(icon: Icon(Icons.people), text: "Data Siswa"),
                Tab(icon: Icon(Icons.notes), text: "Catatan"),
                Tab(icon: Icon(Icons.summarize), text: "Ringkasan"),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              KegiatanFormWidget(
                documentId: widget.documentId,
                initialData: Map<String, List<dynamic>>.from(
                    reportData['kegiatan'] ?? {}),
                reportService: _reportService,
                initialGambarData: gambarData,
              ),
              SiswaDataTabWidget(
                documentId: widget.documentId,
                initialData:
                    Map<String, dynamic>.from(reportData['dataSiswa'] ?? {}),
                reportService: _reportService,
                bulan: bulan,
                tahun: tahun,
                lokasiPondasi: lokasiPondasi,
              ),
              CatatanFormWidget(
                documentId: widget.documentId,
                initialCatatan: reportData['catatanBulanan'] ?? '',
                reportService: _reportService,
              ),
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
