// lib/main.dart
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'features/auth/services/auth_service.dart'; // Akan kita buat
import 'features/auth/screens/auth_gate.dart'; // Akan kita buat
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    print("Mengaktifkan Firebase App Check...");
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.playIntegrity,
      // appleProvider: AppleProvider.appAttest, // Jika perlu iOS
    );
    print("Firebase App Check Berhasil Diaktifkan.");

    // (Opsional) Coba dapatkan token untuk tes
    // String? token = await FirebaseAppCheck.instance.getToken(true);
    // print("App Check Token (Tes): $token");
  } catch (e) {
    print("!!! ERROR saat mengaktifkan Firebase App Check: $e");
    // Pertimbangkan menampilkan pesan error ke user jika aktivasi gagal total
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // MultiProvider menyiapkan semua "layanan" yang bisa diakses dari mana saja
    return MultiProvider(
      providers: [
        // Menyediakan AuthService ke seluruh aplikasi
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'Aplikasi Laporan Perusahaan',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: AuthGate(),
      ),
    );
  }
}
