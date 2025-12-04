// lib/features/auth/screens/auth_gate.dart
import 'package:aplikasi_laporan/features/reports/screens/teacher_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'package:aplikasi_laporan/features/admin_panel/screens/admin_dashboard_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          // Jika user sudah login, kita cek rolenya
          return CheckUserRole(user: snapshot.data!);
        }

        // Jika belum login, arahkan ke LoginScreen
        return LoginScreen();
      },
    );
  }
}

// WIDGET BARU UNTUK MEMERIKSA ROLE PENGGUNA
class CheckUserRole extends StatelessWidget {
  final User user;
  const CheckUserRole({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future:
          FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
      builder:
          (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text("Terjadi error.")));
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;

          // Inilah logika pengalihannya
          if (data['role'] == 'admin') {
            // Jika role adalah admin, arahkan ke dashboard admin
            return const AdminDashboardScreen();
          } else {
            // Jika bukan admin (berarti guru), arahkan ke halaman utama guru
            return const TeacherDashboardScreen();
          }
        }

        // Jika data user tidak ditemukan di firestore, fallback ke halaman login
        return LoginScreen();
      },
    );
  }
}
