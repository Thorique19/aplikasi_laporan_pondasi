// lib/features/reports/screens/widgets/keuangan_form_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

class KeuanganFormWidget extends StatefulWidget {
  final String documentId;
  final Map<String, List<dynamic>> initialData;
  final ReportService reportService;

  const KeuanganFormWidget({
    Key? key,
    required this.documentId,
    required this.initialData,
    required this.reportService,
  }) : super(key: key);

  @override
  State<KeuanganFormWidget> createState() => _KeuanganFormWidgetState();
}

class _KeuanganFormWidgetState extends State<KeuanganFormWidget> {
  String _selectedMinggu = 'minggu1';
  List<Map<String, dynamic>> _transaksiList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDataForSelectedWeek();
  }

  void _loadDataForSelectedWeek() {
    List<dynamic> data = widget.initialData[_selectedMinggu] ?? [];
    setState(() {
      _transaksiList = List<Map<String, dynamic>>.from(data.map((item) => {
            'keterangan': item['keterangan']?.toString() ?? '',
            'debit': item['debit']?.toString() ?? '0',
            'kredit': item['kredit']?.toString() ?? '0',
          }));
    });
  }

  void _tambahTransaksi() {
    setState(() {
      _transaksiList.add({
        'keterangan': '',
        'debit': '0',
        'kredit': '0',
      });
    });
  }

  void _hapusTransaksi(int index) {
    setState(() {
      _transaksiList.removeAt(index);
    });
  }

  Future<void> _simpanKeuangan() async {
    setState(() => _isLoading = true);
    final dataToSave = _transaksiList.map((item) {
      return {
        'keterangan': item['keterangan'],
        'debit': int.tryParse(item['debit']) ?? 0,
        'kredit': int.tryParse(item['kredit']) ?? 0,
      };
    }).toList();

    try {
      await widget.reportService
          .updateKeuangan(widget.documentId, _selectedMinggu, dataToSave);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.green,
              content:
                  Text("Data keuangan $_selectedMinggu berhasil disimpan!")),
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
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedMinggu,
              decoration: InputDecoration(
                labelText: 'Pilih Minggu',
                border: OutlineInputBorder(),
              ),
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
            const SizedBox(height: 20),
            ..._transaksiList.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> item = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: item['keterangan'],
                        decoration: InputDecoration(
                            labelText: 'Keterangan',
                            suffixIcon: IconButton(
                              icon:
                                  Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _hapusTransaksi(index),
                            )),
                        onChanged: (value) => item['keterangan'] = value,
                      ),
                      TextFormField(
                        initialValue: item['debit'],
                        decoration: InputDecoration(labelText: 'Debit'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        onChanged: (value) => item['debit'] = value,
                      ),
                      TextFormField(
                        initialValue: item['kredit'],
                        decoration: InputDecoration(labelText: 'Kredit'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        onChanged: (value) => item['kredit'] = value,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text("Simpan Data Keuangan"),
                    onPressed: _simpanKeuangan,
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahTransaksi,
        label: Text("Tambah Transaksi"),
        icon: Icon(Icons.add),
      ),
    );
  }
}
