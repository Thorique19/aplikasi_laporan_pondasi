// lib/features/reports/screens/tabs/home_tab_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/report_service.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({Key? key}) : super(key: key);

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  final ReportService _reportService = ReportService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: _reportService.getUserProfile(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return const Center(child: Text("Profil user tidak ditemukan."));
        }

        final userData = userSnapshot.data!.data() as Map<String, dynamic>;
        final namaGuru = userData['nama'] as String? ?? 'Guru';
        final lokasiPondasi = userData['lokasiPondasi'] as String? ?? 'N/A';

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text("Selamat Datang, $namaGuru!",
                style: Theme.of(context).textTheme.headlineSmall),
            Text("Lokasi: $lokasiPondasi",
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            const Divider(thickness: 1),
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 8),
              child: Text("Pengumuman Terbaru",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            StreamBuilder<QuerySnapshot>(
              stream: _reportService.getPengumumanStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text("Tidak ada pengumuman baru.");
                }
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final timestamp = data['timestamp'] as Timestamp?;
                    return Card(
                      elevation: 1,
                      child: ListTile(
                        leading: const Icon(Icons.campaign_outlined),
                        title: Text(data['judul'] ?? '',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "${data['isi'] ?? ''}\n- ${data['dibuatOleh'] ?? 'Admin'}"
                          "${timestamp != null ? ' (${DateFormat('dd MMM').format(timestamp.toDate())})' : ''}",
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
