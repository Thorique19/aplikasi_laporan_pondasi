// lib/features/reports/screens/tabs/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../auth/services/auth_service.dart';
import '../../services/report_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ReportService _reportService = ReportService();

  void _showChangePasswordDialog() {
    final _formKey = GlobalKey<FormState>();
    final _currentPasswordController = TextEditingController();
    final _newPasswordController = TextEditingController();
    final _confirmPasswordController = TextEditingController();
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Ganti Password"),
              content: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _currentPasswordController,
                      decoration:
                          const InputDecoration(labelText: "Password Saat Ini"),
                      obscureText: true,
                      validator: (val) =>
                          val!.isEmpty ? 'Tidak boleh kosong' : null,
                    ),
                    TextFormField(
                      controller: _newPasswordController,
                      decoration:
                          const InputDecoration(labelText: "Password Baru"),
                      obscureText: true,
                      validator: (val) =>
                          val!.length < 6 ? 'Minimal 6 karakter' : null,
                    ),
                    TextFormField(
                      controller: _confirmPasswordController,
                      decoration: const InputDecoration(
                          labelText: "Konfirmasi Password Baru"),
                      obscureText: true,
                      validator: (val) {
                        if (val != _newPasswordController.text) {
                          return 'Password tidak cocok';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Batal")),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setDialogState(() => _isLoading = true);
                            final authService = Provider.of<AuthService>(
                                context,
                                listen: false);
                            final result = await authService.changePassword(
                              currentPassword: _currentPasswordController.text,
                              newPassword: _newPasswordController.text,
                            );

                            setDialogState(() => _isLoading = false);

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    backgroundColor:
                                        result == "Password berhasil diubah!"
                                            ? Colors.green
                                            : Colors.red,
                                    content: Text(result)),
                              );
                            }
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
    return FutureBuilder<DocumentSnapshot>(
      future: _reportService.getUserProfile(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final userData = snapshot.data!.data() as Map<String, dynamic>;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const CircleAvatar(
                        radius: 40, child: Icon(Icons.person, size: 50)),
                    const SizedBox(height: 16),
                    Text(userData['nama'] ?? 'N/A',
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text(userData['email'] ?? 'N/A',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                      leading: Icon(Icons.badge_outlined),
                      title: Text("Username"),
                      subtitle: Text(userData['username'] ?? 'N/A')),
                  ListTile(
                      leading: Icon(Icons.location_city_outlined),
                      title: Text("Lokasi Pondasi"),
                      subtitle: Text(userData['lokasiPondasi'] ?? 'N/A')),
                  ListTile(
                      leading: Icon(Icons.supervisor_account_outlined),
                      title: Text("Koordinator"),
                      subtitle: Text(userData['koordinator'] ?? 'N/A')),
                  ListTile(
                      leading: Icon(Icons.verified_outlined),
                      title: Text("Status"),
                      subtitle: Text(userData['status'] ?? 'N/A')),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.lock_reset),
              label: const Text("Ganti Password"),
              onPressed: _showChangePasswordDialog,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        );
      },
    );
  }
}
