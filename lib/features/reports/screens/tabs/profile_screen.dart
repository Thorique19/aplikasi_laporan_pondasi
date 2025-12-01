// lib/features/reports/screens/tabs/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart'; // <-- Import Google Fonts
import '../../../auth/services/auth_service.dart';
import '../../services/report_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key}); // Gunakan super.key

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ReportService _reportService = ReportService();

  // Fungsi Hubungi Admin (Tidak berubah, tapi bisa disesuaikan nomornya)
  Future<void> _hubungiAdminViaWhatsapp(
      {required String namaGuru, required String emailGuru}) async {
    const String nomorAdmin =
        "6281234567890"; // <-- GANTI DENGAN NOMOR WA ADMIN YANG BENAR
    final String pesan =
        "Halo Admin,\n\nSaya ${namaGuru} (${emailGuru}) ingin bertanya mengenai aplikasi laporan.";
    final Uri whatsappUrl = Uri.parse(
        "https://wa.me/$nomorAdmin?text=${Uri.encodeComponent(pesan)}");

    try {
      if (!await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication)) {
        throw 'Tidak bisa membuka WhatsApp.';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal membuka WhatsApp: $e")),
        );
      }
    }
  }

  // Dialog Ganti Password (Style diperbarui)
  void _showChangePasswordDialog() {
    final formKey = GlobalKey<FormState>(); // Ganti nama variabel
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false; // Ganti nama variabel

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Ganti nama context
        return StatefulBuilder(
          builder: (builderContext, setDialogState) {
            // Ganti nama context & state setter
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)), // Sudut dialog
              title: Text("Ganti Password",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: currentPasswordController,
                      decoration: InputDecoration(
                        labelText: "Password Saat Ini",
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      obscureText: true,
                      validator: (val) =>
                          val!.isEmpty ? 'Tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: newPasswordController,
                      decoration: InputDecoration(
                        labelText: "Password Baru",
                        prefixIcon: const Icon(Icons.lock_person_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      obscureText: true,
                      validator: (val) =>
                          val!.length < 6 ? 'Minimal 6 karakter' : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: "Konfirmasi Password Baru",
                        prefixIcon: const Icon(Icons.lock_reset_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      obscureText: true,
                      validator: (val) => val != newPasswordController.text
                          ? 'Password tidak cocok'
                          : null,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text("Batal")),
                isLoading
                    ? const Padding(
                        // Beri padding agar sejajar tombol
                        padding: EdgeInsets.symmetric(horizontal: 12.0),
                        child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 3)),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            setDialogState(() => isLoading = true);
                            final authService = Provider.of<AuthService>(
                                context,
                                listen: false);
                            final result = await authService.changePassword(
                              currentPassword: currentPasswordController.text,
                              newPassword: newPasswordController.text,
                            );
                            // Hindari build context across async gaps
                            if (!mounted) return;
                            Navigator.pop(dialogContext); // Tutup dialog dulu
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  backgroundColor:
                                      result == "Password berhasil diubah!"
                                          ? Colors.green
                                          : Colors.red,
                                  content: Text(result)),
                            );
                            // Tidak perlu setDialogState(isLoading=false) karena dialog sudah ditutup
                          }
                        },
                        child: const Text("Simpan"),
                      ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gunakan Scaffold
      backgroundColor: Colors.grey[100], // Background senada
      body: FutureBuilder<DocumentSnapshot>(
        future: _reportService.getUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Gagal memuat profil."));
          }

          // Ambil data user, beri nilai default jika null
          final userData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final namaGuru = userData['nama'] as String? ?? 'Nama Tidak Tersedia';
          final emailGuru =
              userData['email'] as String? ?? 'Email Tidak Tersedia';
          final photoUrl =
              userData['photoUrl'] as String?; // Ambil URL foto profil jika ada

          return ListView(
            // Gunakan ListView agar bisa scroll
            padding: const EdgeInsets.symmetric(
                horizontal: 16.0, vertical: 20.0), // Padding utama
            children: [
              // --- Card Profil Atas ---
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 25.0, horizontal: 16.0),
                  child: Column(
                    children: [
                      // Avatar dengan border
                      CircleAvatar(
                        radius: 55, // Lebih besar
                        backgroundColor: Colors.blue.shade100, // Warna border
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage:
                              photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? Icon(Icons.person_outline_rounded,
                                  size: 60, color: Colors.grey[500])
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        namaGuru,
                        style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        emailGuru,
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                      // Tambahkan tombol edit profil (opsional) di sini jika perlu
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Card Detail Info ---
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 10.0), // Kurangi padding vertikal
                  child: Column(
                    children: [
                      _buildProfileInfoTile(
                          icon: Icons.badge_outlined,
                          title: "Username",
                          subtitle: userData['username'] ?? 'N/A'),
                      _buildProfileInfoTile(
                          icon: Icons.location_city_outlined,
                          title: "Lokasi Pondasi",
                          subtitle: userData['lokasiPondasi'] ?? 'N/A'),
                      _buildProfileInfoTile(
                          icon: Icons.supervisor_account_outlined,
                          title: "Koordinator",
                          subtitle: userData['koordinator'] ?? 'N/A'),
                      _buildProfileInfoTile(
                          icon: Icons
                              .verified_user_outlined, // Icon lebih relevan
                          title: "Status",
                          subtitle: userData['status'] ?? 'N/A',
                          // Beri warna status (opsional)
                          subtitleColor: (userData['status'] ?? '') == 'Aktif'
                              ? Colors.green.shade700
                              : Colors.red.shade600),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Card Aksi ---
              Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.support_agent_outlined,
                            color: Colors.green.shade700),
                        title:
                            Text("Hubungi Admin", style: GoogleFonts.poppins()),
                        subtitle: Text("via WhatsApp",
                            style: GoogleFonts.poppins(fontSize: 12)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 16),
                        onTap: () => _hubungiAdminViaWhatsapp(
                            namaGuru: namaGuru, emailGuru: emailGuru),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6), // Atur padding
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: Icon(Icons.lock_reset_outlined,
                            color: Colors.orange.shade800),
                        title: Text("Ganti Password",
                            style: GoogleFonts.poppins()),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 16),
                        onTap: _showChangePasswordDialog,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6), // Atur padding
                      ),
                    ],
                  )),

              // Tombol Logout (lebih jelas)
              const SizedBox(height: 30),
              OutlinedButton.icon(
                // Ganti jadi OutlinedButton
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: Text("Logout",
                    style: GoogleFonts.poppins(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500)),
                onPressed: () async {
                  final authService =
                      Provider.of<AuthService>(context, listen: false);
                  await authService.signOut();
                  // AuthGate akan handle navigasi setelah logout
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: Colors.red.shade100), // Border halus
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
              ),
              const SizedBox(height: 20), // Jarak di bawah
            ],
          );
        },
      ),
    );
  }

  // Helper widget untuk ListTile info profil agar konsisten
  Widget _buildProfileInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade700, size: 26),
      title: Text(title,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 15.5,
          fontWeight: FontWeight.w500, // Sedikit tebal
          color: subtitleColor ?? Colors.black87, // Warna default atau custom
        ),
      ),
      dense: true, // Sedikit lebih rapat
      contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0, vertical: 4.0), // Atur padding
    );
  }
} // Akhir State
