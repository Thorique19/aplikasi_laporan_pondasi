// lib/features/auth/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/auth_service.dart';
import '../widgets/auth_text_field.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // --- STATE ---
  bool _isRegisterView = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  // --- STORAGE ---
  final _storage = const FlutterSecureStorage();

  // --- CONTROLLERS ---
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final _regNamaController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regProvinsiController = TextEditingController();
  final _regLokasiController = TextEditingController();
  final _regTahunController = TextEditingController();
  final _regKoordinatorController = TextEditingController();

  // KEYS
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final savedUsername = await _storage.read(key: 'username');
      final savedPassword = await _storage.read(key: 'password');

      if (savedUsername != null && savedPassword != null) {
        setState(() {
          _usernameController.text = savedUsername;
          _passwordController.text = savedPassword;
          _rememberMe = true;
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat credentials: $e");
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _regNamaController.dispose();
    _regEmailController.dispose();
    _regProvinsiController.dispose();
    _regLokasiController.dispose();
    _regTahunController.dispose();
    _regKoordinatorController.dispose();
    super.dispose();
  }

  // --- LOGIKA LOGIN ---
  Future<void> _login() async {
    if (!_loginFormKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    final authService = Provider.of<AuthService>(context, listen: false);

    final result = await authService.signIn(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (result == "Login Berhasil") {
      if (_rememberMe) {
        await _storage.write(
            key: 'username', value: _usernameController.text.trim());
        await _storage.write(
            key: 'password', value: _passwordController.text.trim());
      } else {
        await _storage.delete(key: 'username');
        await _storage.delete(key: 'password');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result ?? "Gagal Login", style: GoogleFonts.poppins()),
        backgroundColor: AppColors.error, // Merah
        behavior: SnackBarBehavior.floating,
      ));
      setState(() => _isLoading = false);
    }
  }

  // --- LOGIKA REGISTER ---
  Future<void> _register() async {
    if (!_registerFormKey.currentState!.validate()) return;

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            // Icon Aksen (Kuning)
            const Icon(Icons.help_outline_rounded,
                color: AppColors.accent, size: 28),
            const SizedBox(width: 12),
            Text("Konfirmasi",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.textDark)),
          ],
        ),
        content: Text(
          "Pastikan data yang Anda masukkan sudah benar. Data akan dikirim ke Admin untuk verifikasi.",
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Periksa Lagi",
                style: GoogleFonts.poppins(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, // Hijau
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Text("Ya, Kirim",
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      await FirebaseFirestore.instance.collection('registration_requests').add({
        'nama': _regNamaController.text.trim(),
        'email': _regEmailController.text.trim(),
        'provinsi': _regProvinsiController.text.trim(),
        'lokasiPondasi': _regLokasiController.text.trim(),
        'tahunDimulai': _regTahunController.text.trim(),
        'koordinator': _regKoordinatorController.text.trim(),
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Gagal: $e", style: GoogleFonts.poppins()),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.green.shade50, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded,
                      size: 50, color: Colors.green.shade600)
                  .animate()
                  .scale(curve: Curves.elasticOut, duration: 400.ms),
            ),
            const SizedBox(height: 16),
            Text("Berhasil Terkirim!",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.textDark)),
            const SizedBox(height: 8),
            Text(
              "Admin akan memverifikasi data Anda.\nSilakan cek email secara berkala.",
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.poppins(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _isRegisterView = false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text("Kembali ke Login",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _toggleView(int index) {
    setState(() {
      _isRegisterView = (index == 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

    final double containerHeight =
        _isRegisterView ? size.height * 0.85 : size.height * 0.55;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // --- 1. BACKGROUND HEADER (SESUAI TEMA) ---
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.5,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/header.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      // Gradient Hijau Tua ke Transparan
                      AppColors.primaryDark.withOpacity(0.9),
                      AppColors.primary.withOpacity(0.6),
                      Colors.transparent
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),

          // --- 2. LOGO ---
          AnimatedPositioned(
            duration: const Duration(milliseconds: 800),
            curve: Curves.fastOutSlowIn,
            top: _isRegisterView ? size.height * 0.05 : size.height * 0.10,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Hero(
                  tag: 'app_logo',
                  child: Image.asset(
                    'assets/icon/logo.png',
                    height: _isRegisterView ? 80 : 100,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 400),
                  opacity: _isRegisterView ? 0.0 : 1.0,
                  child: Column(
                    children: [
                      Text("PONDASI",
                          style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w800, // Lebih tebal
                              color: Colors.white,
                              shadows: [
                                const Shadow(
                                    color: Colors.black38,
                                    blurRadius: 10,
                                    offset: Offset(0, 4))
                              ])),
                      Text("Pondok Cerdas Indonesia",
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 1.0)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- 3. WHITE CONTAINER ---
          AnimatedAlign(
            duration: const Duration(milliseconds: 800),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.fastOutSlowIn,
              height: containerHeight,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5))
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                      30, 30, 30, 20 + bottomInset + safeAreaBottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- TOGGLE SWITCH ---
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Stack(
                          children: [
                            AnimatedAlign(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              alignment: _isRegisterView
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                width: (size.width - 60) / 2,
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2))
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _toggleView(0),
                                    behavior: HitTestBehavior.translucent,
                                    child: Center(
                                        child: Text("Login",
                                            style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                color: !_isRegisterView
                                                    ? AppColors.primary
                                                    : AppColors.textGrey))),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _toggleView(1),
                                    behavior: HitTestBehavior.translucent,
                                    child: Center(
                                        child: Text("Register",
                                            style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                color: _isRegisterView
                                                    ? AppColors.primary
                                                    : AppColors.textGrey))),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // --- CONTENT SWITCHER ---
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                        begin: const Offset(0, 0.1),
                                        end: Offset.zero)
                                    .animate(CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOut)),
                                child: child,
                              ));
                        },
                        child: _isRegisterView
                            ? _buildRegisterForm()
                            : _buildLoginForm(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        key: const ValueKey('Login'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // USERNAME
          AuthTextField(
              controller: _usernameController,
              hint: "Username",
              icon: Icons.person_outline),
          const SizedBox(height: 16),
          // PASSWORD
          AuthTextField(
            controller: _passwordController,
            hint: "Password",
            icon: Icons.lock_outline,
            isPassword: true,
            isObscure: _obscurePassword,
            onToggleObscure: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 8),
          // CHECKBOX REMEMBER ME
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _rememberMe,
                  activeColor: AppColors.primary, // Hijau
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                  onChanged: (val) => setState(() => _rememberMe = val!),
                ),
              ),
              const SizedBox(width: 8),
              Text("Ingat Saya",
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.textGrey)),
            ],
          ),
          const SizedBox(height: 20),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, // Hijau
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                    shadowColor: AppColors.primary.withOpacity(0.3),
                  ),
                  child: Text("Masuk Sekarang",
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
          const SizedBox(height: 16),
          Center(
              child: Text("Versi beta 1.0.0",
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.textGrey.withOpacity(0.5)))),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        key: const ValueKey('Register'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
              controller: _regNamaController,
              hint: "Nama Lengkap",
              icon: Icons.badge_outlined),
          const SizedBox(height: 16),
          AuthTextField(
              controller: _regEmailController,
              hint: "Email Aktif",
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: AuthTextField(
                      controller: _regProvinsiController,
                      hint: "Provinsi",
                      icon: Icons.map_outlined)),
              const SizedBox(width: 12),
              Expanded(
                  child: AuthTextField(
                      controller: _regTahunController,
                      hint: "Tahun Mulai",
                      icon: Icons.calendar_today_outlined,
                      keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(
              controller: _regLokasiController,
              hint: "Lokasi Pondasi",
              icon: Icons.location_city_outlined),
          const SizedBox(height: 16),
          AuthTextField(
              controller: _regKoordinatorController,
              hint: "Koordinator",
              icon: Icons.supervisor_account_outlined),
          const SizedBox(height: 30),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, // Hijau
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                    shadowColor: AppColors.primary.withOpacity(0.3),
                  ),
                  child: Text("Kirim Pengajuan",
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
