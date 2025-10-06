// lib/features/auth/screens/login_screen.dart
import 'package:aplikasi_laporan/features/auth/screens/pengajuan_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
// import 'pengajuan_page.dart'; // Kita bisa hapus ini karena alurnya berubah

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController(); // Ganti nama controller
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);

    // Panggil fungsi signIn dengan parameter username
    final result = await authService.signIn(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
    );

    // Tampilkan pesan error jika login gagal
    if (result != "Login Berhasil" && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: Colors.red,
            content: Text(result ?? "Terjadi error.")),
      );
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login Aplikasi")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: _usernameController,
              decoration:
                  const InputDecoration(labelText: "Username"), // GANTI LABEL
              keyboardType: TextInputType.text, // GANTI KEYBOARD TYPE
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _login,
                    child: const Text("Login"),
                  ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PengajuanPage()),
                );
              },
              child: const Text("Belum punya akun? Ajukan Pendaftaran"),
            )
          ],
        ),
      ),
    );
  }
}
