// lib/features/reports/screens/widgets/catatan_form_widget.dart

import 'package:flutter/material.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

class CatatanFormWidget extends StatefulWidget {
  final String documentId;
  final String initialCatatan;
  final ReportService reportService;

  const CatatanFormWidget({
    Key? key,
    required this.documentId,
    required this.initialCatatan,
    required this.reportService,
  }) : super(key: key);

  @override
  State<CatatanFormWidget> createState() => _CatatanFormWidgetState();
}

class _CatatanFormWidgetState extends State<CatatanFormWidget> {
  late final TextEditingController _catatanController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _catatanController = TextEditingController(text: widget.initialCatatan);
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _simpanCatatan() async {
    setState(() => _isLoading = true);
    try {
      await widget.reportService.updateCatatan(
        widget.documentId,
        _catatanController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              backgroundColor: Colors.green,
              content: Text("Catatan berhasil disimpan!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal menyimpan catatan: $e")),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Catatan Bulanan",
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          TextFormField(
            controller: _catatanController,
            maxLines: 15,
            decoration: const InputDecoration(
              hintText: "Tuliskan catatan bulanan di sini...",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text("Simpan Catatan"),
                  onPressed: _simpanCatatan,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
        ],
      ),
    );
  }
}
