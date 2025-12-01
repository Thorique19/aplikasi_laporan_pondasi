// lib/features/reports/screens/teacher_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // <-- Pastikan import ini ada
// import 'package:iconsax/iconsax.dart'; // <-- Import jika pakai Iconsax
import '../../auth/services/auth_service.dart'; // Diperlukan untuk Provider
import 'tabs/home_tab_screen.dart';
import 'tabs/report_list_tab_screen.dart';
import 'tabs/profile_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key}); // Gunakan super.key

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
    // Bungkus Scaffold dengan SafeArea
    return SafeArea(
      // <-- Widget SafeArea ditambahkan di sini
      child: Scaffold(
        // Tidak ada AppBar di sini

        // Body menampilkan widget sesuai index yang dipilih
        body: Center(
          child: _widgetOptions.elementAt(_selectedIndex),
        ),

        // Custom Bottom Navigation Bar
        bottomNavigationBar: _buildCustomBottomNavBar(),
      ),
    ); // <-- Akhir dari SafeArea
  }

  // --- Widget untuk Custom Bottom Navigation Bar ---
  Widget _buildCustomBottomNavBar() {
    // Warna tema
    final Color primaryColor = Colors.blue.shade700;
    final Color inactiveColor = Colors.grey.shade500;
    final Color activeColor = primaryColor;
    final Color backgroundColor = Colors.white;

    return Container(
      height: 75, // Tinggi NavBar (bisa disesuaikan jika perlu)
      decoration: BoxDecoration(
        color: backgroundColor,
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
        // Potong sesuai lengkungan
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        child: Row(
          // Gunakan Row untuk item NavBar
          mainAxisAlignment: MainAxisAlignment.spaceAround, // Sebar item merata
          children: [
            _buildNavItem(
              icon: Icons.list_alt_rounded, // Ganti dengan ikon pilihanmu
              label: 'Laporan',
              index: 0,
              isActive: _selectedIndex == 0,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: _onItemTapped,
            ),
            _buildNavItem(
              icon: Icons.home_rounded, // Ganti dengan ikon pilihanmu
              label: 'Home',
              index: 1,
              isActive: _selectedIndex == 1,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: _onItemTapped,
            ),
            _buildNavItem(
              icon: Icons.person_rounded, // Ganti dengan ikon pilihanmu
              label: 'Akun',
              index: 2,
              isActive: _selectedIndex == 2,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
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
    required Color activeColor,
    required Color inactiveColor,
    required ValueChanged<int> onTap,
  }) {
    return Expanded(
      // Agar setiap item lebarnya sama
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Pusatkan ikon dan label
          children: [
            AnimatedContainer(
              // Animasi warna dan ukuran ikon
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor.withOpacity(0.1)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isActive ? activeColor : inactiveColor,
                size: isActive ? 28 : 26, // Ikon sedikit membesar saat aktif
              ),
            ),
            const SizedBox(height: 2), // Jarak ikon ke label
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive
                    ? FontWeight.w600
                    : FontWeight.normal, // Teks bold saat aktif
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
} // Akhir State
