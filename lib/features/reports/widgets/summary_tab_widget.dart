// lib/features/reports/screens/tabs/summary_tab.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class SummaryTabWidget extends StatelessWidget {
  final Map<String, dynamic> reportData;

  const SummaryTabWidget({super.key, required this.reportData});

  @override
  Widget build(BuildContext context) {
    // --- 1. Logika Perhitungan (Diperbarui) ---

    // Ambil data kegiatan dari semua minggu
    final kegiatanData =
        Map<String, List<dynamic>>.from(reportData['kegiatan'] ?? {});

    // Map untuk menyimpan total per jenis kegiatan
    final totalKehadiranPerJenis = <String, int>{};
    int grandTotalKehadiran = 0;

    // Loop setiap minggu dan setiap kegiatan untuk dijumlahkan
    kegiatanData.forEach((minggu, listKegiatan) {
      for (var item in listKegiatan) {
        final jenis = item['jenis'] as String?;
        final hadir = item['hadir'] as int? ?? 0;

        if (jenis != null && jenis.isNotEmpty) {
          totalKehadiranPerJenis[jenis] =
              (totalKehadiranPerJenis[jenis] ?? 0) + hadir;
          grandTotalKehadiran += hadir;
        }
      }
    });

    // --- 2. Tampilan UI Modern ---
    return Scaffold(
      backgroundColor: Colors.grey[50], // Background modern
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Header: Total Akumulasi ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Total Partisipasi",
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    grandTotalKehadiran.toString(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Akumulasi Semua Kegiatan",
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Icon(Icons.pie_chart_outline_rounded, color: Colors.grey[800]),
                const SizedBox(width: 10),
                Text(
                  "Rincian per Kegiatan",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // --- List Rincian ---
            if (totalKehadiranPerJenis.isEmpty)
              _buildEmptyState()
            else
              ...totalKehadiranPerJenis.entries.map((entry) {
                return _buildSummaryCard(
                    entry.key, entry.value, grandTotalKehadiran);
              }).toList(),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // --- Helper: Empty State ---
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Belum ada data kegiatan",
            style: GoogleFonts.poppins(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // --- Helper: Kartu Rincian Kegiatan ---
  Widget _buildSummaryCard(String jenis, int total, int grandTotal) {
    // Hitung persentase sederhana
    double percentage = grandTotal > 0 ? (total / grandTotal) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Ikon Jenis Kegiatan (Circular)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getColorForActivity(jenis).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getIconForActivity(jenis),
              color: _getColorForActivity(jenis),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),

          // Info Teks
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jenis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                // Progress Bar Kecil
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: Colors.grey[100],
                    color: _getColorForActivity(jenis),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Angka Total
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                total.toString(),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              Text(
                "Siswa",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper untuk Warna dinamis berdasarkan jenis kegiatan
  Color _getColorForActivity(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'paud':
        return Colors.orange;
      case 'bimbel':
        return Colors.blue;
      case 'komputer':
        return Colors.purple;
      case 'musik':
        return Colors.pink;
      case 'tari':
        return Colors.red;
      case 'keterampilan':
        return Colors.teal;
      default:
        return Colors.indigo;
    }
  }

  // Helper untuk Ikon dinamis
  IconData _getIconForActivity(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'paud':
        return Icons.child_care_rounded;
      case 'bimbel':
        return Icons.school_rounded;
      case 'komputer':
        return Icons.computer_rounded;
      case 'musik':
        return Icons.music_note_rounded;
      case 'tari':
        return Icons.emoji_people_rounded; // Atau iconsax
      case 'keterampilan':
        return Icons.brush_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
