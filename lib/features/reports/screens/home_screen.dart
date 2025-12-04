// lib/features/reports/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../auth/services/auth_service.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';
import 'report_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ReportService _reportService = ReportService();

  void _showCreateReportDialog(String lokasiPondasi) {
    int _selectedBulan = DateTime.now().month;
    int _selectedTahun = DateTime.now().year;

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
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Buat Laporan Baru"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: _selectedBulan,
                    decoration: const InputDecoration(labelText: 'Pilih Bulan'),
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(namaBulan[index]),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => _selectedBulan = value);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<int>(
                    value: _selectedTahun,
                    decoration: const InputDecoration(labelText: 'Pilih Tahun'),
                    items: tahunList.map((tahun) {
                      return DropdownMenuItem(
                        value: tahun,
                        child: Text(tahun.toString()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => _selectedTahun = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      final result =
                          await _reportService.createReportForMonthYear(
                        lokasiPondasi: lokasiPondasi,
                        bulan: _selectedBulan,
                        tahun: _selectedTahun,
                      );
                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            backgroundColor: Colors.green,
                            content: Text(result)),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(
                                e.toString().replaceAll("Exception: ", ""))),
                      );
                    }
                  },
                  child: const Text("Buat"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showDeleteConfirmationDialog(ReportModel report) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Laporan?'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                    'Anda yakin ingin menghapus laporan untuk ${report.namaBulan} ${report.tahun}?'),
                const Text('Tindakan ini tidak dapat dibatalkan.',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () async {
                await _reportService.deleteReport(report.id);
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        backgroundColor: Colors.red,
                        content: Text("Laporan berhasil dihapus.")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Guru"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async => await authService.signOut(),
            tooltip: "Logout",
          )
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _reportService.getUserProfile(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (userSnapshot.hasError) {
            return Center(
                child: Text("Error mengambil profil: ${userSnapshot.error}"));
          }
          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(
                child:
                    Text("Profil user tidak ditemukan. Harap hubungi admin."));
          }

          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
          final lokasiPondasi =
              userData['lokasiPondasi'] as String? ?? 'Lokasi tidak diketahui';
          final namaGuru = userData['nama'] as String? ?? 'Guru';

          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("Selamat Datang, $namaGuru!",
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text("Lokasi: $lokasiPondasi",
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text("Buat Laporan Baru"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      onPressed: () => _showCreateReportDialog(lokasiPondasi),
                    ),
                  ],
                ),
              ),
              const Divider(thickness: 1),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text("Pengumuman Terbaru",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              StreamBuilder<QuerySnapshot>(
                stream: _reportService.getPengumumanStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text("Tidak ada pengumuman baru."),
                    );
                  }
                  final pengumumanDocs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: pengumumanDocs.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final doc = pengumumanDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final timestamp = data['timestamp'] as Timestamp?;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        elevation: 1,
                        child: ListTile(
                          leading: const Icon(Icons.campaign_outlined,
                              color: Colors.deepPurple),
                          title: Text(data['judul'] ?? 'Tanpa Judul',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            "${data['isi'] ?? ''}\n- ${data['dibuatOleh'] ?? 'Admin'}"
                            "${timestamp != null ? ' (${DateFormat('dd MMM').format(timestamp.toDate())})' : ''}",
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                },
              ),
              const Divider(thickness: 1),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Text("Riwayat Laporan (Klik untuk Edit)",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              StreamBuilder<List<ReportModel>>(
                stream: _reportService.getMonthlyReports(lokasiPondasi),
                builder: (context, reportSnapshot) {
                  if (reportSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (reportSnapshot.hasError) {
                    return Center(
                        child: Text(
                            "Error mengambil laporan: ${reportSnapshot.error}"));
                  }
                  if (!reportSnapshot.hasData || reportSnapshot.data!.isEmpty) {
                    return const Center(
                        child: Text("Belum ada riwayat laporan."));
                  }
                  final reports = reportSnapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: reports.length,
                    itemBuilder: (context, index) {
                      final report = reports[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: ListTile(
                          title: Text(
                              "Laporan ${report.namaBulan} ${report.tahun}"),
                          subtitle: Text(
                              "Terakhir diupdate: ${DateFormat('dd MMM yyyy').format(report.lastUpdated.toDate())}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                tooltip: "Hapus Laporan",
                                onPressed: () =>
                                    _showDeleteConfirmationDialog(report),
                              ),
                              const Icon(Icons.arrow_forward_ios),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ReportDetailScreen(
                                        documentId: report.id)));
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
