// lib/features/auth/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream untuk mendeteksi perubahan status login
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // --- FUNGSI LOGIN BARU DENGAN LOGIKA USERNAME ---
  Future<String?> signIn(
      {required String username, required String password}) async {
    // Validasi input dasar
    if (username.isEmpty || password.isEmpty) {
      return "Username dan password tidak boleh kosong.";
    }

    try {
      // 1. Cari user di Firestore berdasarkan username
      final userQuery = await _firestore
          .collection('users')
          .where('username', isEqualTo: username.trim())
          .limit(1)
          .get();

      // 2. Jika tidak ditemukan, beri pesan error
      if (userQuery.docs.isEmpty) {
        return "Username tidak ditemukan.";
      }

      // 3. Jika ditemukan, ambil alamat email dari dokumen tersebut
      final userDoc = userQuery.docs.first;
      final email = userDoc.data()['email'] as String?;

      if (email == null || email.isEmpty) {
        return "Akun ini tidak memiliki email terdaftar. Hubungi admin.";
      }

      // 4. Lakukan login ke Firebase Auth menggunakan email yang ditemukan dan password asli
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      return "Login Berhasil";
    } on FirebaseAuthException catch (e) {
      // Tangani error spesifik dari Firebase Auth (seperti password salah)
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return "Password salah.";
      }
      return "Gagal login: ${e.message}"; // Error lain dari Firebase Auth
    } catch (e) {
      // Tangani error umum (misal: masalah jaringan)
      return "Terjadi error tidak dikenal: $e";
    }
  }

  // Tambahkan fungsi ini di dalam class AuthService

  /// Fungsi untuk mengganti password pengguna
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return "Tidak ada pengguna yang login.";
      }

      // Re-autentikasi pengguna dengan password saat ini untuk keamanan
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      await user.reauthenticateWithCredential(cred);

      // Jika re-autentikasi berhasil, update password
      await user.updatePassword(newPassword);

      return "Password berhasil diubah!";
    } on FirebaseAuthException catch (e) {
      // Tangani error umum seperti password lama yang salah
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return "Password saat ini yang Anda masukkan salah.";
      }
      return "Gagal mengubah password: ${e.message}";
    } catch (e) {
      return "Terjadi error tidak dikenal.";
    }
  }

  // Fungsi untuk Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
