// lib/features/admin_panel/screens/admin_home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_announcement_screen.dart';
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/features/reports/screens/report_detail_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final AdminService _adminService = AdminService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Baris Kartu Statistik ---
          Wrap(
            spacing: 16.0,
            runSpacing: 16.0,
            alignment: WrapAlignment.center,
            children: [
              _buildStatCard(
                title: 'Guru Aktif',
                future: _adminService.countGuruAktif(),
                icon: Icons.person_outline,
                color: Colors.blue,
              ),
              _buildStatCard(
                title: 'Pendaftaran Pending',
                future: _adminService.countPendaftaranPending(),
                icon: Icons.pending_actions_outlined,
                color: Colors.orange,
              ),
              _buildStatCard(
                title: 'Laporan Bulan Ini',
                future: _adminService.countLaporanBulanIni(),
                icon: Icons.assessment_outlined,
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),

          // --- Tombol Aksi Admin ---
          ListTile(
            leading: Icon(Icons.campaign_outlined, color: Colors.purple),
            title: const Text("Buat Pengumuman Baru"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const CreateAnnouncementScreen()),
              );
            },
          ),
          const Divider(),
          const SizedBox(height: 16),

          // --- Daftar Aktivitas Terbaru ---
          Text(
            "Aktivitas Laporan Terbaru",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<ReportModel>>(
            stream: _adminService.getRecentReports(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text("Error: ${snapshot.error}");
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text("Belum ada aktivitas laporan."),
                  ),
                );
              }
              final reports = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title:
                          Text("Laporan ${report.namaBulan} ${report.tahun}"),
                      subtitle: Text(
                          "Oleh: ${report.namaGuru} - ${report.lokasiPondasi}"),
                      trailing: Text(DateFormat('dd MMM')
                          .format(report.lastUpdated.toDate())),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ReportDetailScreen(documentId: report.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
    );
  }

  // Widget helper untuk membuat kartu statistik
  Widget _buildStatCard({
    required String title,
    required Future<int> future,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: 160,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 12),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 4),
              FutureBuilder<int>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    );
                  }
                  return Text(
                    snapshot.data?.toString() ?? '0',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
