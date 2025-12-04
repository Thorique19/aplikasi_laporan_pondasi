// lib/features/reports/screens/teacher_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import Tema Global
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
// Import Tab Screens
import 'tabs/home_tab_screen.dart';
import 'tabs/report_list_tab_screen.dart';
import 'tabs/profile_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  // Tetapkan urutan tab sesuai keinginan (misal: Home di tengah)
  int _selectedIndex = 1; // Index 1 (Home) sebagai default

  // Urutan Widget disesuaikan dengan BottomNavBar
  static const List<Widget> _widgetOptions = <Widget>[
    ReportListTabScreen(), // Index 0
    HomeTabScreen(), // Index 1 (Default)
    ProfileScreen(), // Index 2
  ];

  // Fungsi untuk mengubah tab yang dipilih
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        // Ubah background scaffold agar sesuai tema global
        backgroundColor: AppColors.background,

        // Body menampilkan widget sesuai index yang dipilih
        // Gunakan IndexedStack agar state halaman tidak hilang saat pindah tab
        body: IndexedStack(
          index: _selectedIndex,
          children: _widgetOptions,
        ),

        // Custom Bottom Navigation Bar
        bottomNavigationBar: _buildCustomBottomNavBar(),
      ),
    );
  }

  // --- Widget untuk Custom Bottom Navigation Bar ---
  Widget _buildCustomBottomNavBar() {
    return Container(
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, -3), // Shadow ke atas
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              icon: Icons.list_alt_rounded,
              label: 'Laporan',
              index: 0,
              isActive: _selectedIndex == 0,
              onTap: _onItemTapped,
            ),
            _buildNavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              index: 1,
              isActive: _selectedIndex == 1,
              onTap: _onItemTapped,
            ),
            _buildNavItem(
              icon: Icons.person_rounded,
              label: 'Akun',
              index: 2,
              isActive: _selectedIndex == 2,
              onTap: _onItemTapped,
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget untuk setiap Item Navigasi ---
  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isActive,
    required ValueChanged<int> onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                // Gunakan AppColors.primary (Hijau) dengan opacity
                color: isActive
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                // Ikon aktif = Hijau (Primary), Tidak aktif = Abu-abu (textGrey)
                color: isActive ? AppColors.primary : AppColors.textGrey,
                size: isActive ? 28 : 26,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                // Teks aktif = Hijau, Tidak aktif = Abu-abu
                color: isActive ? AppColors.primary : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
