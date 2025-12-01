// lib/features/admin_panel/screens/recap_screen.dart
import 'package:flutter/material.dart';
import 'package:aplikasi_laporan/core/models/recap_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';

class RecapScreen extends StatefulWidget {
  const RecapScreen({Key? key}) : super(key: key);

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  final AdminService _adminService = AdminService();

  int _selectedTahun = DateTime.now().year;
  List<RecapModel>? _recapData;
  bool _isLoading = false;

  final List<int> _tahunOptions = [
    DateTime.now().year,
    DateTime.now().year - 1,
    DateTime.now().year - 2,
    2020,
    2019
  ];

  void _generateRecap() async {
    setState(() {
      _isLoading = true;
      _recapData = null;
    });

    final data = await _adminService.generateAnnualRecap(_selectedTahun);

    if (mounted) {
      setState(() {
        _recapData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hitung total keseluruhan
    int totalPesertaBaru = 0;
    int totalPesertaLama = 0;
    int totalKeseluruhan = 0;
    if (_recapData != null) {
      for (var item in _recapData!) {
        totalPesertaBaru += item.pesertaBaru;
        totalPesertaLama += item.pesertaLama;
        totalKeseluruhan += item.jumlahKeseluruhan;
      }
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedTahun,
                    decoration: const InputDecoration(
                        labelText: 'Pilih Tahun Rekap',
                        border: OutlineInputBorder()),
                    items: _tahunOptions
                        .map((t) => DropdownMenuItem(
                            value: t, child: Text(t.toString())))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedTahun = val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _generateRecap,
                  child: const Text("Generate"),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16)),
                )
              ],
            ),
            const Divider(height: 24),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_recapData == null)
              const Expanded(
                  child: Center(
                      child: Text(
                          "Pilih tahun lalu tekan 'Generate' untuk melihat rekap.")))
            else if (_recapData!.isEmpty)
              const Expanded(
                  child: Center(
                      child: Text(
                          "Tidak ada data laporan ditemukan untuk tahun yang dipilih.")))
            else
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // --- Tabel Detail Per Lokasi ---
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Lokasi')),
                            DataColumn(
                                label: Text('Peserta Baru'), numeric: true),
                            DataColumn(
                                label: Text('Peserta Lama'), numeric: true),
                            DataColumn(
                                label: Text('Jumlah Keseluruhan'),
                                numeric: true),
                          ],
                          rows: [
                            ..._recapData!.map((recap) => DataRow(
                                  cells: [
                                    DataCell(Text(recap.lokasi)),
                                    DataCell(
                                        Text(recap.pesertaBaru.toString())),
                                    DataCell(
                                        Text(recap.pesertaLama.toString())),
                                    DataCell(Text(
                                        recap.jumlahKeseluruhan.toString())),
                                  ],
                                )),
                            // Baris Total
                            DataRow(cells: [
                              const DataCell(Text('TOTAL',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(totalPesertaBaru.toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                              DataCell(Text(totalPesertaLama.toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                              DataCell(Text(totalKeseluruhan.toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                            ])
                          ],
                        ),
                      ),
                      // ... (bisa ditambahkan tabel kedua untuk data lainnya seperti di foto) ...
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
