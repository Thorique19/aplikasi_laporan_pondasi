// lib/features/reports/screens/widgets/kegiatan_form_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

// Model lokal untuk mengelola state setiap baris form
class KegiatanItem {
  String? jenis;
  TextEditingController customJenisController;
  TextEditingController kelasController;
  TextEditingController hadirController;

  KegiatanItem({
    this.jenis,
    required this.customJenisController,
    required this.kelasController,
    required this.hadirController,
  });

  void dispose() {
    customJenisController.dispose();
    kelasController.dispose();
    hadirController.dispose();
  }
}

class KegiatanFormWidget extends StatefulWidget {
  final String documentId;
  final Map<String, List<dynamic>> initialData;
  final ReportService reportService;

  const KegiatanFormWidget({
    Key? key,
    required this.documentId,
    required this.initialData,
    required this.reportService,
  }) : super(key: key);

  @override
  State<KegiatanFormWidget> createState() => _KegiatanFormWidgetState();
}

class _KegiatanFormWidgetState extends State<KegiatanFormWidget> {
  final String _manualInputOption = 'Lainnya';
  final Map<String, List<String>> _kegiatanKelasMap = {
    'Pelajaran Komputer': ['A', 'B', 'C'],
    'PG/TK': ['Pra TK', 'A', 'B'],
    'Calistung': ['A', 'B', 'C'],
    'Keterampilan': [], // Array kosong berarti input kelas manual
  };

  String _selectedMinggu = 'minggu1';
  List<KegiatanItem> _kegiatanItems = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDataForSelectedWeek();
  }

  @override
  void dispose() {
    for (var item in _kegiatanItems) {
      item.dispose();
    }
    super.dispose();
  }

  void _loadDataForSelectedWeek() {
    for (var item in _kegiatanItems) {
      item.dispose();
    }

    List<dynamic> data = widget.initialData[_selectedMinggu] ?? [];
    setState(() {
      _kegiatanItems = List<KegiatanItem>.from(data.map((itemData) {
        String jenis = itemData['jenis']?.toString() ?? '';
        bool isCustomJenis =
            !_kegiatanKelasMap.containsKey(jenis) && jenis.isNotEmpty;

        return KegiatanItem(
          jenis: isCustomJenis
              ? _manualInputOption
              : (jenis.isEmpty ? null : jenis),
          customJenisController:
              TextEditingController(text: isCustomJenis ? jenis : ''),
          kelasController:
              TextEditingController(text: itemData['kelas']?.toString() ?? ''),
          hadirController:
              TextEditingController(text: itemData['hadir']?.toString() ?? '0'),
        );
      }));
    });
  }

  void _tambahKegiatan() {
    setState(() {
      _kegiatanItems.add(KegiatanItem(
        customJenisController: TextEditingController(),
        kelasController: TextEditingController(),
        hadirController: TextEditingController(text: '0'),
      ));
    });
  }

  void _hapusKegiatan(int index) {
    setState(() {
      _kegiatanItems[index].dispose();
      _kegiatanItems.removeAt(index);
    });
  }

  Future<void> _showDeleteConfirmationDialog(int index) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Kegiatan?'),
          content: const Text('Anda yakin ingin menghapus item kegiatan ini?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () {
                _hapusKegiatan(index);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _simpanKegiatan() async {
    setState(() => _isLoading = true);

    final dataToSave = _kegiatanItems.map((item) {
      final jenisKegiatan = item.jenis == _manualInputOption
          ? item.customJenisController.text
          : item.jenis;

      return {
        'jenis': jenisKegiatan,
        'kelas': item.kelasController.text,
        'hadir': int.tryParse(item.hadirController.text) ?? 0,
      };
    }).toList();

    try {
      await widget.reportService
          .updateKegiatan(widget.documentId, _selectedMinggu, dataToSave);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.green,
              content:
                  Text("Data kegiatan $_selectedMinggu berhasil disimpan!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal menyimpan: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> jenisKegiatanOptions = _kegiatanKelasMap.keys.toList()
      ..add(_manualInputOption);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedMinggu,
              decoration: const InputDecoration(
                  labelText: 'Pilih Minggu', border: OutlineInputBorder()),
              items: ['minggu1', 'minggu2', 'minggu3', 'minggu4', 'minggu5']
                  .map((minggu) => DropdownMenuItem(
                      value: minggu, child: Text(minggu.toUpperCase())))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedMinggu = value;
                    _loadDataForSelectedWeek();
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _kegiatanItems.length,
              itemBuilder: (context, index) {
                final item = _kegiatanItems[index];

                bool isKelasManual = true;
                List<String> kelasOptions = [];
                if (item.jenis != null && item.jenis != _manualInputOption) {
                  if (_kegiatanKelasMap[item.jenis]!.isNotEmpty) {
                    isKelasManual = false;
                    kelasOptions = _kegiatanKelasMap[item.jenis]!;
                  }
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          value: item.jenis,
                          isExpanded: true,
                          decoration: InputDecoration(
                              labelText: 'Jenis Kegiatan',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () =>
                                    _showDeleteConfirmationDialog(index),
                              )),
                          items: jenisKegiatanOptions
                              .map((kegiatan) => DropdownMenuItem(
                                  value: kegiatan, child: Text(kegiatan)))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              item.jenis = value;
                              item.kelasController.clear();
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Pilih jenis kegiatan' : null,
                        ),
                        if (item.jenis == _manualInputOption)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: TextFormField(
                              controller: item.customJenisController,
                              decoration: const InputDecoration(
                                  labelText: 'Tulis Jenis Kegiatan (Lainnya)'),
                            ),
                          ),
                        if (isKelasManual && item.jenis != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: TextFormField(
                              controller: item.kelasController,
                              decoration: const InputDecoration(
                                  labelText: 'Kelas (Input Manual)'),
                            ),
                          )
                        else if (!isKelasManual)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: DropdownButtonFormField<String>(
                              value: kelasOptions
                                      .contains(item.kelasController.text)
                                  ? item.kelasController.text
                                  : null,
                              decoration: const InputDecoration(
                                  labelText: 'Pilih Kelas'),
                              items: kelasOptions
                                  .map((kelas) => DropdownMenuItem(
                                      value: kelas, child: Text(kelas)))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  item.kelasController.text = value ?? '';
                                });
                              },
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextFormField(
                            controller: item.hadirController,
                            decoration: const InputDecoration(
                                labelText: 'Jumlah Hadir'),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 70),
          ],
        ),
      ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Simpan Data Kegiatan"),
                onPressed: _simpanKegiatan,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahKegiatan,
        child: const Icon(Icons.add),
        tooltip: "Tambah Kegiatan",
      ),
    );
  }
}
