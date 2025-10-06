// lib/main.dart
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
