// lib/features/auth/screens/pengajuan_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PengajuanPage extends StatefulWidget {
  const PengajuanPage({super.key}); // Gunakan super.key

  @override
  State<PengajuanPage> createState() => _PengajuanPageState();
}

class _PengajuanPageState extends State<PengajuanPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _provinsiController = TextEditingController();
  final _lokasiPondasiController = TextEditingController();
  final _tahunDimulaiController = TextEditingController();
  final _koordinatorController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _provinsiController.dispose();
    _lokasiPondasiController.dispose();
    _tahunDimulaiController.dispose();
    _koordinatorController.dispose();
    super.dispose();
  }

  Future<void> _kirimPengajuan() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await FirebaseFirestore.instance
            .collection('registration_requests')
            .add({
          'nama': _namaController.text.trim(),
          'email': _emailController.text.trim(),
          'provinsi': _provinsiController.text.trim(),
          'lokasiPondasi': _lokasiPondasiController.text.trim(),
          'tahunDimulai': _tahunDimulaiController.text.trim(),
          'koordinator': _koordinatorController.text.trim(),
          'status': 'pending',
          'timestamp': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Pengajuan berhasil dikirim! Admin akan segera memprosesnya.'),
            ),
          );
          Navigator.pop(context); // Kembali ke halaman login
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                backgroundColor: Colors.red,
                content: Text('Gagal mengirim pengajuan: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      // Tidak pakai AppBar
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // --- Elemen Latar Belakang ---
            // 1. Container Kuning di Atas
            Container(
              height: screenSize.height * 0.15, // Sesuaikan tinggi
              width: double.infinity,
              color: Colors.grey, // Warna kuning (sesuaikan)
              padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
            ),

            // 2. Container Biru Melengkung (di bawah kuning)
            Padding(
              // Mulai sedikit di bawah bagian kuning
              padding: EdgeInsets.only(top: screenSize.height * 0.06),
              child: Container(
                padding: const EdgeInsets.only(
                    top: 30, left: 30, right: 30, bottom: 0), // Atur padding
                decoration: BoxDecoration(
                  color: Colors.blue.shade700, // Warna biru
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // Toggle Login/Register (Register selected)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade600,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: _buildSegmentButton("Login", 0)),
                          Expanded(
                              child: _buildSegmentButton(
                                  "Register", 1)), // Register terpilih
                        ],
                      ),
                    ),
                    const SizedBox(height: 20), // Jarak sebelum card putih
                  ],
                ),
              ),
            ),

            // --- Form Pendaftaran (di atas biru) ---
            Padding(
              // Mulai setelah bagian toggle di container biru
              padding: EdgeInsets.only(top: screenSize.height * 0.2),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30), // Sesuaikan lengkungan
                    topRight: Radius.circular(30),
                    bottomLeft: Radius.circular(30), // Tambah lengkungan bawah
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    // Tambahkan shadow
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                margin: const EdgeInsets.symmetric(
                    horizontal: 20), // Beri margin horizontal
                padding: const EdgeInsets.fromLTRB(
                    20, 20, 20, 20), // Padding dalam form
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      _buildTextField(
                          controller: _namaController,
                          hintText: 'Nama Lengkap',
                          icon: Icons.person_outline_rounded),
                      const SizedBox(height: 20),
                      _buildTextField(
                          controller: _emailController,
                          hintText: 'Email Aktif',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 20),
                      _buildTextField(
                          controller: _provinsiController,
                          hintText: 'Provinsi',
                          icon: Icons.map_outlined),
                      const SizedBox(height: 20),
                      _buildTextField(
                          controller: _lokasiPondasiController,
                          hintText: 'Lokasi Pondasi',
                          icon: Icons.location_city_outlined),
                      const SizedBox(height: 20),
                      _buildTextField(
                          controller: _tahunDimulaiController,
                          hintText: 'Tahun Dimulai',
                          icon: Icons.calendar_today_outlined,
                          keyboardType: TextInputType.number),
                      const SizedBox(height: 20),
                      _buildTextField(
                          controller: _koordinatorController,
                          hintText: 'Nama Koordinator',
                          icon: Icons.supervisor_account_outlined),
                      const SizedBox(height: 40),

                      _isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _kirimPengajuan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade800,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 5,
                              ),
                              child: const Text(
                                'Kirim Pengajuan',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                      const SizedBox(
                          height: 10), // Sedikit ruang di bawah tombol
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget untuk tombol toggle (Register selected)
  Widget _buildSegmentButton(String text, int index) {
    bool isSelected = 1 == index; // Register (index 1) selalu terpilih
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          // Jika klik Login, kembali ke halaman login
          Navigator.pop(context);
        }
        // Jika klik Register (index 1), tidak terjadi apa-apa
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.blue.shade700 : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Helper widget untuk TextField (bisa disamakan dengan di login_screen)
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType, // Tambah keyboardType
    // Tambah validator
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      // Ganti jadi TextFormField untuk validasi
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.grey.shade500),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          // Tambah border untuk error
          borderRadius: BorderRadius.circular(25.0),
          borderSide: const BorderSide(color: Colors.red, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          // Tambah border untuk error saat fokus
          borderRadius: BorderRadius.circular(25.0),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      // Tambahkan validator bawaan jika belum ada
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return '$hintText tidak boleh kosong';
            }
            if (hintText == 'Email Aktif' && !value.contains('@')) {
              return 'Format email tidak valid';
            }
            if (hintText == 'Tahun Dimulai' && value.length != 4) {
              return 'Masukkan 4 digit tahun';
            }
            return null; // Return null jika valid
          },
    );
  }
}
