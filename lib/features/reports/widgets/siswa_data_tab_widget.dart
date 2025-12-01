// lib/features/reports/screens/widgets/siswa_data_tab_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/report_service.dart';

class SiswaDataTabWidget extends StatefulWidget {
  final String documentId;
  final Map<String, dynamic> initialData;
  final ReportService reportService;
  final int bulan;
  final int tahun;
  final String lokasiPondasi;

  const SiswaDataTabWidget({
    Key? key,
    required this.documentId,
    required this.initialData,
    required this.reportService,
    required this.bulan,
    required this.tahun,
    required this.lokasiPondasi,
  }) : super(key: key);

  @override
  State<SiswaDataTabWidget> createState() => _SiswaDataTabWidgetState();
}

class _SiswaDataTabWidgetState extends State<SiswaDataTabWidget> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isFetchingPrevMonthData = true;

  late TextEditingController _awalBulanController;
  late TextEditingController _baruMasukController;
  late TextEditingController _lulusKeluarController;
  int _akhirBulan = 0;

  @override
  void initState() {
    super.initState();
    _awalBulanController = TextEditingController();
    _baruMasukController = TextEditingController();
    _lulusKeluarController = TextEditingController();

    _loadInitialData();

    _awalBulanController.addListener(_hitungTotal);
    _baruMasukController.addListener(_hitungTotal);
    _lulusKeluarController.addListener(_hitungTotal);
  }

  Future<void> _loadInitialData() async {
    final data = widget.initialData;

    if (data.isNotEmpty && data['awalBulan'] != null) {
      _awalBulanController.text = (data['awalBulan'] ?? 0).toString();
      _baruMasukController.text = (data['baruMasuk'] ?? 0).toString();
      _lulusKeluarController.text = (data['lulusKeluar'] ?? 0).toString();
      (data['pesertaPelatihan'] ?? 0).toString();
      setState(() => _isFetchingPrevMonthData = false);
    } else {
      final jumlahAkhirBulanLalu =
          await widget.reportService.getJumlahSiswaAkhirBulanLalu(
        lokasiPondasi: widget.lokasiPondasi,
        bulanIni: widget.bulan,
        tahunIni: widget.tahun,
      );
      if (mounted) {
        setState(() {
          _awalBulanController.text = jumlahAkhirBulanLalu.toString();
          _baruMasukController.text = '0';
          _lulusKeluarController.text = '0';
          _isFetchingPrevMonthData = false;
        });
      }
    }
    _hitungTotal();
  }

  @override
  void dispose() {
    _awalBulanController.dispose();
    _baruMasukController.dispose();
    _lulusKeluarController.dispose();
    super.dispose();
  }

  void _hitungTotal() {
    final awal = int.tryParse(_awalBulanController.text) ?? 0;
    final masuk = int.tryParse(_baruMasukController.text) ?? 0;
    final keluar = int.tryParse(_lulusKeluarController.text) ?? 0;
    setState(() {
      _akhirBulan = awal + masuk - keluar;
    });
  }

  Future<void> _simpanDataSiswa() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final dataToSave = {
        'awalBulan': int.tryParse(_awalBulanController.text) ?? 0,
        'baruMasuk': int.tryParse(_baruMasukController.text) ?? 0,
        'lulusKeluar': int.tryParse(_lulusKeluarController.text) ?? 0,
        'akhirBulan': _akhirBulan,
      };

      try {
        await widget.reportService
            .updateDataSiswa(widget.documentId, dataToSave);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.green,
              content: Text("Data siswa berhasil disimpan!")));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal menyimpan: $e")));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isFetchingPrevMonthData) {
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text("Total Siswa Bulan ini",
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          TextFormField(
            controller: _awalBulanController,
            decoration: const InputDecoration(
                labelText: 'Jumlah Peserta Lama (Awal Bulan)',
                border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _baruMasukController,
            decoration: const InputDecoration(
                labelText: 'Jumlah Peserta Baru', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lulusKeluarController,
            decoration: const InputDecoration(
                labelText: 'Jumlah Siswa Lulus/Keluar',
                border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          ListTile(
            title: const Text("Jumlah Keseluruhan (Akhir Bulan)",
                style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text(
              _akhirBulan.toString(),
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple),
            ),
          ),
          const SizedBox(height: 24),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton.icon(
                  onPressed: _simpanDataSiswa,
                  icon: const Icon(Icons.save),
                  label: const Text("Simpan Data Siswa"),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
        ],
      ),
    );
  }
}
