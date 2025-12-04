// lib/features/admin_panel/screens/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart'; // Pastikan package iconsax ada

// Import Tema Global
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import '../../auth/services/auth_service.dart';

// Import Screens
import 'admin_home_screen.dart';
import 'user_list_screen.dart';
import 'report_review_screen.dart';
import 'master_data_screen.dart';
import 'admin_stats_screen.dart';
import 'recap_screen.dart';
import 'registration_request_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  // Daftar halaman sesuai urutan menu
  static const List<Widget> _widgetOptions = <Widget>[
    AdminHomeScreen(), // 0
    RegistrationRequestScreen(), // 1
    UserListScreen(), // 2
    ReportReviewScreen(), // 3
    MasterDataScreen(), // 4
    AdminStatsScreen(), // 5
    RecapScreen(), // 6
  ];

  // Judul halaman
  static const List<String> _titles = <String>[
    "Dashboard",
    "Verifikasi",
    "Manajemen",
    "Tinjauan Laporan",
    "Master Data",
    "Statistik Data",
    "Rekap Tahunan",
  ];

  // Menu Items Configuration
  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Iconsax.element_4, 'label': 'Dashboard'},
    {'icon': Iconsax.user_tick, 'label': 'Pendaftaran'},
    {'icon': Iconsax.people, 'label': 'Data Guru'},
    {'icon': Iconsax.document_text, 'label': 'Laporan'},
    {'icon': Iconsax.hierarchy, 'label': 'Master Data'},
    {'icon': Iconsax.chart_2, 'label': 'Statistik'},
    {'icon': Iconsax.archive_book, 'label': 'Rekapitulasi'},
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context); // Tutup drawer setelah klik
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      backgroundColor: AppColors.background,

      // --- APP BAR ---
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        actions: [
          // Indikator Admin
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.2))),
            child: Row(
              children: [
                const Icon(Iconsax.security_user,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text("ADMIN",
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary)),
              ],
            ),
          )
        ],
      ),

      // --- DRAWER (MENU SAMPING) ---
      drawer: Drawer(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.white,
        child: Column(
          children: [
            // 1. Header Drawer (Branding Pondasi)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.background,
                      child: Icon(Iconsax.setting_2, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Administrator",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Panel Kontrol Pondasi",
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // 2. List Menu
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                itemCount: _menuItems.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final bool isSelected = _selectedIndex == index;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _onItemTapped(index),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(
                                  color: AppColors.primary.withOpacity(0.2))
                              : Border.all(color: Colors.transparent),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _menuItems[index]['icon'],
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textGrey,
                              size: 22,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              _menuItems[index]['label'],
                              style: GoogleFonts.poppins(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textDark,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // 3. Tombol Logout
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                tileColor: AppColors.error.withOpacity(0.05),
                leading: const Icon(Iconsax.logout, color: AppColors.error),
                title: Text(
                  "Keluar",
                  style: GoogleFonts.poppins(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context); // Tutup drawer
                  await authService.signOut();
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),

      // --- BODY (CONTENT) ---
      body: _widgetOptions.elementAt(_selectedIndex),
    );
  }
}
