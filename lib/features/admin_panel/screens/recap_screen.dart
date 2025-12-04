import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:aplikasi_laporan/core/models/recap_model.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key});

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  final AdminService _adminService = AdminService();
  int _selectedTahun = DateTime.now().year;
  List<RecapModel>? _recapData;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final bool showAppBar = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              title: Text("Rekap Tahunan",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              backgroundColor: AppColors.background,
              elevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: AppColors.textDark),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            // CONTROL PANEL
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5))
                  ]),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _selectedTahun,
                          icon: const Icon(Iconsax.calendar_edit,
                              color: AppColors.primary),
                          isExpanded: true,
                          items:
                              List.generate(5, (i) => DateTime.now().year - i)
                                  .map((t) => DropdownMenuItem(
                                      value: t,
                                      child: Text("Tahun $t",
                                          style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600))))
                                  .toList(),
                          onChanged: (v) => setState(() => _selectedTahun = v!),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      setState(() => _isLoading = true);
                      final data = await _adminService
                          .generateAnnualRecap(_selectedTahun);
                      setState(() {
                        _recapData = data;
                        _isLoading = false;
                      });
                    },
                    icon: const Icon(Iconsax.magicpen, size: 18),
                    label: const Text("Generate"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                ],
              ),
            ),

            // DATA TABLE AREA
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _recapData == null
                      ? _buildPlaceholder("Pilih tahun dan tekan Generate")
                      : _recapData!.isEmpty
                          ? _buildPlaceholder("Tidak ada data rekap ditemukan.")
                          : SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                          color: Colors.grey.shade200)),
                                  child: DataTable(
                                    headingRowColor: MaterialStateProperty.all(
                                        AppColors.primary.withOpacity(0.05)),
                                    dataRowMinHeight: 50,
                                    dataRowMaxHeight: 60,
                                    columnSpacing: 30,
                                    columns: [
                                      _col("Lokasi"),
                                      _col("Peserta Baru"),
                                      _col("Peserta Lama"),
                                      _col("Lulus"),
                                      _col("Total Aktif"),
                                    ],
                                    rows: _recapData!
                                        .map((d) => DataRow(cells: [
                                              DataCell(Text(d.lokasi,
                                                  style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w600))),
                                              DataCell(Center(
                                                  child: Text(
                                                      "${d.pesertaBaru}",
                                                      style: GoogleFonts
                                                          .poppins()))),
                                              DataCell(Center(
                                                  child: Text(
                                                      "${d.pesertaLama}",
                                                      style: GoogleFonts
                                                          .poppins()))),
                                              DataCell(Center(
                                                  child: Text("${d.lulus}",
                                                      style:
                                                          GoogleFonts.poppins(
                                                              color: AppColors
                                                                  .error)))),
                                              DataCell(Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                    color: AppColors.primary
                                                        .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8)),
                                                child: Text(
                                                    "${d.jumlahKeseluruhan}",
                                                    style: GoogleFonts.poppins(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            AppColors.primary)),
                                              )),
                                            ]))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.document_text, size: 50, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text(msg, style: GoogleFonts.poppins(color: Colors.grey)),
        ],
      ),
    );
  }

  DataColumn _col(String label) => DataColumn(
      label: Text(label,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold, color: AppColors.textDark)));
}
