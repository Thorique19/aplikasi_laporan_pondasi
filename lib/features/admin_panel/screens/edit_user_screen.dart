// lib/features/admin_panel/screens/edit_user_screen.dart
import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../services/admin_service.dart';

class EditUserScreen extends StatefulWidget {
  final UserModel user;
  const EditUserScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();
  bool _isLoading = false;

  // Controller untuk field yang bisa diedit
  late TextEditingController _namaController;
  late TextEditingController _usernameController;
  late TextEditingController _provinsiController;
  late TextEditingController _tahunDimulaiController;

  // State untuk dropdown
  List<String> _lokasiOptions = [];
  List<String> _koordinatorOptions = [];
  String? _selectedLokasi;
  String? _selectedKoordinator;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data awal
    _namaController = TextEditingController(text: widget.user.nama);
    _usernameController = TextEditingController(text: widget.user.username);
    _provinsiController = TextEditingController(text: widget.user.provinsi);
    _tahunDimulaiController =
        TextEditingController(text: widget.user.tahunDimulai);
    _selectedStatus = widget.user.status;
    _selectedLokasi = widget.user.lokasiPondasi;
    _selectedKoordinator = widget.user.koordinator;

    // Ambil data untuk dropdown dari Firestore
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final results = await Future.wait([
      _adminService.getMasterDataList('lokasi').first,
      _adminService.getMasterDataList('koordinator').first,
    ]);
    if (mounted) {
      setState(() {
        _lokasiOptions = results[0];
        _koordinatorOptions = results[1];
        // Pastikan nilai awal ada di dalam options, jika tidak, set ke null
        if (!_lokasiOptions.contains(_selectedLokasi)) {
          _selectedLokasi = null;
        }
        if (!_koordinatorOptions.contains(_selectedKoordinator)) {
          _selectedKoordinator = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _provinsiController.dispose();
    _tahunDimulaiController.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final updatedData = {
        'nama': _namaController.text.trim(),
        'username': _usernameController.text.trim(),
        'lokasiPondasi': _selectedLokasi,
        'provinsi': _provinsiController.text.trim(),
        'koordinator': _selectedKoordinator,
        'tahunDimulai': _tahunDimulaiController.text.trim(),
        'status': _selectedStatus,
      };

      final result =
          await _adminService.updateUserProfile(widget.user.uid, updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.green, content: Text(result)),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Profil ${widget.user.nama}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (value) =>
                    value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (value) =>
                    value!.isEmpty ? 'Username tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _provinsiController,
                decoration: const InputDecoration(labelText: 'Provinsi'),
                validator: (value) =>
                    value!.isEmpty ? 'Provinsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              // --- DROPDOWN UNTUK LOKASI ---
              DropdownButtonFormField<String>(
                value: _selectedLokasi,
                decoration: const InputDecoration(labelText: 'Lokasi Pondasi'),
                items: _lokasiOptions
                    .map((lokasi) =>
                        DropdownMenuItem(value: lokasi, child: Text(lokasi)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedLokasi = value),
                validator: (value) =>
                    value == null ? 'Lokasi harus dipilih' : null,
              ),
              const SizedBox(height: 16),
              // --- DROPDOWN UNTUK KOORDINATOR ---
              DropdownButtonFormField<String>(
                value: _selectedKoordinator,
                decoration: const InputDecoration(labelText: 'Koordinator'),
                items: _koordinatorOptions
                    .map((koor) =>
                        DropdownMenuItem(value: koor, child: Text(koor)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedKoordinator = value),
                validator: (value) =>
                    value == null ? 'Koordinator harus dipilih' : null,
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
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Status Akun'),
                items: ['Aktif', 'Non Aktif']
                    .map((status) =>
                        DropdownMenuItem(value: status, child: Text(status)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Simpan Perubahan"),
                      onPressed: _simpanPerubahan,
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
