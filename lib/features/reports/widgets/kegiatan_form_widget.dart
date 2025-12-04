// lib/features/reports/widgets/kegiatan_form_widget.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Pastikan import ini

// Import Tema Global
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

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
  final Map<String, dynamic> initialGambarData;
  final ReportService reportService;

  const KegiatanFormWidget({
    super.key,
    required this.documentId,
    required this.initialData,
    required this.reportService,
    required this.initialGambarData,
  });

  @override
  State<KegiatanFormWidget> createState() => _KegiatanFormWidgetState();
}

class _KegiatanFormWidgetState extends State<KegiatanFormWidget> {
  final String _manualInputOption = 'Lainnya';
  final Map<String, List<String>> _kegiatanKelasMap = {
    'PAUD': ['Pra TK', 'A', 'B'],
    'Bimbel': [],
    'Komputer': ['A', 'B', 'C'],
    'Musik': [],
    'Tari': [],
    'Keterampilan': [],
  };

  String _selectedMinggu = 'minggu1';
  List<KegiatanItem> _kegiatanItems = [];
  bool _isLoading = false;
  List<String> _gambarUrls = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadDataForSelectedWeek();
  }

  @override
  void didUpdateWidget(covariant KegiatanFormWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData[_selectedMinggu] !=
            widget.initialData[_selectedMinggu] ||
        oldWidget.initialGambarData[_selectedMinggu] !=
            widget.initialGambarData[_selectedMinggu]) {
      _loadDataForSelectedWeek();
    }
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

    List<dynamic> dataKegiatan = widget.initialData[_selectedMinggu] ?? [];
    _kegiatanItems = List<KegiatanItem>.from(dataKegiatan.map((itemData) {
      String jenis = itemData['jenis']?.toString() ?? '';
      bool isCustomJenis =
          !_kegiatanKelasMap.containsKey(jenis) && jenis.isNotEmpty;
      return KegiatanItem(
        jenis:
            isCustomJenis ? _manualInputOption : (jenis.isEmpty ? null : jenis),
        customJenisController:
            TextEditingController(text: isCustomJenis ? jenis : ''),
        kelasController:
            TextEditingController(text: itemData['kelas']?.toString() ?? ''),
        hadirController:
            TextEditingController(text: itemData['hadir']?.toString() ?? '0'),
      );
    }));

    final gambarDataPerMinggu = widget.initialGambarData[_selectedMinggu];
    if (gambarDataPerMinggu is List) {
      _gambarUrls =
          List<String>.from(gambarDataPerMinggu.map((url) => url.toString()));
    } else {
      _gambarUrls = [];
    }

    if (mounted) setState(() {});
  }

  Future<void> _refreshGambarUrls() async {
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('laporan_bulanan')
          .doc(widget.documentId)
          .get();
      if (docSnapshot.exists && mounted) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        final gambarData =
            Map<String, dynamic>.from(data['gambarKegiatan'] ?? {});
        final urlsDynamic = gambarData[_selectedMinggu] ?? [];
        if (urlsDynamic is List) {
          setState(() {
            _gambarUrls =
                List<String>.from(urlsDynamic.map((url) => url.toString()));
          });
        }
      }
    } catch (e) {
      print("Error refresh gambar: $e");
    }
  }

  void _tambahKegiatan() {
    setState(() {
      _kegiatanItems.add(KegiatanItem(
        customJenisController: TextEditingController(),
        kelasController: TextEditingController(),
        hadirController: TextEditingController(text: '0'),
      ));
    });

    // Notifikasi Berhasil Tambah
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green[300],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        content: Row(children: [
          const Icon(Icons.add_circle_outline, color: Colors.white),
          const SizedBox(width: 10),
          Text("Item kegiatan ditambahkan", style: GoogleFonts.poppins())
        ]),
      ),
    );
  }

  Future<void> _showDeleteKegiatanConfirmationDialog(int index) async {
    final bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Hapus Kegiatan?',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          content: const Text('Anda yakin ingin menghapus item kegiatan ini?'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white),
              child: const Text('Hapus'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );
    if (confirmDelete == true && mounted) {
      setState(() {
        _kegiatanItems[index].dispose();
        _kegiatanItems.removeAt(index);
      });
      // Notifikasi Berhasil Hapus
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.textDark,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
          content: Row(children: [
            const Icon(Icons.delete_outline, color: Colors.white),
            const SizedBox(width: 10),
            Text("Kegiatan berhasil dihapus", style: GoogleFonts.poppins())
          ]),
        ),
      );
    }
  }

  Future<void> _simpanKegiatan() async {
    if (_kegiatanItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: AppColors.accent,
            behavior: SnackBarBehavior.floating,
            content: Row(children: [
              const Icon(Icons.info_outline, color: AppColors.textDark),
              const SizedBox(width: 10),
              Text("Tidak ada kegiatan untuk disimpan.",
                  style: GoogleFonts.poppins(color: AppColors.textDark))
            ])),
      );
      return;
    }

    setState(() => _isLoading = true);
    final dataToSave = [];

    for (var item in _kegiatanItems) {
      String? jenisFinal = item.jenis;
      if (item.jenis == _manualInputOption) {
        jenisFinal = item.customJenisController.text.trim();
      }
      if (jenisFinal != null && jenisFinal.isNotEmpty) {
        dataToSave.add({
          'jenis': jenisFinal,
          'kelas': item.kelasController.text.trim(),
          'hadir': int.tryParse(item.hadirController.text) ?? 0,
        });
      }
    }

    try {
      await widget.reportService.updateKegiatan(widget.documentId,
          _selectedMinggu, dataToSave.cast<Map<String, dynamic>>());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Row(children: [
              const Icon(Icons.check_circle_outline_rounded,
                  color: Colors.white),
              const SizedBox(width: 10),
              Text("Data kegiatan berhasil disimpan!",
                  style: GoogleFonts.poppins())
            ]),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            content: Row(children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                  child:
                      Text("Gagal menyimpan: $e", style: GoogleFonts.poppins()))
            ]),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- LOGIKA UPLOAD GAMBAR ---
  Future<void> _pilihDanUploadGambar(ImageSource source) async {
    final XFile? pickedFile = await widget.reportService.pilihGambar(source);
    if (pickedFile != null && mounted) {
      setState(() => _isUploading = true);
      try {
        await widget.reportService.uploadGambarKegiatan(
            widget.documentId, _selectedMinggu, pickedFile);
        await _refreshGambarUrls();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: AppColors.primary,
              content: Text("Gambar diupload")));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: AppColors.error,
              content: Text("Gagal upload: $e")));
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  void _showImageSourceActionSheet(BuildContext sheetContext) {
    showModalBottomSheet(
      context: sheetContext,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Pilih Sumber Foto",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSourceOption(Icons.photo_library, "Galeri", () {
                      Navigator.pop(bc);
                      _pilihDanUploadGambar(ImageSource.gallery);
                    }),
                    _buildSourceOption(Icons.camera_alt, "Kamera", () {
                      Navigator.pop(bc);
                      _pilihDanUploadGambar(ImageSource.camera);
                    }),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSourceOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.2),
                shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins()),
        ],
      ),
    );
  }

  Future<void> _hapusGambar(String url) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Gambar?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: const Text('Gambar ini akan dihapus permanen.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.pop(context, false)),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white),
              child: const Text('Hapus'),
              onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => _isUploading = true);
      try {
        await widget.reportService
            .hapusGambarKegiatan(widget.documentId, _selectedMinggu, url);
        await _refreshGambarUrls();
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: AppColors.primary,
              content: Text("Gambar dihapus")));
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: AppColors.error, content: Text("Gagal hapus")));
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> jenisKegiatanOptions = _kegiatanKelasMap.keys.toList()
      ..add(_manualInputOption);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // 1. KONTEN SCROLLABLE
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedMinggu,
                    decoration: const InputDecoration(
                        labelText: 'Pilih Minggu',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_view_week)),
                    items: [
                      'minggu1',
                      'minggu2',
                      'minggu3',
                      'minggu4',
                      'minggu5'
                    ]
                        .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.toUpperCase(),
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600))))
                        .toList(),
                    onChanged: (value) {
                      if (value != null && value != _selectedMinggu) {
                        setState(() {
                          _selectedMinggu = value;
                          _loadDataForSelectedWeek();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Divider(),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text("Dokumentasi Foto untuk $_selectedMinggu",
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),

                  _buildPhotoSection(),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Data Kegiatan",
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark)),
                      if (_kegiatanItems.isNotEmpty)
                        Text("${_kegiatanItems.length} Item",
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _kegiatanItems.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _kegiatanItems.length,
                          itemBuilder: (context, index) {
                            return _buildActivityCard(
                                index, jenisKegiatanOptions);
                          },
                        ),

                  // --- TOMBOL TAMBAH (DIPINDAH KE SINI) ---
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: _tambahKegiatan,
                      icon: const Icon(Icons.add_circle_rounded,
                          color: AppColors.primary),
                      label: Text("Tambah Kegiatan Lain",
                          style: GoogleFonts.poppins(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600)),
                      style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 24),
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                    ),
                  ),

                  const SizedBox(
                      height:
                          80), // Spacer bawah agar tidak tertutup tombol simpan
                ],
              ),
            ),
          ),

          // 2. TOMBOL SIMPAN (STICKY BOTTOM)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _isLoading
                    ? const SizedBox(
                        height: 50,
                        child: Center(child: CircularProgressIndicator()))
                    : ElevatedButton.icon(
                        icon:
                            const Icon(Icons.save_rounded, color: Colors.white),
                        label: const Text("Simpan Data Kegiatan"),
                        onPressed:
                            _kegiatanItems.isEmpty ? null : _simpanKegiatan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade500,
                          minimumSize: const Size(double.infinity, 50),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),

      // FAB DIHAPUS SESUAI PERMINTAAN
    );
  }

  Widget _buildPhotoSection() {
    if (_isUploading) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300)),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_gambarUrls.isEmpty) {
      return GestureDetector(
        onTap: () => _showImageSourceActionSheet(context),
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppColors.primaryLight.withOpacity(0.5),
                style: BorderStyle.solid),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_rounded,
                  color: AppColors.primary, size: 32),
              const SizedBox(height: 8),
              Text("Tambah Foto",
                  style: GoogleFonts.poppins(
                      color: AppColors.primary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _gambarUrls.map((url) => _buildPhotoItem(url)).toList(),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _showImageSourceActionSheet(context),
          icon: const Icon(Icons.add_photo_alternate, size: 18),
          label: const Text("Tambah Lagi"),
          style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20))),
        )
      ],
    );
  }

  Widget _buildPhotoItem(String url) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: url,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            placeholder: (ctx, url) => Container(
                width: 100,
                height: 100,
                color: Colors.grey[200],
                child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2))),
            errorWidget: (ctx, err, stack) => Container(
                width: 100,
                height: 100,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, color: Colors.grey)),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => _hapusGambar(url),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                  color: Colors.black54, shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(int index, List<String> jenisOptions) {
    final item = _kegiatanItems[index];
    bool isKelasManual = true;
    List<String> kelasOptions = [];
    if (item.jenis != null && item.jenis != _manualInputOption) {
      if (_kegiatanKelasMap.containsKey(item.jenis) &&
          _kegiatanKelasMap[item.jenis]!.isNotEmpty) {
        isKelasManual = false;
        kelasOptions = _kegiatanKelasMap[item.jenis]!;
      }
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Kegiatan #${index + 1}",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold, color: AppColors.primary)),
                InkWell(
                  onTap: () => _showDeleteKegiatanConfirmationDialog(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(Icons.delete_outline_rounded,
                        color: AppColors.error, size: 20),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            DropdownButtonFormField<String>(
              value: item.jenis,
              decoration: const InputDecoration(
                  labelText: 'Jenis Kegiatan',
                  prefixIcon: Icon(Icons.category_outlined)),
              items: jenisOptions
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  item.jenis = val;
                  item.kelasController.clear();
                });
              },
            ),
            if (item.jenis == _manualInputOption) ...[
              const SizedBox(height: 12),
              TextFormField(
                  controller: item.customJenisController,
                  decoration: const InputDecoration(
                      labelText: 'Tulis Jenis Kegiatan',
                      prefixIcon: Icon(Icons.edit_note))),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: !isKelasManual
                      ? DropdownButtonFormField<String>(
                          value:
                              kelasOptions.contains(item.kelasController.text)
                                  ? item.kelasController.text
                                  : null,
                          decoration: const InputDecoration(
                              labelText: 'Kelas',
                              prefixIcon: Icon(Icons.class_outlined)),
                          items: kelasOptions
                              .map((k) =>
                                  DropdownMenuItem(value: k, child: Text(k)))
                              .toList(),
                          onChanged: (val) => setState(
                              () => item.kelasController.text = val ?? ''),
                        )
                      : TextFormField(
                          controller: item.kelasController,
                          decoration: const InputDecoration(
                              labelText: 'Kelas',
                              prefixIcon: Icon(Icons.class_outlined))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: item.hadirController,
                    decoration: const InputDecoration(
                        labelText: 'Hadir',
                        prefixIcon: Icon(Icons.people_alt_outlined)),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(30),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.assignment_add, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("Belum ada kegiatan minggu ini",
              style: GoogleFonts.poppins(color: Colors.grey.shade500)),
          Text("Tekan + untuk menambah",
              style: GoogleFonts.poppins(
                  color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }
}
