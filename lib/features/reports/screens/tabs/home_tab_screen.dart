// lib/features/reports/screens/tabs/home_tab_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart'; // Indikator carousel
import 'package:google_fonts/google_fonts.dart'; // Font kustom
import 'package:flutter_animate/flutter_animate.dart'
    as animate; // Animasi (opsional)
import '../../services/report_service.dart';

// --- Custom Clipper untuk Header Bergelombang ---
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.85); // Titik awal gelombang di kiri bawah
    // Kurva pertama (cekung ke atas)
    var firstControlPoint = Offset(size.width * 0.25, size.height * 0.95);
    var firstEndPoint = Offset(size.width * 0.5, size.height * 0.88);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);
    // Kurva kedua (cembung ke bawah)
    var secondControlPoint = Offset(size.width * 0.75, size.height * 0.80);
    var secondEndPoint = Offset(size.width, size.height * 0.85);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondEndPoint.dx, secondEndPoint.dy);
    path.lineTo(size.width, 0); // Ke pojok kanan atas
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
// --- Akhir Custom Clipper ---

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key}); // Gunakan super.key
  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  final ReportService _reportService = ReportService();
  final CarouselSliderController _carouselController =
      CarouselSliderController(); // <-- Ganti di sini
  int _currentCarouselIndex = 0;
  late Future<DocumentSnapshot> _userProfileFuture; // Future untuk profil user

  // --- GANTI DENGAN PATH GAMBAR BANNER KAMU ---
  final List<Map<String, String>> bannerItems = [
    {'image': 'assets/images/header.png'}, // <-- GANTI PATH
    {'image': 'assets/images/header1.jpg'}, // <-- GANTI PATH
    // Tambahkan item banner lain jika perlu
  ];
  // --- Akhir Data Banner ---

  @override
  void initState() {
    super.initState();
    // Panggil future di initState agar hanya dipanggil sekali
    _userProfileFuture = _reportService.getUserProfile();
    // Precache gambar banner (opsional, bisa membantu performa)
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheBanners());
  }

  // Fungsi untuk precache gambar banner
  void _precacheBanners() {
    if (mounted && bannerItems.isNotEmpty) {
      // Pastikan widget masih ada & banner tidak kosong
      for (var item in bannerItems) {
        // Pastikan path image tidak null atau kosong
        final imagePath = item['image'];
        if (imagePath != null && imagePath.isNotEmpty) {
          precacheImage(AssetImage(imagePath), context);
        }
      }
    }
  }

  // Fungsi untuk sapaan dinamis
  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 4) return 'Selamat Malam,'; // Dini hari
    if (hour < 11) return 'Selamat Pagi,'; // Pagi
    if (hour < 15) return 'Selamat Siang,'; // Siang
    if (hour < 18) return 'Selamat Sore,'; // Sore
    return 'Selamat Malam,'; // Malam
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan FutureBuilder untuk menampilkan data user atau loading/error
    return FutureBuilder<DocumentSnapshot>(
      future: _userProfileFuture, // <-- Gunakan variabel state Future
      builder: (context, userSnapshot) {
        // Handle state Loading
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          // Tampilkan UI skeleton loading yang lebih baik jika mau,
          // atau simple indicator di tengah layar
          return Scaffold(
              backgroundColor: Colors.grey[100],
              body: const Center(child: CircularProgressIndicator()));
        }

        // Ambil data user atau gunakan default jika ada error/tidak ada data
        final userData =
            userSnapshot.data?.data() as Map<String, dynamic>? ?? {};
        final namaGuru = userData['nama'] as String? ?? 'Guru';
        final lokasiPondasi = userData['lokasiPondasi'] as String? ?? 'N/A';
        final photoUrl = userData['photoUrl'] as String?;

        // Bangun UI utama setelah data siap
        return _buildHomeScreenContent(namaGuru, lokasiPondasi,
            photoUrl: photoUrl);
      },
    );
  }

  // --- Widget Utama untuk Membangun Konten Home Screen ---
  Widget _buildHomeScreenContent(String namaGuru, String lokasiPondasi,
      {String? photoUrl}) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[100], // Background abu-abu muda
      body: RefreshIndicator(
        // <-- Tambahkan RefreshIndicator di sini
        onRefresh: () async {
          // Panggil ulang future saat di-refresh (pull down)
          setState(() {
            _userProfileFuture = _reportService.getUserProfile();
            // Jika stream pengumuman juga perlu di-refresh,
            // mungkin perlu state management yang lebih canggih (Provider/Bloc)
            // atau panggil ulang stream di sini (kurang ideal).
          });
          // Tunggu future selesai agar indicator hilang
          await _userProfileFuture;
        },
        color: Colors.blue.shade700, // Warna indicator refresh
        child: ListView(
          // ListView agar bisa di-scroll dan bekerja dengan RefreshIndicator
          padding: EdgeInsets.zero, // Hapus padding default ListView
          children: [
            // --- 1. Header Section (Modern dengan Wave) ---
            _buildModernHeader(screenSize, namaGuru, lokasiPondasi,
                photoUrl: photoUrl),

            // --- 2. Carousel Section ---
            const SizedBox(height: 30), // Jarak dari lekukan header
            _buildCarouselSlider(),
            const SizedBox(height: 15),
            _buildModernCarouselIndicator(), // Indikator baru (SmoothPageIndicator)
            const SizedBox(height: 30),

            // --- 3. Pengumuman Section (Modern) ---
            _buildModernAnnouncementSection(),

            const SizedBox(height: 20), // Jarak aman di bagian bawah layar
          ],
        ),
      ),
    );
  }

  // --- Helper Widget untuk Header Modern dengan Wave Clipper ---
  Widget _buildModernHeader(
      Size screenSize, String namaGuru, String lokasiPondasi,
      {String? photoUrl}) {
    return ClipPath(
      // Gunakan ClipPath untuk bentuk custom
      clipper: WaveClipper(), // Terapkan clipper gelombang
      child: Container(
        height: screenSize.height * 0.32, // Tinggi header disesuaikan
        decoration: BoxDecoration(
          // Background Gradasi Biru
          gradient: LinearGradient(
            colors: [Colors.blue.shade800, Colors.lightBlue.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0)
              .copyWith(top: 60), // Padding disesuaikan
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start, // Align item ke atas
            children: [
              // Avatar dengan Border
              CircleAvatar(
                radius: 38,
                backgroundColor: Colors.white.withOpacity(0.8),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.grey[200],
                  backgroundImage:
                      photoUrl != null ? NetworkImage(photoUrl) : null,
                  child: photoUrl == null
                      ? Icon(Icons.person_outline_rounded,
                          size: 40, color: Colors.grey[600])
                      : null,
                ),
              ),
              const SizedBox(width: 15),
              // Teks Sapaan (Font Google)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Text(
                      getGreeting(), // Sapaan dinamis
                      style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.9), fontSize: 16),
                    ),
                    Text(
                      namaGuru,
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2, // Batasi 1 baris
                    ),
                    const SizedBox(height: 5),
                    Row(
                      // Ikon lokasi
                      children: [
                        Icon(Icons.location_on_outlined,
                            color: Colors.white.withOpacity(0.8), size: 16),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            lokasiPondasi,
                            style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1, // Batasi 1 baris
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widget untuk Carousel Slider ---
  Widget _buildCarouselSlider() {
    if (bannerItems.isEmpty)
      return const SizedBox(height: 180); // Placeholder jika kosong
    return CarouselSlider.builder(
      itemCount: bannerItems.length,
      carouselController: _carouselController,
      options: CarouselOptions(
        height: 180.0,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.85, // Item tengah lebih besar
        autoPlayInterval: const Duration(seconds: 5),
        autoPlayAnimationDuration:
            const Duration(milliseconds: 1000), // Animasi lebih halus
        autoPlayCurve: Curves.easeInOut, // Kurva lebih halus
        pauseAutoPlayOnTouch: true,
        onPageChanged: (index, reason) {
          // Gunakan mounted check untuk mencegah error jika widget di-dispose
          if (mounted) {
            setState(() {
              _currentCarouselIndex = index;
            });
          }
        },
      ),
      itemBuilder: (context, index, realIdx) {
        final item = bannerItems[index];
        final imagePath = item['image'];
        // Pastikan image path ada
        if (imagePath == null || imagePath.isEmpty) {
          return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5.0),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(15.0)),
              child: const Center(child: Text("Invalid Banner")));
        }
        return Container(
          margin:
              const EdgeInsets.symmetric(horizontal: 5.0), // Margin antar item
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.0),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 8,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: ClipRRect(
            // Potong gambar sesuai border radius
            borderRadius: BorderRadius.circular(15.0),
            child: Image.asset(
              // Gunakan Image.asset untuk aset lokal
              imagePath,
              fit: BoxFit.cover,
              // Error builder jika aset tidak ditemukan
              errorBuilder: (context, error, stackTrace) {
                print('Error loading asset: $imagePath - $error');
                return Container(
                    color: Colors.grey[300],
                    child: const Center(
                        child: Icon(Icons.error_outline,
                            color: Colors.red, size: 40)));
              },
            ),
          ),
        );
      },
    );
  }

  // --- Helper Widget untuk Indikator Carousel Modern ---
  Widget _buildModernCarouselIndicator() {
    if (bannerItems.isEmpty)
      return const SizedBox.shrink(); // Jangan tampilkan jika banner kosong
    return Center(
      child: AnimatedSmoothIndicator(
        activeIndex: _currentCarouselIndex,
        count: bannerItems.length,
        effect: WormEffect(
          // Efek Cacing (atau coba ExpandingDotsEffect)
          dotHeight: 9, dotWidth: 9,
          activeDotColor: Colors.blue.shade700,
          dotColor: Colors.grey.shade300,
          spacing: 6.0,
        ),
        onDotClicked: (index) {
          _carouselController
              .animateToPage(index); // Pindah halaman saat titik diklik
        },
      ),
    );
  }

  // --- Helper Widget untuk Section Pengumuman Modern ---
  Widget _buildModernAnnouncementSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0), // Padding section
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header "Pengumuman"
          Row(/* ... Kode header section tidak berubah ... */),
          const SizedBox(height: 15),

          // StreamBuilder Daftar Pengumuman
          StreamBuilder<QuerySnapshot>(
            stream:
                _reportService.getPengumumanStream(limit: 5), // Ambil 5 terbaru
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                print(
                    "Error loading announcements: ${snapshot.error}"); // Log error
                return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(child: Text("Gagal memuat pengumuman.")));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(child: Text("Tidak ada pengumuman baru.")));
              }

              final docs = snapshot.data!.docs;
              // Gunakan Column + Animasi (opsional)
              // Jika animasi terasa berat, ganti AnimateList dengan Column biasa
              return Column(
                  children: animate.AnimateList(
                interval: 100.ms,
                effects: [
                  animate.FadeEffect(duration: 400.ms),
                  animate.SlideEffect(
                      begin: const Offset(0, 0.1), curve: Curves.easeOut)
                ],
                children:
                    docs.map((doc) => _buildAnnouncementCard(doc)).toList(),
              ));
            },
          ),
        ],
      ),
    );
  }

  // --- Helper Widget untuk Membuat Kartu Pengumuman Modern ---
  Widget _buildAnnouncementCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final timestamp = data['timestamp'] as Timestamp?;
    final imageUrl = data['imageUrl'] as String?;
    final buttonText = data['buttonText'] as String? ?? 'Lihat Detail';

    return Card(
      elevation: 2, // Shadow lebih halus
      margin: const EdgeInsets.only(bottom: 16.0), // Jarak antar kartu
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)), // Sudut kartu
      clipBehavior: Clip.antiAlias, // Penting agar InkWell sesuai shape
      child: InkWell(
        onTap: () {
          /* TODO: Aksi saat kartu di klik, misal buka detail pengumuman */
        },
        borderRadius: BorderRadius.circular(12), // Samakan dengan shape Card
        child: Padding(
          padding: const EdgeInsets.all(12.0), // Padding dalam kartu
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center, // Vertikal center
            children: [
              // Gambar
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl, width: 90, height: 75, fit: BoxFit.cover,
                        // Tambahkan error builder untuk network image
                        errorBuilder: (context, error, stackTrace) {
                          print("Error loading announcement image: $error");
                          return Container(
                              width: 90,
                              height: 75,
                              color: Colors.grey[200],
                              child: Icon(Icons.broken_image_outlined,
                                  size: 30, color: Colors.grey[400]));
                        },
                        // Tambahkan loading builder (opsional)
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                              width: 90,
                              height: 75,
                              color: Colors.grey[200],
                              child: const Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2)));
                        },
                      )
                    : Container(/* ... Placeholder ... */),
              ),
              const SizedBox(width: 12),

              // Konten Teks & Tombol
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // <-- Pastikan ada argumen data (string)
                      data['judul'] ?? 'Tanpa Judul',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: Colors.black87,
                          height: 1.3),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.person_pin_circle_outlined,
                            size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        // --- PERBAIKAN Text.new ---
                        Text(
                          // <-- Pastikan ada argumen data
                          data['dibuatOleh'] ?? 'Admin',
                          style: GoogleFonts.poppins(
                              fontSize: 11.5, color: Colors.grey[700]),
                        ),
                        // --- AKHIR PERBAIKAN ---
                        if (timestamp != null) ...[
                          // Sekarang timestamp terpakai
                          Text(" • ",
                              style: GoogleFonts.poppins(
                                  fontSize: 11.5, color: Colors.grey[700])),
                          Icon(Icons.access_time_outlined,
                              size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          // --- PERBAIKAN Text.new ---
                          Text(
                            // <-- Pastikan ada argumen data
                            DateFormat('dd MMM').format(timestamp.toDate()),
                            style: GoogleFonts.poppins(
                                fontSize: 11.5, color: Colors.grey[700]),
                          ),
                          // --- AKHIR PERBAIKAN ---
                        ]
                      ],
                    ),
                    const SizedBox(height: 8),
                    ActionChip(
                      // --- PERBAIKAN 'label' required ---
                      label: Text(
                          buttonText), // <-- Tambahkan label di sini, buttonText sekarang terpakai
                      // --- AKHIR PERBAIKAN ---
                      onPressed: () {/* TODO: Aksi Tombol */},
                      avatar: Icon(Icons.arrow_forward_ios,
                          size: 12, color: Colors.blue.shade800),
                      backgroundColor: Colors.blue.withOpacity(0.1),
                      labelStyle: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: Colors.blue.shade900,
                          fontWeight: FontWeight.w500),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      visualDensity: VisualDensity.compact,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} // Akhir State
