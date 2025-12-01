// lib/features/auth/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'pengajuan_page.dart'; // Masih kita pakai untuk link 'Ajukan Pendaftaran'

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key}); // Gunakan super.key

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true; // State untuk visibility password
  bool _rememberMe = false; // State untuk switch 'Remember me'
  int _selectedSegment = 0; // 0 untuk Login, 1 untuk Register

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // ... (Logika login kamu tidak berubah) ...
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Username dan password tidak boleh kosong.")),
      );
      return;
    }
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final result = await authService.signIn(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
    );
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

  void _navigateToRegister() {
    // Arahkan ke halaman pengajuan (sesuai UI lama)
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PengajuanPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dapatkan ukuran layar
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      // Kita tidak pakai AppBar lagi
      // appBar: AppBar(title: const Text("Login Aplikasi")),
      body: SingleChildScrollView(
        // Agar bisa di-scroll jika layar kecil
        child: Stack(
          // Tumpuk background dan konten
          children: [
            // --- 1. Background Image & Overlay ---
            Container(
              height: screenSize.height * 0.45, // Kira-kira 45% tinggi layar
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/header.png'),
                  fit: BoxFit.cover,
                ),
              ),
              // Tambahkan overlay gelap jika perlu
              child: Container(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.3), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )),
              ),
            ),

            // --- Logo ---
            Positioned(
              top: 50, // Sesuaikan posisi top
              right: 20, // Sesuaikan posisi right
              child: Image.asset(
                'assets/icon/logo.png',
                height: 50, // Sesuaikan ukuran logo
              ),
            ),

            // --- Konten Utama (Dimulai dari bagian biru) ---
            Padding(
              // Beri sedikit jarak dari atas agar tidak terlalu mepet gambar
              padding: EdgeInsets.only(top: screenSize.height * 0.25),
              child: Column(
                children: [
                  // --- Tulisan "Login" di atas gambar ---
                  const Text(
                    "PONDASI",
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(blurRadius: 5, color: Colors.black54)
                        ]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(
                      height:
                          30), // Jarak antara tulisan Login dan container biru

                  // --- 2. Container Biru Melengkung ---
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700, // Warna biru
                      // Lengkungan hanya di atas
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        // --- 3. Toggle Login/Register ---
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors
                                .blue.shade600, // Warna sedikit lebih muda
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _buildSegmentButton("Login", 0),
                              ),
                              Expanded(
                                child: _buildSegmentButton("Register", 1),
                              ),
                            ],
                          ),
                        ),
                        // Beri jarak sedikit sebelum Card putih
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // --- 4. Card Putih Melengkung ---
                  Container(
                    // Latar belakang putih untuk card form
                    decoration: const BoxDecoration(
                        color: Colors.white,
                        // LENGKUNGAN HANYA DI BAWAH (untuk menutupi sudut container biru)
                        // Jika ingin lengkungan mengikuti biru, pakai ClipPath atau Stack
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        )),
                    padding: const EdgeInsets.fromLTRB(
                        40, 30, 40, 20), // Padding form
                    // Ganti height dengan Column agar dinamis
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // --- 5. Input Fields ---
                        _buildTextField(
                          controller: _usernameController,
                          hintText: "Username",
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(
                          controller: _passwordController,
                          hintText: "Password",
                          icon: Icons.lock_outline,
                          isPassword: true,
                        ),
                        const SizedBox(height: 15),

                        // --- 6. "Remember me" Switch ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Remember me",
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            Switch(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value;
                                });
                              },
                              activeColor: Colors.blue.shade700,
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),

                        // --- 7. Tombol Login ---
                        _isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.grey.shade800, // Warna tombol
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(
                                      double.infinity, 50), // Lebar penuh
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        25), // Sudut melengkung
                                  ),
                                  elevation: 5,
                                ),
                                child: const Text(
                                  "Login",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                        const SizedBox(height: 20),

                        // --- 8. Link Pendaftaran ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Belum Punya Akun? ",
                                style: TextStyle(color: Colors.grey.shade700)),
                            GestureDetector(
                              onTap: _navigateToRegister,
                              child: Text(
                                "Ajukan Pendaftaran",
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget untuk tombol toggle Login/Register
  Widget _buildSegmentButton(String text, int index) {
    bool isSelected = _selectedSegment == index;
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          // Jika klik Register, langsung arahkan ke halaman pengajuan
          _navigateToRegister();
        } else {
          // Jika klik Login, update state (jika perlu logika beda)
          setState(() {
            _selectedSegment = index;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : Colors.transparent, // Background putih jika terpilih
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? Colors.blue.shade700
                : Colors.white, // Warna teks berubah
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Helper widget untuk membuat TextField dengan gaya yang diinginkan
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.grey.shade500),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade500,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              )
            : null,
        filled: true,
        fillColor: Colors.grey.shade100, // Warna background input
        contentPadding:
            const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0), // Sudut melengkung
          borderSide: BorderSide.none, // Hilangkan border default
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0),
          borderSide: BorderSide(
              color: Colors.grey.shade300, width: 1.0), // Border tipis
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25.0),
          borderSide: BorderSide(
              color: Colors.blue.shade700, width: 1.5), // Border saat fokus
        ),
      ),
    );
  }
}
