// lib/features/reports/screens/report_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/report_service.dart';
import 'package:aplikasi_laporan/features/reports/widgets/catatan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/keuangan_form_widget.dart';
import 'package:aplikasi_laporan/features/reports/widgets/kegiatan_form_widget.dart';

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
    _tabController = TabController(length: 3, vsync: this);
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
              body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
              body: Center(child: Text("Laporan tidak ditemukan.")));
        }

        final reportData = snapshot.data!.data() as Map<String, dynamic>;
        final bulan = reportData['bulan'] ?? 0;
        final tahun = reportData['tahun'] ?? 0;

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
        final namaBulan = bulanMap[bulan] ?? 'Tidak Diketahui';

        return Scaffold(
          appBar: AppBar(
            title: Text("Laporan $namaBulan $tahun"),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.assignment), text: "Kegiatan"),
                Tab(icon: Icon(Icons.attach_money), text: "Keuangan"),
                Tab(icon: Icon(Icons.notes), text: "Catatan"),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // --- ISI TAB KEGIATAN ---
              KegiatanFormWidget(
                documentId: widget.documentId,
                initialData:
                    Map<String, List<dynamic>>.from(reportData['kegiatan']),
                reportService: _reportService,
              ),
              // --- ISI TAB KEUANGAN ---
              KeuanganFormWidget(
                documentId: widget.documentId,
                initialData:
                    Map<String, List<dynamic>>.from(reportData['keuangan']),
                reportService: _reportService,
              ),
              // --- ISI TAB CATATAN ---
              CatatanFormWidget(
                documentId: widget.documentId,
                initialCatatan: reportData['catatanBulanan'],
                reportService: _reportService,
              ),
            ],
          ),
        );
      },
    );
  }
}
