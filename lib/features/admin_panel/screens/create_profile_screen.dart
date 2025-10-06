// lib/features/admin_panel/screens/create_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:aplikasi_laporan/core/models/request_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';

class CreateProfileScreen extends StatefulWidget {
  final RequestModel request;
  const CreateProfileScreen({Key? key, required this.request})
      : super(key: key);

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();
  bool _isLoading = false;

  final _uidController = TextEditingController();
  final _usernameController = TextEditingController();

  List<String> _lokasiOptions = [];
  List<String> _koordinatorOptions = [];
  String? _selectedLokasi;
  String? _selectedKoordinator;
  String _selectedRole = 'guru';
  String _selectedStatus = 'Aktif';

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
    _usernameController.text =
        widget.request.email.split('@').first.replaceAll('.', '_');
    _selectedLokasi = widget.request.lokasiPondasi;
    _selectedKoordinator = widget.request.koordinator;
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
        if (!_lokasiOptions.contains(_selectedLokasi)) {
          _selectedLokasi = null;
        }
        if (!_koordinatorOptions.contains(_selectedKoordinator)) {
          _selectedKoordinator = null;
        }
      });
    }
  }

  Future<void> _simpanProfil() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final profileData = {
        'username': _usernameController.text.trim(),
        'nama': widget.request.nama,
        'email': widget.request.email,
        'lokasiPondasi': _selectedLokasi,
        'provinsi': widget.request.provinsi,
        'tahunDimulai': widget.request.tahunDimulai,
        'koordinator': _selectedKoordinator,
        'role': _selectedRole,
        'status': _selectedStatus,
      };

      final result = await _adminService.createProfileAndClearRequest(
        uid: _uidController.text.trim(),
        requestId: widget.request.id,
        profileData: profileData,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.green, content: Text(result)),
        );
        // Kembali 2x untuk menutup halaman ini dan refresh halaman sebelumnya
        int count = 0;
        Navigator.of(context).popUntil((_) => count++ >= 2);
      }
    }
  }

  @override
  void dispose() {
    _uidController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lengkapi Profil Guru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                  "Langkah 2/2: Lengkapi dan simpan profil. Pastikan Anda sudah membuat akun & menyalin UID dari Authentication Console.",
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),

              // --- BAGIAN INPUT ADMIN ---
              Text("Data Akun Baru",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _uidController,
                decoration: const InputDecoration(
                    labelText: 'PASTE User UID dari Firebase Console',
                    border: OutlineInputBorder()),
                validator: (value) =>
                    value!.isEmpty ? 'UID tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                    labelText: 'Username untuk Login',
                    border: OutlineInputBorder()),
                validator: (value) =>
                    value!.isEmpty ? 'Username tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(
                    labelText: 'Role', border: OutlineInputBorder()),
                items: ['guru', 'admin']
                    .map((role) =>
                        DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedRole = value!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                    labelText: 'Status', border: OutlineInputBorder()),
                items: ['Aktif', 'Non Aktif']
                    .map((status) =>
                        DropdownMenuItem(value: status, child: Text(status)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedStatus = value!),
              ),
              const Divider(height: 32),

              // --- BAGIAN INFORMASI DARI PENGAJUAN (READ-ONLY) ---
              Text("Data dari Pengajuan",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                  elevation: 0,
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        InfoTile(
                            icon: Icons.person,
                            title: 'Nama Lengkap',
                            subtitle: widget.request.nama),
                        InfoTile(
                            icon: Icons.email,
                            title: 'Email',
                            subtitle: widget.request.email),
                        const SizedBox(height: 12),
                        // Ganti TextFormField menjadi Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedLokasi,
                          decoration: const InputDecoration(
                              labelText: 'Lokasi Pondasi',
                              border: OutlineInputBorder()),
                          items: _lokasiOptions
                              .map((lokasi) => DropdownMenuItem(
                                  value: lokasi, child: Text(lokasi)))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedLokasi = value),
                          validator: (value) =>
                              value == null ? 'Lokasi harus dipilih' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedKoordinator,
                          decoration: const InputDecoration(
                              labelText: 'Koordinator',
                              border: OutlineInputBorder()),
                          items: _koordinatorOptions
                              .map((koor) => DropdownMenuItem(
                                  value: koor, child: Text(koor)))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedKoordinator = value),
                          validator: (value) => value == null
                              ? 'Koordinator harus dipilih'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        InfoTile(
                            icon: Icons.map,
                            title: 'Provinsi',
                            subtitle: widget.request.provinsi),
                        InfoTile(
                            icon: Icons.calendar_today,
                            title: 'Tahun Dimulai',
                            subtitle: widget.request.tahunDimulai),
                      ],
                    ),
                  )),

              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label:
                          const Text('Simpan Profil Guru & Hapus Permintaan'),
                      onPressed: _simpanProfil,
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

// Widget helper untuk menampilkan info agar lebih rapi
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const InfoTile(
      {Key? key,
      required this.icon,
      required this.title,
      required this.subtitle})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
