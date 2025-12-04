// lib/features/admin_panel/screens/admin_home_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart'; // Pastikan iconsax terinstall
import 'package:flutter_animate/flutter_animate.dart';

// Import Services & Models
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/features/reports/screens/report_detail_screen.dart';

// Import Screens Lain
import 'create_announcement_screen.dart';
import 'user_list_screen.dart';
import 'report_review_screen.dart';
import 'registration_request_screen.dart';

// Import Tema Global
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final AdminService _adminService = AdminService();

  Future<void> _refreshData() async {
    setState(() {}); // Trigger rebuild untuk refresh future builder
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- 1. HEADER ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Ringkasan",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Pantau perkembangan data terkini",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 2. STATS GRID (DIPERBAIKI) ---
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2, // Rasio kartu
                children: [
                  // Kartu 1: Guru Aktif (Hijau - Primary)
                  _buildStatCard(
                    title: 'Guru Aktif',
                    future: _adminService.countGuruAktif(),
                    icon: Iconsax.teacher,
                    color: AppColors.primary,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const UserListScreen())),
                  ),

                  // Kartu 2: Pendaftaran Pending (Kuning - Warning/Accent)
                  _buildStatCard(
                    title: 'Menunggu Verifikasi',
                    future: _adminService.countPendaftaranPending(),
                    icon: Iconsax.user_add,
                    color: AppColors.accent, // Kuning Emas
                    isWarning: true, // Teks gelap biar terbaca di kuning
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegistrationRequestScreen())),
                  ),

                  // Kartu 3: Laporan Bulan Ini (Hijau Muda/Teal)
                  _buildStatCard(
                    title: 'Laporan Masuk',
                    future: _adminService.countLaporanBulanIni(),
                    icon: Iconsax.document_text,
                    color: AppColors.primaryLight,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ReportReviewScreen())),
                  ),

                  // Kartu 4: Tombol Pengumuman (Putih/Aksi)
                  _buildActionCard(
                    title: "Buat Pengumuman",
                    icon: Iconsax.direct_notification,
                    color: AppColors.error, // Merah sebagai pembeda
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CreateAnnouncementScreen())),
                  ),
                ],
              ),
            ),

            // --- 3. HEADER LIST AKTIVITAS ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Laporan Terbaru",
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
            ),

            // --- 4. LIST DATA (SliverList) ---
            StreamBuilder<List<ReportModel>>(
              stream: _adminService.getRecentReports(
                  limit: 10), // Ambil 10 agar bisa scroll
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                      child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: CircularProgressIndicator())));
                }
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                      child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text("Error: ${snapshot.error}")));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200)),
                      child: Column(
                        children: [
                          Icon(Iconsax.folder_open,
                              size: 40, color: Colors.grey.shade300),
                          const SizedBox(height: 10),
                          Text("Belum ada aktivitas terbaru",
                              style: GoogleFonts.poppins(
                                  color: AppColors.textGrey)),
                        ],
                      ),
                    ),
                  );
                }

                final reports = snapshot.data!;

                // Render List menggunakan SliverList agar performa tinggi
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildReportItem(reports[index]),
                    childCount: reports.length,
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER 1: KARTU STATISTIK ---
  Widget _buildStatCard({
    required String title,
    required Future<int> future,
    required IconData icon,
    required Color color,
    bool isWarning = false,
    VoidCallback? onTap,
  }) {
    // Jika warna terang (kuning), teks harus gelap
    final textColor = isWarning ? AppColors.textDark : Colors.white;
    final iconColor = isWarning
        ? AppColors.textDark.withOpacity(0.8)
        : Colors.white.withOpacity(0.8);

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: textColor, size: 20),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<int>(
                      future: future,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: textColor));
                        }
                        return Text(
                          snapshot.data?.toString() ?? '0',
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            height: 1.0,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: textColor.withOpacity(0.8),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn().scale(duration: 300.ms);
  }

  // --- WIDGET HELPER 2: KARTU AKSI ---
  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Icon(Iconsax.arrow_right_3,
                        size: 16, color: Colors.grey.shade400)
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn().scale(duration: 400.ms);
  }

  // --- WIDGET HELPER 3: LIST ITEM LAPORAN ---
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              DateFormat('MMM')
                  .format(DateTime(2000, report.bulan))
                  .toUpperCase(),
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: AppColors.primary),
            ),
          ),
        ),
        title: Text(
          "Laporan ${report.namaBulan} ${report.tahun}",
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.textDark),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Iconsax.user, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    report.namaGuru,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: Colors.grey[700]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Iconsax.location, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    report.lokasiPondasi,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: Colors.grey[500]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormat('dd MMM').format(report.lastUpdated.toDate()),
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary),
            ),
            Text(
              DateFormat('HH:mm').format(report.lastUpdated.toDate()),
              style:
                  GoogleFonts.poppins(fontSize: 10, color: AppColors.textGrey),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      ReportDetailScreen(documentId: report.id)));
        },
      ),
    ).animate().fadeIn().slideX(begin: 0.1, curve: Curves.easeOut);
  }
}
