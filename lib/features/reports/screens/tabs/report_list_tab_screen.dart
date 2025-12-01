// lib/features/reports/screens/tabs/report_list_tab_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart'; // Opsional untuk animasi
import 'package:aplikasi_laporan/features/reports/models/report_model.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';
import 'package:aplikasi_laporan/features/reports/screens/report_detail_screen.dart';
// Import widget Data Siswa yang akan kita pindahkan (atau buat baru)
import 'package:aplikasi_laporan/features/reports/widgets/siswa_data_tab_widget.dart';
// Import halaman baru untuk Data Siswa (akan kita buat)
// import 'manage_student_data_screen.dart'; // Nanti kita buat dan uncomment

class ReportListTabScreen extends StatefulWidget {
  const ReportListTabScreen({super.key});

  @override
  State<ReportListTabScreen> createState() => _ReportListTabScreenState();
}

class _ReportListTabScreenState extends State<ReportListTabScreen> {
  final ReportService _reportService = ReportService();
  String? _lokasiPondasiCache;
  final TextEditingController _searchController =
      TextEditingController(); // Controller search bar

  @override
  void initState() {
    super.initState();
    // Ambil lokasi pondasi saat init
    _fetchLokasiPondasi();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi untuk mengambil lokasi pondasi sekali saja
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
      // Handle error jika perlu
    }
  }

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
      DateTime.now().year - 2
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
                          value: index + 1, child: Text(namaBulan[index]));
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
                          value: tahun, child: Text(tahun.toString()));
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

  // --- FUNGSI BARU: Logika untuk tombol "Data Siswa" ---
  Future<void> _navigateToStudentData() async {
    if (_lokasiPondasiCache == null || _lokasiPondasiCache!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi pondasi tidak ditemukan.')));
      return;
    }

    // Tentukan bulan dan tahun saat ini
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    // Buat ID dokumen untuk laporan bulan ini
    final currentDocId = '${_lokasiPondasiCache}_${currentMonth}_$currentYear';

    // Coba buat laporan bulan ini (fungsi createReport akan handle jika sudah ada)
    // Kita butuh dokumennya ada agar bisa menyimpan data siswa
    try {
      print("Mencoba memastikan laporan bulan ini ($currentDocId) ada...");
      await _reportService.createReportForMonthYear(
        lokasiPondasi: _lokasiPondasiCache!,
        bulan: currentMonth,
        tahun: currentYear,
      );
      print("Laporan bulan ini ($currentDocId) sudah siap.");
      // Navigasi ke halaman khusus Data Siswa (akan kita buat)
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            // Ganti dengan halaman baru nanti
            builder: (context) => Scaffold(
              // Placeholder sementara
              appBar: AppBar(
                  title: Text("Input Data Siswa - $currentMonth/$currentYear")),
              body: SiswaDataTabWidget(
                // Gunakan widget lama di sini
                documentId: currentDocId,
                reportService: _reportService,
                bulan: currentMonth,
                tahun: currentYear,
                lokasiPondasi: _lokasiPondasiCache!,
                // initialData bisa diambil dari snapshot atau kosong jika baru dibuat
                // Untuk simple, kita biarkan kosong, SiswaDataTabWidget akan handle get data bulan lalu
                initialData: const {},
              ),
            ),
            // builder: (context) => ManageStudentDataScreen(documentId: currentDocId),
          ),
        );
      }
    } catch (e) {
      // Tangani jika error saat create (meskipun createReport sudah handle duplikat)
      print("Error saat memastikan/membuat laporan bulan ini: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                  'Gagal menyiapkan data siswa: ${e.toString().replaceAll("Exception: ", "")}')),
        );
      }
    }
  }
  // --- Akhir Fungsi Data Siswa ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar Baru
      appBar: AppBar(
        bottom: PreferredSize(
          // Area untuk Search Bar
          preferredSize: const Size.fromHeight(8),
          child: Container(
            color: Colors.blue.shade800, // Background Search Bar
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search here...',
                hintStyle: TextStyle(color: Colors.black),
                prefixIcon: Icon(Icons.search, color: Colors.black),
                suffixIcon: IconButton(
                  // Tombol Filter (opsional)
                  icon: Icon(Icons.filter_list, color: Colors.black),
                  onPressed: () {/* TODO: Aksi filter */},
                ),
                filled: true,
                fillColor: Colors.lightBlue.shade400, // Warna input
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none, // Hilangkan border
                ),
              ),
              onChanged: (value) {
                // TODO: Implementasi logika search (filter daftar Riwayat)
                setState(() {}); // Refresh list saat search
              },
            ),
          ),
        ),
      ),

      body: ListView(
        // Ganti body utama jadi ListView
        padding: const EdgeInsets.all(16.0), // Padding utama konten
        children: [
          // --- Section Input Laporan ---
          _buildInputSection(),
          const SizedBox(height: 24),

          // --- Section Riwayat Laporan ---
          _buildHistorySection(),
        ],
      ),
      // Hapus Floating Action Button lama
      // floatingActionButton: FloatingActionButton.extended(...)
    );
  }

  // --- Helper Widget untuk Section Input ---
  Widget _buildInputSection() {
    return Card(
      elevation: 2,
      color: Colors.lightBlue.shade200, // Warna background kuning
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Input Laporan",
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround, // Beri jarak
              children: [
                // Tombol Buat Laporan
                _buildInputActionItem(
                    icon: Icons.note_add_outlined,
                    label: "Buat Laporan",
                    onTap: () {
                      if (_lokasiPondasiCache != null &&
                          _lokasiPondasiCache!.isNotEmpty) {
                        _showCreateReportDialog(_lokasiPondasiCache!);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Memuat lokasi pondasi... coba lagi.')));
                      }
                    }),
                // Tombol Data Siswa
                _buildInputActionItem(
                    icon: Icons.groups_outlined,
                    label: "Data Siswa",
                    onTap: _navigateToStudentData // Panggil fungsi baru
                    ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // --- Helper untuk Tombol Aksi di Section Input ---
  Widget _buildInputActionItem(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.blue.shade800, // Warna ikon background
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 8),
            Text(label,
                style:
                    GoogleFonts.poppins(fontSize: 13, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget untuk Section Riwayat ---
  Widget _buildHistorySection() {
    // Pastikan lokasi pondasi sudah ada sebelum menampilkan stream
    if (_lokasiPondasiCache == null) {
      // Tampilkan loading atau pesan jika lokasi belum siap
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: Text("Memuat data...")),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Riwayat
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Riwayat Laporan",
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
            ),
            TextButton(
              onPressed: () {/* TODO: Aksi lihat semua riwayat */},
              style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact),
              child: Row(
                children: [
                  Text("More",
                      style: GoogleFonts.poppins(
                          color: Colors.grey[700], fontSize: 13)),
                  Icon(Icons.arrow_drop_down,
                      color: Colors.grey[700], size: 20),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // StreamBuilder Daftar Laporan
        StreamBuilder<List<ReportModel>>(
          stream: _reportService.getMonthlyReports(_lokasiPondasiCache!),
          builder: (context, reportSnapshot) {
            if (reportSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (reportSnapshot.hasError) {
              return Center(child: Text("Error: ${reportSnapshot.error}"));
            }
            if (!reportSnapshot.hasData || reportSnapshot.data!.isEmpty) {
              return Container(
                  // Beri sedikit style jika kosong
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  alignment: Alignment.center,
                  child: Text("Belum ada riwayat laporan.",
                      style: GoogleFonts.poppins(color: Colors.grey[600])));
            }

            final reports = reportSnapshot.data!;

            // Filter berdasarkan search controller (jika perlu)
            final filteredReports = reports.where((report) {
              final query = _searchController.text.toLowerCase();
              if (query.isEmpty) return true;
              final reportTitle =
                  "Laporan ${report.namaBulan} ${report.tahun}".toLowerCase();
              return reportTitle.contains(query);
            }).toList();

            if (filteredReports.isEmpty && _searchController.text.isNotEmpty) {
              return Container(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  alignment: Alignment.center,
                  child: Text("Laporan tidak ditemukan.",
                      style: GoogleFonts.poppins(color: Colors.grey[600])));
            }

            // Gunakan Column + Animasi (opsional)
            return Column(
              children: AnimateList(
                interval: 80.ms,
                effects: [FadeEffect(duration: 300.ms)],
                children: filteredReports
                    .map((report) => _buildHistoryCard(report))
                    .toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- Helper Widget untuk Kartu Riwayat (Desain Baru) ---
  Widget _buildHistoryCard(ReportModel report) {
    return Card(
      elevation: 0.5, // Shadow sangat halus
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
              color: Colors.grey.shade300, width: 0.5) // Border tipis
          ),
      color: Colors
          .lightBlue.shade200, // Background kuning pucat senada input section
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    ReportDetailScreen(documentId: report.id)),
          );
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment
                .spaceBetween, // Agar ikon hapus di ujung kanan
            children: [
              // Info Laporan
              Expanded(
                // Bungkus dengan Expanded agar teks tidak overflow
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Laporan Bulan ${report.namaBulan} ${report.tahun}",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.black87),
                      overflow:
                          TextOverflow.ellipsis, // Atasi jika judul panjang
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Terakhir di Update: ${DateFormat('dd MMM yyyy').format(report.lastUpdated.toDate())}", // Format tanggal lebih singkat
                      style: GoogleFonts.poppins(
                          fontSize: 11.5, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              // Tombol Hapus (Ikon saja)
              IconButton(
                icon: Icon(Icons.delete_sweep_outlined,
                    color: Colors.red.shade400),
                tooltip: "Hapus Laporan",
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                onPressed: () => _showDeleteConfirmationDialog(report),
              ),
            ],
          ),
        ),
      ),
    );
  }
} // Akhir State
