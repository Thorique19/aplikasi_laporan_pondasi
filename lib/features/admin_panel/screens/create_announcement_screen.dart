// lib/features/admin_panel/screens/create_announcement_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({Key? key}) : super(key: key);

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

  Future<void> _kirim() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Ambil nama admin yang sedang login
      final adminUid = FirebaseAuth.instance.currentUser!.uid;
      final adminDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(adminUid)
          .get();
      final namaAdmin = adminDoc.data()?['nama'] ?? 'Admin';

      final result = await _adminService.kirimPengumuman(
        judul: _judulController.text,
        isi: _isiController.text,
        namaAdmin: namaAdmin,
      );

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result)));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Buat Pengumuman Baru")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _judulController,
                decoration: InputDecoration(labelText: "Judul Pengumuman"),
                validator: (val) =>
                    val!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _isiController,
                decoration: InputDecoration(
                    labelText: "Isi Pengumuman",
                    alignLabelWithHint: true,
                    border: OutlineInputBorder()),
                maxLines: 10,
                validator: (val) =>
                    val!.isEmpty ? 'Isi tidak boleh kosong' : null,
              ),
              SizedBox(height: 24),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _kirim,
                      icon: Icon(Icons.send),
                      label: Text("Kirim ke Semua Guru"),
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
