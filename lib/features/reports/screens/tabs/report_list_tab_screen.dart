// lib/features/reports/screens/tabs/report_list_tab_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import 'package:iconsax/iconsax.dart'; // Pastikan iconsax ada di pubspec.yaml

import '../../models/report_model.dart';
import '../../services/report_service.dart';
import '../../screens/report_detail_screen.dart';
import '../../widgets/siswa_data_tab_widget.dart';

class ReportListTabScreen extends StatefulWidget {
  const ReportListTabScreen({super.key});

  @override
  State<ReportListTabScreen> createState() => _ReportListTabScreenState();
}

class _ReportListTabScreenState extends State<ReportListTabScreen> {
  final ReportService _reportService = ReportService();
  String? _lokasiPondasiCache;
  final TextEditingController _searchController = TextEditingController();
  bool _isNavigatingToStudentData = false;

  @override
  void initState() {
    super.initState();
    _fetchLokasiPondasi();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLokasiPondasi() async {
    try {
      final userProfile = await _reportService.getUserProfile();
      if (mounted && userProfile.exists) {
        final userData = userProfile.data() as Map<String, dynamic>;
        setState(() {
          _lokasiPondasiCache = userData['lokasiPondasi'] as String?;
        });
      }
    } catch (e) {
      print("Error fetching user profile: $e");
    }
  }

  // --- NAVIGASI DATA SISWA ---
  Future<void> _navigateToStudentData() async {
    if (_lokasiPondasiCache == null || _lokasiPondasiCache!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Lokasi pondasi belum dimuat. Tunggu sebentar...')));
      return;
    }

    setState(() => _isNavigatingToStudentData = true);

    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;
    final isGanjil = currentMonth >= 7;
    final semester = isGanjil ? "Ganjil" : "Genap";
    final tahunAjaran = isGanjil
        ? "$currentYear/${currentYear + 1}"
        : "${currentYear - 1}/$currentYear";
    final currentDocId = '${_lokasiPondasiCache}_${currentMonth}_$currentYear';

    try {
      try {
        await _reportService.createReportForMonthYear(
          lokasiPondasi: _lokasiPondasiCache!,
          bulan: currentMonth,
          tahun: currentYear,
        );
      } catch (_) {}

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textDark, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Column(
                  children: [
                    Text(
                      "Data Siswa",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.textDark),
                    ),
                    Text(
                      "Sem. $semester T.A. $tahunAjaran",
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              body: SiswaDataTabWidget(
                documentId: currentDocId,
                reportService: _reportService,
                bulan: currentMonth,
                tahun: currentYear,
                lokasiPondasi: _lokasiPondasiCache!,
                initialData: const {},
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isNavigatingToStudentData = false);
    }
  }

  // --- DIALOG BUAT LAPORAN ---
  void _showCreateReportDialog(String lokasiPondasi) {
    int selectedBulan = DateTime.now().month;
    int selectedTahun = DateTime.now().year;

    final List<String> namaBulan = [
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
    final List<int> tahunList = [
      DateTime.now().year,
      DateTime.now().year - 1,
      DateTime.now().year - 2,
      DateTime.now().year + 1,
      DateTime.now().year + 2
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Laporan Baru",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selectedBulan,
                decoration: InputDecoration(
                  labelText: 'Bulan',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Iconsax.calendar_1,
                      color: AppColors.primaryDark),
                ),
                items: List.generate(
                    12,
                    (i) => DropdownMenuItem(
                        value: i + 1, child: Text(namaBulan[i]))),
                onChanged: (v) => setDialogState(() => selectedBulan = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: selectedTahun,
                decoration: InputDecoration(
                  labelText: 'Tahun',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Iconsax.calendar_tick,
                      color: AppColors.primaryDark),
                ),
                items: tahunList
                    .map((t) => DropdownMenuItem(value: t, child: Text("$t")))
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedTahun = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text("Batal",
                    style: GoogleFonts.poppins(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await _reportService.createReportForMonthYear(
                    lokasiPondasi: lokasiPondasi,
                    bulan: selectedBulan,
                    tahun: selectedTahun,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text("Laporan berhasil dibuat!")));
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        backgroundColor: Colors.red,
                        content: Text("Gagal: $e")));
                  }
                }
              },
              child: const Text("Buat"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- 1. HEADER (Title) ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Manajemen",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        color: AppColors.textDark,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      "Laporan Kegiatan",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 2. SEARCH BAR ---
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari laporan bulanan...',
                      hintStyle: GoogleFonts.poppins(
                          color: Colors.grey.shade400, fontSize: 13),
                      prefixIcon: const Icon(Iconsax.search_normal,
                          color: AppColors.primaryLight),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                ),
              ),
            ),

            // --- 3. ACTION BUTTONS GRID ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                        title: "Buat Baru",
                        subtitle: "Laporan Bulanan",
                        icon: Iconsax.add_circle,
                        color: AppColors.primaryDark,
                        onTap: () {
                          if (_lokasiPondasiCache != null) {
                            _showCreateReportDialog(_lokasiPondasiCache!);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildActionCard(
                        title: "Data Siswa",
                        subtitle: "Update Semester",
                        icon: Iconsax.profile_2user,
                        color: AppColors.accent,
                        isLoading: _isNavigatingToStudentData,
                        onTap: _navigateToStudentData,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 4. RIWAYAT TITLE ---
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  "Riwayat Laporan",
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark),
                ),
              ),
            ),

            // --- 5. REPORT LIST ---
            _lokasiPondasiCache == null
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()))
                : StreamBuilder<List<ReportModel>>(
                    stream:
                        _reportService.getMonthlyReports(_lokasiPondasiCache!),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                            child: Padding(
                                padding: EdgeInsets.all(40),
                                child: Center(
                                    child: CircularProgressIndicator())));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Iconsax.document,
                                    size: 60, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text("Belum ada laporan",
                                    style: GoogleFonts.poppins(
                                        color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      }

                      final reports = snapshot.data!;
                      final filtered = reports.where((r) {
                        final q = _searchController.text.toLowerCase();
                        return "laporan ${r.namaBulan} ${r.tahun}"
                            .toLowerCase()
                            .contains(q);
                      }).toList();

                      if (filtered.isEmpty) {
                        return const SliverToBoxAdapter(
                            child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: Text("Tidak ditemukan")),
                        ));
                      }

                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return _buildReportItem(filtered[index]);
                          },
                          childCount: filtered.length,
                        ),
                      );
                    },
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER: ACTION CARD ---
  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: color))
                    : Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textDark)),
              Text(subtitle,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().scale();
  }

  // --- WIDGET HELPER: REPORT ITEM ---
  Widget _buildReportItem(ReportModel report) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ]),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('MMM')
                    .format(DateTime(2024, report.bulan))
                    .toUpperCase(),
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryDark),
              ),
              Text(
                "${report.tahun}",
                style: GoogleFonts.poppins(
                    fontSize: 10, color: AppColors.primaryDark),
              ),
            ],
          ),
        ),
        title: Text(
          "Laporan ${report.namaBulan}",
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textDark),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.access_time, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              "Update: ${DateFormat('dd MMM').format(report.lastUpdated.toDate())}",
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: Colors.grey),
        ),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ReportDetailScreen(documentId: report.id)));
        },
      ),
    ).animate().fadeIn().slideX(begin: 0.1, curve: Curves.easeOut);
  }
}
