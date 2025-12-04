import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart'; // Gunakan Iconsax agar konsisten

import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart'; // Import Tema Global

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();
  final AdminService _adminService = AdminService();

  bool _isLoading = false;
  bool _isEditing = false;
  String? _editingId;

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingId = null;
      _judulController.clear();
      _isiController.clear();
    });
  }

  void _startEditing(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    setState(() {
      _isEditing = true;
      _editingId = doc.id;
      _judulController.text = data['judul'] ?? '';
      _isiController.text = data['isi'] ?? '';
    });
  }

  Future<void> _simpanAtauUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      String resultMessage;

      try {
        if (_isEditing && _editingId != null) {
          // Update
          resultMessage = await _adminService.updateAnnouncement(
            _editingId!,
            _judulController.text.trim(),
            _isiController.text.trim(),
          );
        } else {
          // Create
          final adminUid = FirebaseAuth.instance.currentUser!.uid;
          final adminDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(adminUid)
              .get();
          final namaAdmin = adminDoc.data()?['nama'] ?? 'Admin';

          resultMessage = await _adminService.kirimPengumuman(
            judul: _judulController.text.trim(),
            isi: _isiController.text.trim(),
            namaAdmin: namaAdmin,
          );
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(resultMessage, style: GoogleFonts.poppins()),
            backgroundColor: AppColors.primary, // Gunakan Hijau Global
            behavior: SnackBarBehavior.floating,
          ));
          _resetForm();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text("Terjadi kesalahan: $e", style: GoogleFonts.poppins()),
            backgroundColor: AppColors.error,
          ));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _hapusPengumuman(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Hapus Pengumuman?",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Data yang dihapus tidak bisa dikembalikan.",
            style: GoogleFonts.poppins()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Batal",
                  style: TextStyle(color: AppColors.textGrey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error, // Merah Global
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          )
        ],
      ),
    );

    if (confirm == true) {
      final msg = await _adminService.deleteAnnouncement(docId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg, style: GoogleFonts.poppins()),
          backgroundColor: AppColors.error,
        ));
        if (_editingId == docId) _resetForm();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background, // Background Global
      appBar: canPop
          ? AppBar(
              title: Text("Kelola Pengumuman",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: AppColors.textDark),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- 1. FORM SECTION ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(_isEditing ? Iconsax.edit : Iconsax.add_circle,
                            color: AppColors.primary), // Ikon Hijau
                        const SizedBox(width: 10),
                        Text(
                          _isEditing ? "Edit Pengumuman" : "Buat Baru",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Input Judul
                    TextFormField(
                      controller: _judulController,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textDark),
                      decoration: InputDecoration(
                        labelText: "Judul Pengumuman",
                        hintText: "Contoh: Libur Nasional",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        filled: true,
                        fillColor: AppColors.background,
                        prefixIcon:
                            const Icon(Iconsax.text, color: AppColors.textGrey),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                      validator: (val) =>
                          val!.isEmpty ? 'Judul wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    // Input Isi
                    TextFormField(
                      controller: _isiController,
                      maxLines: 4,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textDark),
                      decoration: InputDecoration(
                        labelText: "Isi Pesan",
                        hintText: "Tulis detail pengumuman di sini...",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.all(16),
                        filled: true,
                        fillColor: AppColors.background,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(bottom: 60),
                          child: Icon(Iconsax.note, color: AppColors.textGrey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                      validator: (val) =>
                          val!.isEmpty ? 'Isi wajib diisi' : null,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        if (_isEditing)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _resetForm,
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                side:
                                    const BorderSide(color: AppColors.textGrey),
                              ),
                              child: Text("Batal",
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textGrey)),
                            ),
                          ),
                        if (_isEditing) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _simpanAtauUpdate,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : Icon(
                                    _isEditing
                                        ? Iconsax.tick_circle
                                        : Iconsax.send_1,
                                    size: 20),
                            label: Text(
                                _isEditing ? "Update" : "Kirim Sekarang",
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.primary, // Tombol Hijau
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 2,
                              shadowColor: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // --- 2. HEADER LIST ---
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Iconsax.clock,
                      size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Text("Riwayat Pengumuman",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textDark)),
              ],
            ),
            const SizedBox(height: 12),

            // --- 3. LIST PENGUMUMAN ---
            StreamBuilder<QuerySnapshot>(
              stream: _adminService.getAllAnnouncements(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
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
                        Icon(Iconsax.clipboard_text,
                            color: Colors.grey.shade300, size: 40),
                        const SizedBox(height: 8),
                        Text("Belum ada pengumuman.",
                            style: GoogleFonts.poppins(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final timestamp = data['timestamp'] as Timestamp?;
                    final isSelected = _editingId == doc.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        // Background hijau tipis jika sedang diedit
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.05)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.3)
                                : Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Kartu
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    data['judul'] ?? 'Tanpa Judul',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.textDark),
                                  ),
                                ),
                                if (timestamp != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Text(
                                      DateFormat('dd MMM yyyy')
                                          .format(timestamp.toDate()),
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppColors.textGrey),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Isi Pengumuman
                            Text(
                              data['isi'] ?? '',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textGrey,
                                  height: 1.5),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, thickness: 0.5),
                            ),

                            // Footer Kartu
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor:
                                      AppColors.primary.withOpacity(0.1),
                                  child: const Icon(Iconsax.user,
                                      size: 14, color: AppColors.primary),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    data['dibuatOleh'] ?? 'Admin',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textDark),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                // Tombol Aksi
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => _startEditing(doc),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Icon(Iconsax.edit,
                                            color: AppColors.primary, // Hijau
                                            size: 20),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () => _hapusPengumuman(doc.id),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Icon(Iconsax.trash,
                                            color: AppColors.error, // Merah
                                            size: 20),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
