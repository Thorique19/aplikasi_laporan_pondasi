import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    // 1. Minta Izin
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Izin notifikasi: DIBERIKAN');

      // 2. SUBSCRIBE KE TOPIK 'pengumuman'
      // Ini kuncinya: Semua user otomatis masuk grup "pengumuman"
      await _firebaseMessaging.subscribeToTopic('pengumuman');
      print('Berhasil subscribe ke topik: pengumuman');
    } else {
      print('Izin notifikasi: DITOLAK');
    }

    // 3. Handler Foreground (Aplikasi sedang dibuka)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Notifikasi Foreground: ${message.notification?.title}');
      // Opsional: Tampilkan snackbar atau dialog custom di sini
    });
  }
}
