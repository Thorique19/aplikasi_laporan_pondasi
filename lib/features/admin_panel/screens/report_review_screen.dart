import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/features/reports/screens/report_detail_screen.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class ReportReviewScreen extends StatefulWidget {
  const ReportReviewScreen({super.key});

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
    DateTime.now().year - 2,
    DateTime.now().year + 1,
    DateTime.now().year + 2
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

  Future<void> _exportToExcel(List<ReportModel> reports) async {
    setState(() => _isExporting = true);
    final result = await _adminService.exportReportsToCsv(reports);
    if (mounted) {
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result, style: GoogleFonts.poppins()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showAppBar = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              title: Text("Tinjauan Laporan",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: AppColors.textDark),
            )
          : null,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- 1. FILTER PANEL ---
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle),
                        child: const Icon(Iconsax.filter,
                            size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Text("Filter Data",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _modernDropdown(
                    value: _selectedLokasi,
                    items: _lokasiOptions
                        .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedLokasi = val!),
                    icon: Iconsax.location,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _modernDropdown(
                          value: _selectedBulan,
                          items: List.generate(
                              13,
                              (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text(_bulanOptions[i]))).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedBulan = val!),
                          icon: Iconsax.calendar_1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modernDropdown(
                          value: _selectedTahun,
                          items: _tahunOptions
                              .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t == 0 ? 'Tahun' : '$t')))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedTahun = val!),
                          icon: Iconsax.calendar_tick,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // --- 2. REPORT LIST ---
          StreamBuilder<List<ReportModel>>(
            stream: _adminService.getFilteredReports(
              lokasi: _selectedLokasi,
              bulan: _selectedBulan,
              tahun: _selectedTahun,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                    child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator())));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.search_status,
                            size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text("Tidak ada laporan ditemukan.",
                            style: GoogleFonts.poppins(
                                color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                );
              }

              final reports = snapshot.data!;
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == 0) {
                      // Header List + Tombol Export (Item pertama)
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            child: _isExporting
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _exportToExcel(reports),
                                      icon: const Icon(Iconsax.export_1,
                                          size: 20),
                                      label: Text(
                                          "Export ke Excel (${reports.length})",
                                          style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors
                                            .green.shade600, // Hijau Excel
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ),
                          ),
                          _buildReportItem(reports[0]),
                        ],
                      );
                    }
                    return _buildReportItem(reports[index]);
                  },
                  childCount: reports.length,
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildReportItem(ReportModel report) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: ListTile(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ReportDetailScreen(documentId: report.id))),
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                    DateFormat('MMM')
                        .format(DateTime(2000, report.bulan))
                        .toUpperCase(),
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppColors.primary)),
                Text("${report.tahun}",
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: AppColors.primary)),
              ],
            ),
          ),
          title: Text("Laporan ${report.namaBulan}",
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textDark)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Iconsax.user, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                    child: Text(report.namaGuru,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.black87),
                        overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Iconsax.location, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                    child: Text(report.lokasiPondasi,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.grey.shade600),
                        overflow: TextOverflow.ellipsis)),
              ]),
            ],
          ),
          trailing:
              const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _modernDropdown({
    required dynamic value,
    required List<DropdownMenuItem<dynamic>> items,
    required ValueChanged<dynamic> onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<dynamic>(
          value: value,
          isExpanded: true,
          icon:
              Icon(Iconsax.arrow_down_1, size: 18, color: Colors.grey.shade600),
          items: items,
          onChanged: onChanged,
          style: GoogleFonts.poppins(
              color: AppColors.textDark,
              fontSize: 13,
              fontWeight: FontWeight.w500),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
