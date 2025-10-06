// lib/features/admin_panel/screens/report_review_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/features/reports/screens/report_detail_screen.dart';

// // Package untuk export, pastikan sudah ada di pubspec.yaml
// import 'package:csv/csv.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:open_file_plus/open_file_plus.dart';
// import 'dart:io';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'dart:html' as html;

class ReportReviewScreen extends StatefulWidget {
  const ReportReviewScreen({Key? key}) : super(key: key);

  @override
  State<ReportReviewScreen> createState() => _ReportReviewScreenState();
}

class _ReportReviewScreenState extends State<ReportReviewScreen> {
  final AdminService _adminService = AdminService();
  bool _isExporting = false;

  String _selectedLokasi = 'Semua Lokasi';
  int _selectedBulan = 0;
  int _selectedTahun = 0;

  List<String> _lokasiOptions = ['Semua Lokasi'];
  final List<String> _bulanOptions = [
    'Semua Bulan',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];
  final List<int> _tahunOptions = [
    0,
    DateTime.now().year,
    DateTime.now().year - 1,
    DateTime.now().year - 2
  ];

  @override
  void initState() {
    super.initState();
    _loadLokasiOptions();
  }

  Future<void> _loadLokasiOptions() async {
    final lokasi = await _adminService.getUniqueLokasi();
    if (mounted) {
      setState(() {
        _lokasiOptions = ['Semua Lokasi', ...lokasi];
      });
    }
  }

// Di dalam report_review_screen.dart
  Future<void> _exportToExcel(List<ReportModel> reports) async {
    setState(() => _isExporting = true);
    final result = await _adminService.exportReportsToCsv(reports);
    if (mounted) {
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                // --- BAGIAN YANG DIPERBAIKI ---
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  alignment: WrapAlignment.center,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedLokasi,
                      decoration: const InputDecoration(
                          labelText: 'Lokasi', border: OutlineInputBorder()),
                      items: _lokasiOptions
                          .map(
                              (l) => DropdownMenuItem(value: l, child: Text(l)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _selectedLokasi = val!),
                    ),
                    DropdownButtonFormField<int>(
                      value: _selectedBulan,
                      decoration: const InputDecoration(
                          labelText: 'Bulan', border: OutlineInputBorder()),
                      items: List.generate(
                          13,
                          (i) => DropdownMenuItem(
                              value: i, child: Text(_bulanOptions[i]))),
                      onChanged: (val) => setState(() => _selectedBulan = val!),
                    ),
                    DropdownButtonFormField<int>(
                      value: _selectedTahun,
                      decoration: const InputDecoration(
                          labelText: 'Tahun', border: OutlineInputBorder()),
                      items: _tahunOptions
                          .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t == 0 ? 'Semua' : t.toString())))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedTahun = val!),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReportModel>>(
              stream: _adminService.getFilteredReports(
                lokasi: _selectedLokasi,
                bulan: _selectedBulan,
                tahun: _selectedTahun,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                        "Error: ${snapshot.error}. Mungkin perlu indeks baru. Cek Debug Console untuk link.",
                        textAlign: TextAlign.center),
                  ));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child:
                          Text("Tidak ada laporan yang cocok dengan filter."));
                }

                final reports = snapshot.data!;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: _isExporting
                          ? const CircularProgressIndicator()
                          : ElevatedButton.icon(
                              onPressed: () => _exportToExcel(reports),
                              icon: const Icon(Icons.download),
                              label: Text(
                                  "Export ${reports.length} Laporan ke Excel"),
                              style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 40)),
                            ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final report = reports[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            child: ListTile(
                              title: Text(
                                  "Laporan ${report.namaBulan} ${report.tahun}"),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Lokasi: ${report.lokasiPondasi}"),
                                  Text("Koordinator: ${report.koordinator}"),
                                  Text(
                                      "Diupdate oleh: ${report.namaGuru} pada ${DateFormat('dd MMM yyyy').format(report.lastUpdated.toDate())}"),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReportDetailScreen(
                                        documentId: report.id),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
