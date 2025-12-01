// lib/features/admin_panel/screens/admin_dashboard_screen.dart
import 'package:aplikasi_laporan/features/admin_panel/screens/admin_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/models/request_model.dart';
import '../../auth/services/auth_service.dart';
import '../services/admin_service.dart';
// import 'create_profile_screen.dart'; // <-- TIDAK DIPERLUKAN LAGI UNTUK ALUR INI
import 'user_list_screen.dart';
import 'report_review_screen.dart';
import 'master_data_screen.dart';
import 'admin_stats_screen.dart';
import 'recap_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  // Daftar halaman tidak berubah
  static const List<Widget> _widgetOptions = <Widget>[
    AdminHomeScreen(),
    RegistrationRequestScreen(),
    UserListScreen(),
    ReportReviewScreen(),
    MasterDataScreen(),
    AdminStatsScreen(),
    RecapScreen(),
  ];

  // Judul tidak berubah
  static const List<String> _titles = <String>[
    "Admin: Dashboard",
    "Admin: Pendaftaran",
    "Admin: Manajemen Guru",
    "Admin: Peninjauan Laporan",
    "Admin: Master Data",
    "Admin: Statistik",
    "Admin: Rekap Tahunan",
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Bagian build ini tidak perlu diubah
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async => await authService.signOut(),
            tooltip: "Logout",
          )
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Agar semua label terlihat
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.how_to_reg),
            label: 'Pendaftaran',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Guru',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storage),
            label: 'Master Data',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Rekap',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- Widget untuk Halaman Pendaftaran (DI SINI KITA REVISI TOTAL) ---
class RegistrationRequestScreen extends StatefulWidget {
  const RegistrationRequestScreen({Key? key}) : super(key: key);
  @override
  State<RegistrationRequestScreen> createState() =>
      _RegistrationRequestScreenState();
}

class _RegistrationRequestScreenState extends State<RegistrationRequestScreen> {
  final AdminService _adminService = AdminService();

  // Kita buat variabel loading untuk satu item, agar tidak semua loading
  String _loadingRequestId = ''; // <-- TAMBAHAN

  // --- FUNGSI LAMA (SISTEM MANUAL) SUDAH TIDAK DIPAKAI ---
  // void _navigateToCreateProfile(RequestModel request) {
  //   Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //           builder: (context) => CreateProfileScreen(request: request)));
  // }

  // --- FUNGSI BARU (SISTEM OTOMATIS) ---
  Future<void> _processRequest(RequestModel request) async {
    setState(() {
      _loadingRequestId = request.id; // Set item ini sebagai loading
    });

    final result = await _adminService.approveRegistration(request);

    if (!mounted) return;

    // Tampilkan hasil di SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result),
        backgroundColor:
            result.contains('berhasil') ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );

    setState(() {
      _loadingRequestId = ''; // Hentikan loading
    });
  }
  // --- AKHIR FUNGSI BARU ---

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RequestModel>>(
      stream: _adminService.getRegistrationRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text("Tidak ada pendaftaran baru.",
                style: Theme.of(context).textTheme.headlineMedium),
          );
        }
        final requests = snapshot.data!;
        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(request.nama,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),

                // --- BAGIAN SUBTITLE TIDAK ADA PERUBAHAN ---
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text("Email: ${request.email}"),
                    const SizedBox(height: 4),
                    Text(
                        "Lokasi: ${request.lokasiPondasi}, ${request.provinsi}"),
                    const SizedBox(height: 4),
                    Text("Koordinator: ${request.koordinator}"),
                    const SizedBox(height: 4),
                    Text("Tahun Dimulai: ${request.tahunDimulai}"),
                    const SizedBox(height: 12),
                    Text(
                      "Diajukan pada: ${DateFormat('dd MMM yyyy, HH:mm').format(request.timestamp.toDate())}",
                      style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    // --- KITA BISA UBAH TEKS DI BAWAH INI ---
                    const Text("Tekan 'Proses' untuk persetujuan otomatis.",
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                // --- AKHIR BAGIAN SUBTITLE ---

                // --- BAGIAN TRAILING (TOMBOL) KITA UBAH TOTAL ---
                trailing: _loadingRequestId == request.id
                    ? const Padding(
                        padding: EdgeInsets.all(12.0), // Beri padding agar rapi
                        child: CircularProgressIndicator(),
                      )
                    : ElevatedButton(
                        onPressed: () => _processRequest(request),
                        child: const Text("Proses"),
                      ),
                // --- AKHIR BAGIAN TRAILING ---
              ),
            );
          },
        );
      },
    );
  }
}
