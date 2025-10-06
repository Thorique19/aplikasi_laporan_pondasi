// lib/features/auth/screens/pengajuan_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PengajuanPage extends StatefulWidget {
  const PengajuanPage({Key? key}) : super(key: key);

  @override
  State<PengajuanPage> createState() => _PengajuanPageState();
}

class _PengajuanPageState extends State<PengajuanPage> {
  // Kunci untuk validasi form
  final _formKey = GlobalKey<FormState>();

  // Controller untuk setiap input field
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _provinsiController = TextEditingController();
  final _lokasiPondasiController = TextEditingController();
  final _tahunDimulaiController = TextEditingController();
  final _koordinatorController = TextEditingController();

  // State untuk menampilkan loading indicator
  bool _isLoading = false;

  @override
  void dispose() {
    // Selalu dispose controller untuk menghindari memory leaks
    _namaController.dispose();
    _emailController.dispose();
    _provinsiController.dispose();
    _lokasiPondasiController.dispose();
    _tahunDimulaiController.dispose();
    _koordinatorController.dispose();
    super.dispose();
  }

  // Fungsi untuk mengirim data ke Firestore
  Future<void> _kirimPengajuan() async {
    // Cek apakah semua input valid
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Tampilkan loading
      });

      try {
        // Kirim data ke koleksi 'registration_requests'
        await FirebaseFirestore.instance
            .collection('registration_requests')
            .add({
          'nama': _namaController.text.trim(),
          'email': _emailController.text.trim(),
          'provinsi': _provinsiController.text.trim(),
          'lokasiPondasi': _lokasiPondasiController.text.trim(),
          'tahunDimulai': _tahunDimulaiController.text.trim(),
          'koordinator': _koordinatorController.text.trim(),
          'status': 'pending', // Status awal selalu pending
          'timestamp': FieldValue.serverTimestamp(), // Catat waktu pengajuan
        });

        // Tampilkan pesan sukses jika berhasil
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Pengajuan berhasil dikirim! Admin akan segera memprosesnya.'),
            ),
          );
          // Kembali ke halaman sebelumnya (halaman login)
          Navigator.pop(context);
        }
      } catch (e) {
        // Tampilkan pesan error jika gagal
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text('Gagal mengirim pengajuan: $e'),
            ),
          );
        }
      } finally {
        // Hentikan loading, baik berhasil maupun gagal
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pengajuan Pendaftaran'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Silakan isi data diri Anda dengan lengkap dan benar.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // --- Input Fields ---
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  validator: (value) =>
                      value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email Aktif'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value!.isEmpty) return 'Email tidak boleh kosong';
                    if (!value.contains('@')) return 'Format email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _provinsiController,
                  decoration: const InputDecoration(labelText: 'Provinsi'),
                  validator: (value) =>
                      value!.isEmpty ? 'Provinsi tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lokasiPondasiController,
                  decoration:
                      const InputDecoration(labelText: 'Lokasi Pondasi'),
                  validator: (value) =>
                      value!.isEmpty ? 'Lokasi tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tahunDimulaiController,
                  decoration: const InputDecoration(labelText: 'Tahun Dimulai'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty ? 'Tahun tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _koordinatorController,
                  decoration:
                      const InputDecoration(labelText: 'Nama Koordinator'),
                  validator: (value) =>
                      value!.isEmpty ? 'Koordinator tidak boleh kosong' : null,
                ),
                const SizedBox(height: 32),

                // --- Tombol Kirim ---
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _kirimPengajuan,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Kirim Pengajuan'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
