// lib/features/reports/screens/tabs/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

// Import tema global yang sudah dibuat
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import '../../../auth/services/auth_service.dart';
import '../../services/report_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ReportService _reportService = ReportService();
  late Future<DocumentSnapshot> _userProfileFuture;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    // Panggil data sekali saja saat inisialisasi untuk performa optimal
    _refreshProfileData();
  }

  void _refreshProfileData() {
    setState(() {
      _userProfileFuture = _reportService.getUserProfile();
    });
  }

  // --- LOGIC: WHATSAPP ---
  Future<void> _hubungiAdminViaWhatsapp(
      {required String nama, required String email}) async {
    const String nomorAdmin = "6281234567890"; // Ganti dengan nomor Admin asli
    final String pesan =
        "Halo Admin PONDASI, saya $nama ($email). Saya butuh bantuan terkait aplikasi.";

    // URL Scheme untuk membuka WA
    final Uri waUrl = Uri.parse(
        "whatsapp://send?phone=$nomorAdmin&text=${Uri.encodeComponent(pesan)}");
    // Fallback URL jika aplikasi WA tidak terinstall
    final Uri webUrl = Uri.parse(
        "https://wa.me/$nomorAdmin?text=${Uri.encodeComponent(pesan)}");

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl);
      } else {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Gagal membuka WhatsApp")));
      }
    }
  }

  // --- LOGIC: GANTI FOTO PROFIL ---
  Future<void> _changeProfilePicture() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10)),
            ),
            Text("Update Foto Profil",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.textDark)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImgSourceBtn(Iconsax.gallery, "Galeri",
                    ImageSource.gallery, Colors.purple),
                _buildImgSourceBtn(Iconsax.camera, "Kamera", ImageSource.camera,
                    AppColors.primary),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildImgSourceBtn(
      IconData icon, String label, ImageSource source, Color color) {
    return GestureDetector(
      onTap: () async {
        Navigator.pop(context); // Tutup BottomSheet
        final XFile? image = await _reportService.pilihGambar(source);
        if (image != null) {
          setState(() => _isUploading = true);
          try {
            await _reportService.uploadProfilePicture(image);
            _refreshProfileData(); // Refresh tampilan setelah upload sukses
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  backgroundColor: AppColors.primary,
                  content: Text("Foto berhasil diupdate!")));
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  backgroundColor: AppColors.error,
                  content: Text("Gagal: $e")));
            }
          } finally {
            if (mounted) setState(() => _isUploading = false);
          }
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(label,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500, color: AppColors.textDark)),
        ],
      ),
    );
  }

  // --- LOGIC: GANTI PASSWORD ---
  void _showChangePasswordDialog() {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text("Ganti Password",
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textDark)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPassField(currentCtrl, "Password Lama"),
                const SizedBox(height: 16),
                _buildPassField(newCtrl, "Password Baru"),
                const SizedBox(height: 16),
                _buildPassField(confirmCtrl, "Konfirmasi Password"),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text("Batal",
                    style: GoogleFonts.poppins(color: AppColors.textGrey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0),
              onPressed: isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        if (newCtrl.text != confirmCtrl.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Password baru tidak cocok"),
                                  backgroundColor: AppColors.error));
                          return;
                        }
                        setState(() => isLoading = true);
                        final auth =
                            Provider.of<AuthService>(context, listen: false);
                        final res = await auth.changePassword(
                            currentPassword: currentCtrl.text,
                            newPassword: newCtrl.text);

                        if (mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(res),
                            backgroundColor: res.contains('berhasil')
                                ? AppColors.primary
                                : AppColors.error,
                            behavior: SnackBarBehavior.floating,
                          ));
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text("Simpan"),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPassField(TextEditingController ctrl, String hint) {
    return TextFormField(
      controller: ctrl,
      obscureText: true,
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textDark),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.textGrey),
        prefixIcon:
            const Icon(Iconsax.lock, size: 20, color: AppColors.textGrey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
    );
  }

  // --- BUILD UTAMA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<DocumentSnapshot>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Data User
          final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
          final nama = data['nama'] ?? 'Pengguna';
          final email = data['email'] ?? '-';
          final photoUrl = data['photoUrl'] as String?;
          final status = data['status'] ?? 'Aktif';
          final koordinator = data['koordinator'] ?? '-';
          final lokasi = data['lokasiPondasi'] ?? '-';

          return RefreshIndicator(
            onRefresh: () async => _refreshProfileData(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // --- HEADER SECTION (SLIVER APP BAR) ---
                SliverAppBar(
                  expandedHeight: 340,
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background Gradient Hijau
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryDark,
                                  AppColors.primary
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(40)),
                            ),
                            child: Stack(
                              children: [
                                // Ornamen Lingkaran
                                Positioned(
                                    top: -50,
                                    right: -50,
                                    child: CircleAvatar(
                                        radius: 100,
                                        backgroundColor:
                                            Colors.white.withOpacity(0.05))),
                                Positioned(
                                    bottom: 20,
                                    left: -30,
                                    child: CircleAvatar(
                                        radius: 60,
                                        backgroundColor:
                                            Colors.white.withOpacity(0.05))),
                              ],
                            ),
                          ),
                        ),

                        // Konten Profil (Avatar & Teks)
                        Padding(
                          padding: const EdgeInsets.only(top: 60, bottom: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Avatar Ring
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.15),
                                              blurRadius: 20,
                                              offset: const Offset(0, 8))
                                        ]),
                                    // Menggunakan ClipOval + CachedNetworkImage untuk performa & handling error terbaik
                                    child: ClipOval(
                                      child: SizedBox(
                                        width: 110,
                                        height: 110,
                                        child: _isUploading
                                            ? const Center(
                                                child:
                                                    CircularProgressIndicator())
                                            : (photoUrl != null &&
                                                    photoUrl.isNotEmpty)
                                                ? CachedNetworkImage(
                                                    imageUrl: photoUrl,
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            Container(
                                                      color:
                                                          Colors.grey.shade200,
                                                      child: const Center(
                                                          child:
                                                              CircularProgressIndicator()),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Container(
                                                      color:
                                                          Colors.grey.shade200,
                                                      child: const Icon(
                                                          Iconsax.user,
                                                          size: 50,
                                                          color: Colors.grey),
                                                    ),
                                                  )
                                                : Container(
                                                    color: Colors.grey.shade100,
                                                    child: const Icon(
                                                        Iconsax.user,
                                                        size: 50,
                                                        color: Colors.grey),
                                                  ),
                                      ),
                                    ),
                                  ),
                                  // Tombol Edit (Kuning Emas)
                                  GestureDetector(
                                    onTap: _changeProfilePicture,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 3),
                                          boxShadow: [
                                            BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.1),
                                                blurRadius: 6)
                                          ]),
                                      child: const Icon(Iconsax.edit_2,
                                          color: AppColors.textDark, size: 16),
                                    ),
                                  ).animate().scale(delay: 500.ms),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Text(
                                nama,
                                style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                email,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.8)),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),

                              // Badge Status & Role
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.2))),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildBadge(
                                        status == 'Aktif'
                                            ? Iconsax.verify5
                                            : Iconsax.close_circle,
                                        status,
                                        status == 'Aktif'
                                            ? Colors.greenAccent
                                            : AppColors.error),
                                    Container(
                                        height: 14,
                                        width: 1,
                                        color: Colors.white.withOpacity(0.3),
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 12)),
                                    _buildBadge(
                                        Iconsax.teacher, "Guru", Colors.white),
                                  ],
                                ),
                              ),
                            ],
                          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- 2. ISI KONTEN (DETAIL & SETTINGS) ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Detail Penugasan",
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]),
                          child: Column(
                            children: [
                              _buildInfoRow(
                                  Iconsax.location, "Lokasi Pondasi", lokasi),
                              _buildDivider(),
                              _buildInfoRow(Iconsax.map_1, "Provinsi",
                                  data['provinsi'] ?? '-'),
                              _buildDivider(),
                              _buildInfoRow(
                                  Iconsax.user_tag, "Koordinator", koordinator),
                              _buildDivider(),
                              _buildInfoRow(
                                  Iconsax.calendar_1,
                                  "Bergabung Sejak",
                                  data['tahunDimulai'] ?? '-'),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms).slideX(),
                        const SizedBox(height: 24),
                        Text("Akun & Keamanan",
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]),
                          child: Column(
                            children: [
                              _buildActionRow(Iconsax.lock, "Ganti Password",
                                  AppColors.accent, _showChangePasswordDialog),
                              _buildDivider(),
                              _buildActionRow(
                                  Iconsax.support,
                                  "Hubungi Admin",
                                  Colors.blue,
                                  () => _hubungiAdminViaWhatsapp(
                                      nama: nama, email: email)),
                            ],
                          ),
                        ).animate().fadeIn(delay: 400.ms).slideX(),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () async {
                              final auth = Provider.of<AuthService>(context,
                                  listen: false);
                              await auth.signOut();
                            },
                            style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor:
                                    AppColors.error.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16))),
                            icon: const Icon(Iconsax.logout,
                                color: AppColors.error),
                            label: Text("Keluar Aplikasi",
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error)),
                          ),
                        ).animate().fadeIn(delay: 600.ms).scale(),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.textGrey, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textGrey)),
                Text(value,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionRow(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark)),
              const Spacer(),
              const Icon(Iconsax.arrow_right_3,
                  size: 18, color: AppColors.textGrey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
        height: 1, thickness: 1, color: Colors.grey.shade100, indent: 64);
  }
}
