// lib/features/reports/screens/tabs/home_tab_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart' as animate;
import 'package:iconsax/iconsax.dart';

// Import Global & Screens
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import '../../services/report_service.dart';
import '../announcement_list_screen.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key});

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  final ReportService _reportService = ReportService();
  int _currentCarouselIndex = 0;

  late Future<DocumentSnapshot> _userProfileFuture;
  List<String> _bannerImages = [];
  bool _isLoadingBanner = true;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _reportService.getUserProfile();
    _loadBannerImages();
  }

  Future<void> _loadBannerImages({bool forceRefresh = false}) async {
    if (!mounted) return;
    setState(() => _isLoadingBanner = true);
    try {
      if (forceRefresh) await _reportService.clearBannerCache();
      final images = await _reportService.getBannerImagesWithCache();
      if (mounted) setState(() => _bannerImages = images);
    } finally {
      if (mounted) setState(() => _isLoadingBanner = false);
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi,';
    if (hour < 15) return 'Selamat Siang,';
    if (hour < 18) return 'Selamat Sore,';
    return 'Selamat Malam,';
  }

  // --- POP UP DETAIL PENGUMUMAN ---
  void _showAnnouncementDialog(Map<String, dynamic> data) {
    final timestamp = data['timestamp'] as Timestamp?;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Tanggal & Label Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "PENGUMUMAN",
                        style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary),
                      ),
                    ),
                    if (timestamp != null)
                      Text(
                        DateFormat('dd MMM yyyy, HH:mm')
                            .format(timestamp.toDate()),
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textGrey),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Judul
                Text(
                  data['judul'] ?? 'Tanpa Judul',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),

                // Pengirim
                Row(
                  children: [
                    const Icon(Iconsax.user,
                        size: 14, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      "Oleh: ${data['dibuatOleh'] ?? 'Admin'}",
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
                const Divider(height: 30),

                // Isi Lengkap (Scrollable jika panjang)
                Text(
                  data['isi'] ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.6, // Spasi antar baris biar enak dibaca
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Tutup
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: const Text("Tutup"),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<DocumentSnapshot>(
        future: _userProfileFuture,
        builder: (context, userSnapshot) {
          final userData =
              userSnapshot.data?.data() as Map<String, dynamic>? ?? {};
          final namaGuru = userData['nama'] as String? ?? 'Guru PONDASI';
          final lokasi = userData['lokasiPondasi'] as String? ?? '-';
          final photoUrl = userData['photoUrl'] as String?;

          return RefreshIndicator(
            onRefresh: () async {
              await _loadBannerImages(forceRefresh: true);
              setState(() {
                _userProfileFuture = _reportService.getUserProfile();
              });
            },
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. HEADER (Profil & Lonceng)
                SliverToBoxAdapter(
                  child: _buildHeaderSection(namaGuru, lokasi, photoUrl),
                ),

                // 2. BANNER CAROUSEL
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 24),
                    child: _buildBannerCarousel(),
                  ),
                ),

                // 3. TITLE PENGUMUMAN
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 24,
                          decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Kabar Terbaru",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. LIST PENGUMUMAN (Preview 5 items)
                StreamBuilder<QuerySnapshot>(
                  stream: _reportService.getPengumumanStream(limit: 5),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(
                          child: Padding(
                              padding: EdgeInsets.all(20),
                              child:
                                  Center(child: CircularProgressIndicator())));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade200)),
                          child: Column(
                            children: [
                              Icon(Iconsax.info_circle,
                                  size: 32, color: Colors.grey.shade300),
                              const SizedBox(height: 8),
                              Text("Belum ada pengumuman",
                                  style: GoogleFonts.poppins(
                                      color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      );
                    }
                    final docs = snapshot.data!.docs;
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildAnnouncementCard(docs[index]),
                        childCount: docs.length,
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- HEADER SECTION ---
  Widget _buildHeaderSection(String nama, String lokasi, String? photoUrl) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 170,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
        ),
        Positioned(
          top: -50,
          right: -40,
          child: CircleAvatar(
            radius: 100,
            backgroundColor: Colors.white.withOpacity(0.05),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(getGreeting(),
                        style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14)),
                    Text(
                      nama,
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Iconsax.location5,
                            color: AppColors.error, size: 16),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(lokasi,
                              style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13),
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // TOMBOL LONCENG (PUSAT NOTIFIKASI)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AnnouncementListScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Iconsax.notification,
                      color: Colors.white, size: 24),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  // --- BANNER CAROUSEL ---
  Widget _buildBannerCarousel() {
    Widget imageWidget(int index) {
      if (_bannerImages.isEmpty) {
        return Image.asset(
          'assets/images/header.png',
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) {
            return Container(
              color: Colors.grey.shade300,
              child: const Center(
                  child: Icon(Iconsax.image, size: 40, color: Colors.grey)),
            );
          },
        );
      }
      return CachedNetworkImage(
        imageUrl: _bannerImages[index],
        fit: BoxFit.cover,
        placeholder: (ctx, url) => Container(
          color: Colors.grey.shade200,
          child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary)),
        ),
        errorWidget: (ctx, url, error) =>
            Container(color: Colors.grey.shade200),
      );
    }

    final itemCount = _bannerImages.isEmpty ? 1 : _bannerImages.length;

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: itemCount,
          options: CarouselOptions(
            height: 180,
            autoPlay: itemCount > 1,
            enlargeCenterPage: true,
            viewportFraction: 0.92,
            aspectRatio: 16 / 9,
            autoPlayInterval: const Duration(seconds: 5),
            onPageChanged: (index, reason) =>
                setState(() => _currentCarouselIndex = index),
          ),
          itemBuilder: (context, index, realIdx) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageWidget(index),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                          stops: const [0.6, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: 16,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              "DOKUMENTASI",
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Kegiatan Pondasi",
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        if (itemCount > 1)
          AnimatedSmoothIndicator(
            activeIndex: _currentCarouselIndex,
            count: itemCount,
            effect: const ExpandingDotsEffect(
              dotHeight: 6,
              dotWidth: 6,
              activeDotColor: AppColors.primary,
              dotColor: Colors.grey,
            ),
          ),
      ],
    );
  }

// --- KARTU PENGUMUMAN (VERSI JUDUL SAJA) ---
  Widget _buildAnnouncementCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final timestamp = data['timestamp'] as Timestamp?;

    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: 24, vertical: 6), // Jarak antar kartu diperkecil sedikit
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              _showAnnouncementDialog(data), // Panggil Pop Up saat diklik
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Ikon Kiri (Biar cantik)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Iconsax.direct_notification5,
                      color: AppColors.error, size: 20),
                ),
                const SizedBox(width: 16),

                // Konten Teks (Judul & Tanggal)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['judul'] ?? 'Informasi',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (timestamp != null)
                            Text(
                              DateFormat('dd MMM').format(timestamp.toDate()),
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          const SizedBox(width: 8),
                          // Badge kecil "Ketuk untuk baca"
                          Text(
                            "•  Ketuk untuk detail",
                            style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Panah Kanan
                const Icon(Iconsax.arrow_right_3, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, curve: Curves.easeOut);
  }
}
