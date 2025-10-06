// lib/features/admin_panel/screens/admin_dashboard_screen.dart
import 'package:aplikasi_laporan/features/admin_panel/screens/admin_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/models/request_model.dart';
import '../../auth/services/auth_service.dart';
import '../services/admin_service.dart';
import 'create_profile_screen.dart';
import 'user_list_screen.dart';
import 'report_review_screen.dart';
import 'master_data_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  // Tambahkan halaman baru
  static const List<Widget> _widgetOptions = <Widget>[
    AdminHomeScreen(),
    RegistrationRequestScreen(),
    UserListScreen(),
    ReportReviewScreen(),
    MasterDataScreen(), // <-- HALAMAN BARU
  ];

  // Tambahkan judul baru
  static const List<String> _titles = <String>[
    "Admin: Dashboard",
    "Admin: Pendaftaran",
    "Admin: Manajemen Guru",
    "Admin: Peninjauan Laporan",
    "Admin: Master Data", // <-- JUDUL BARU
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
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
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// Di dalam file lib/features/admin_panel/screens/admin_dashboard_screen.dart

// --- Widget untuk Halaman Pendaftaran (kode lama kita ganti dengan ini) ---
class RegistrationRequestScreen extends StatefulWidget {
  const RegistrationRequestScreen({Key? key}) : super(key: key);
  @override
  State<RegistrationRequestScreen> createState() =>
      _RegistrationRequestScreenState();
}

class _RegistrationRequestScreenState extends State<RegistrationRequestScreen> {
  final AdminService _adminService = AdminService();

  void _navigateToCreateProfile(RequestModel request) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => CreateProfileScreen(request: request)));
  }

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

                // --- BAGIAN YANG DIPERBARUI ---
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text("Email: ${request.email}"),
                    const SizedBox(height: 4),
                    Text(
                        "Lokasi: ${request.lokasiPondasi}, ${request.provinsi}"),
                    const SizedBox(height: 4),
                    Text("Koordinator: ${request.koordinator}"), // <-- TAMBAHAN
                    const SizedBox(height: 4),
                    Text(
                        "Tahun Dimulai: ${request.tahunDimulai}"), // <-- TAMBAHAN
                    const SizedBox(height: 12),
                    Text(
                      "Diajukan pada: ${DateFormat('dd MMM yyyy, HH:mm').format(request.timestamp.toDate())}",
                      style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    const Text("Langkah 1/2: Buat akun manual di Auth Console",
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                // --- AKHIR BAGIAN YANG DIPERBARUI ---

                trailing: ElevatedButton(
                  onPressed: () => _navigateToCreateProfile(request),
                  child: const Text("Proses"),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
