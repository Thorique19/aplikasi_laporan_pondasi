// lib/features/reports/screens/tab/summary_tab.dart

import 'package:flutter/material.dart';

class SummaryTabWidget extends StatelessWidget {
  final Map<String, dynamic> reportData;

  const SummaryTabWidget({Key? key, required this.reportData})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Logika Perhitungan Dimulai di Sini ---
    // 1. Hitung Total Kehadiran per Kegiatan
    final kegiatanData =
        Map<String, List<dynamic>>.from(reportData['kegiatan'] ?? {});
    final totalKehadiran = <String, int>{};

    kegiatanData.forEach((minggu, listKegiatan) {
      for (var item in listKegiatan) {
        final jenis = item['jenis'] as String?;
        final hadir = item['hadir'] as int?;
        if (jenis != null && hadir != null) {
          totalKehadiran[jenis] = (totalKehadiran[jenis] ?? 0) + hadir;
        }
      }
    });

    // --- Tampilan UI Dimulai di Sini ---
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // --- Kartu Ringkasan Kegiatan ---
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Ringkasan Kehadiran",
                    style: Theme.of(context).textTheme.titleLarge),
                const Divider(),
                if (totalKehadiran.isEmpty)
                  const Text("Belum ada data kegiatan yang diisi.")
                else
                  ...totalKehadiran.entries.map((entry) {
                    return ListTile(
                      title: Text(entry.key),
                      trailing: Text(
                        '${entry.value} Siswa',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    );
                  }).toList(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
