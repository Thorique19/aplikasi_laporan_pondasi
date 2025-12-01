// lib/features/reports/screens/widgets/kegiatan_form_widget.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Dibutuhkan untuk FilteringTextInputFormatter
import 'package:image_picker/image_picker.dart';
import 'package:aplikasi_laporan/features/reports/services/report_service.dart';

// Model lokal KegiatanItem (tidak berubah)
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

  // Gunakan super parameter untuk key
  const KegiatanFormWidget({
    super.key, // <-- PERBAIKAN LINT KEY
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

  // State variables (biarkan non-final agar bisa diubah)
  String _selectedMinggu = 'minggu1';
  List<KegiatanItem> _kegiatanItems = [];
  bool _isLoading = false; // Akan dipakai di bottomSheet
  List<String> _gambarUrls = [];
  bool _isUploading = false;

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
    // Bersihkan state item kegiatan sebelumnya
    for (var item in _kegiatanItems) {
      item.dispose();
    }

    // Load data item kegiatan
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

    // Load data URL gambar
    // Pastikan widget.initialGambarData adalah Map<String, dynamic>
    final gambarDataPerMinggu = widget.initialGambarData[_selectedMinggu];
    if (gambarDataPerMinggu is List) {
      _gambarUrls =
          List<String>.from(gambarDataPerMinggu.map((url) => url.toString()));
    } else {
      _gambarUrls = []; // Default ke list kosong jika format salah
    }

    // Refresh UI
    setState(() {});
  }

  Future<void> _refreshGambarUrls() async {
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('laporan_bulanan')
          .doc(widget.documentId)
          .get();
      if (docSnapshot.exists && mounted) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        // Pastikan 'gambarKegiatan' ada dan bertipe Map
        final gambarDataKeseluruhan =
            data['gambarKegiatan'] is Map<String, dynamic>
                ? Map<String, dynamic>.from(data['gambarKegiatan'])
                : <String, dynamic>{}; // Default ke Map kosong
        // Pastikan data per minggu adalah List
        final urlsDynamic = gambarDataKeseluruhan[_selectedMinggu] ?? [];
        if (urlsDynamic is List) {
          setState(() {
            _gambarUrls =
                List<String>.from(urlsDynamic.map((url) => url.toString()));
          });
        } else {
          setState(() {
            _gambarUrls = []; // Default ke list kosong jika format salah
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
  }

  // Fungsi dialog konfirmasi hapus kegiatan
  Future<void> _showDeleteKegiatanConfirmationDialog(int index) async {
    final bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        // Gunakan nama context berbeda
        return AlertDialog(
          title: const Text('Hapus Kegiatan?'),
          content: const Text('Anda yakin ingin menghapus item kegiatan ini?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(false), // Kembalikan false
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(true), // Kembalikan true
            ),
          ],
        );
      },
    );
    if (confirmDelete == true && mounted) {
      setState(() {
        _kegiatanItems[index].dispose(); // Hapus controller dulu
        _kegiatanItems.removeAt(index); // Baru hapus item dari list
      });
    }
  }

  // Fungsi simpan kegiatan
  Future<void> _simpanKegiatan() async {
    setState(() => _isLoading = true);
    final dataToSave = _kegiatanItems
        .map((item) {
          final jenisKegiatan = item.jenis == _manualInputOption
              ? item.customJenisController.text.trim()
              : item.jenis;
          if (jenisKegiatan == null || jenisKegiatan.isEmpty) {
            return null;
          }
          return {
            'jenis': jenisKegiatan,
            'kelas': item.kelasController.text.trim(),
            'hadir': int.tryParse(item.hadirController.text) ?? 0,
          };
        })
        .where((item) => item != null)
        .toList();

    try {
      await widget.reportService.updateKegiatan(widget.documentId,
          _selectedMinggu, dataToSave.cast<Map<String, dynamic>>());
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

  // --- Logika Upload Gambar ---
  Future<void> _pilihDanUploadGambar(ImageSource source) async {
    final XFile? pickedFile = await widget.reportService.pilihGambar(source);

    if (pickedFile != null && mounted) {
      setState(() => _isUploading = true);
      try {
        final result = await widget.reportService.uploadGambarKegiatan(
          widget.documentId,
          _selectedMinggu,
          pickedFile,
        );
        await _refreshGambarUrls(); // Refresh daftar gambar setelah upload
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.green,
            content: Text(result),
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.red,
            content: Text(e.toString().replaceAll("Exception: ", "")),
          ));
        }
      } finally {
        if (mounted) {
          setState(() => _isUploading = false);
        }
      }
    }
  }

  void _showImageSourceActionSheet(BuildContext sheetContext) {
    showModalBottomSheet(
      context: sheetContext,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Galeri Foto'),
                  onTap: () {
                    Navigator.of(bc).pop(); // Tutup bottom sheet dulu
                    _pilihDanUploadGambar(ImageSource.gallery);
                  }),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.of(bc).pop(); // Tutup bottom sheet dulu
                  _pilihDanUploadGambar(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _hapusGambar(String url) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        // Ganti nama context
        return AlertDialog(
          title: const Text('Hapus Gambar?'),
          content: const Text('Anda yakin ingin menghapus gambar ini?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      setState(() => _isUploading = true);
      try {
        final result = await widget.reportService.hapusGambarKegiatan(
          widget.documentId,
          _selectedMinggu,
          url,
        );
        await _refreshGambarUrls(); // Refresh daftar gambar setelah hapus
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.green,
            content: Text(result),
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.red,
            content: Text(e.toString().replaceAll("Exception: ", "")),
          ));
        }
      } finally {
        if (mounted) {
          setState(() => _isUploading = false);
        }
      }
    }
  }
  // --- Akhir Logika Upload Gambar ---

  @override
  Widget build(BuildContext context) {
    // Context utama
    List<String> jenisKegiatanOptions = _kegiatanKelasMap.keys.toList()
      ..add(_manualInputOption);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Padding utama
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dropdown Pilih Minggu
            DropdownButtonFormField<String>(
              value: _selectedMinggu,
              decoration: const InputDecoration(
                  labelText: 'Pilih Minggu', border: OutlineInputBorder()),
              items: ['minggu1', 'minggu2', 'minggu3', 'minggu4', 'minggu5']
                  .map((minggu) => DropdownMenuItem(
                      value: minggu, child: Text(minggu.toUpperCase())))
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

            // Bagian Dokumentasi Foto
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "Dokumentasi Foto untuk $_selectedMinggu",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            _gambarUrls.isEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    alignment: Alignment.center,
                    child: Text("Belum ada foto untuk minggu ini.",
                        style: TextStyle(color: Colors.grey[600])))
                : Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: _gambarUrls.map((url) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.network(
                              url,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                    /* ... loading indicator ... */);
                              },
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(/* ... error icon ... */),
                            ),
                          ),
                          Positioned(
                            top: 4, // Jarak dari atas
                            right: 4, // Jarak dari kanan
                            child: Material(
                              // Bungkus dengan Material agar efek InkWell terlihat
                              color: Colors.black.withOpacity(
                                  0.6), // Warna background sedikit transparan
                              borderRadius: BorderRadius.circular(
                                  12), // Buat jadi lingkaran/oval
                              child: InkWell(
                                // Agar bisa diklik
                                onTap: () =>
                                    _hapusGambar(url), // Panggil fungsi hapus
                                borderRadius: BorderRadius.circular(
                                    12), // Samakan radiusnya
                                child: const Padding(
                                  padding: EdgeInsets.all(
                                      4.0), // Beri sedikit padding di dalam tombol
                                  child: Icon(
                                    Icons.close, // Ikon 'X'
                                    color: Colors.white, // Warna ikon putih
                                    size: 16, // Ukuran ikon kecil
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 16),
            _isUploading
                ? const Center(
                    child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator()))
                : OutlinedButton.icon(
                    onPressed: () => _showImageSourceActionSheet(
                        context), // Pakai context utama
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: const Text("Tambah Foto Kegiatan"),
                    style: OutlinedButton.styleFrom(/* ... */),
                  ),

            const SizedBox(height: 16),
            const Divider(),

            // Judul Input Kegiatan
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
              child: Text(
                "Input Data Kegiatan $_selectedMinggu",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),

            // Daftar Input Kegiatan
            _kegiatanItems.isEmpty
                ? Container(/* ... Kosong ... */)
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _kegiatanItems.length,
                    itemBuilder: (context, index) {
                      // Context itemBuilder
                      final item = _kegiatanItems[index];
                      bool isKelasManual = true;
                      List<String> kelasOptions = [];
                      if (item.jenis != null &&
                          item.jenis != _manualInputOption) {
                        if (_kegiatanKelasMap.containsKey(item.jenis) &&
                            _kegiatanKelasMap[item.jenis]!.isNotEmpty) {
                          isKelasManual = false;
                          kelasOptions = _kegiatanKelasMap[item.jenis]!;
                        }
                      }

                      // UI Card Item Kegiatan
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0), // Padding Card
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Dropdown Jenis Kegiatan
                              DropdownButtonFormField<String>(
                                value: item.jenis,
                                isExpanded: true,
                                decoration: InputDecoration(
                                    labelText: 'Jenis Kegiatan',
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.red),
                                      onPressed: () =>
                                          _showDeleteKegiatanConfirmationDialog(
                                              index), // Panggil fungsi hapus
                                    )),
                                items:
                                    jenisKegiatanOptions // Pakai variabel ini
                                        .map((kegiatan) => DropdownMenuItem(
                                            value: kegiatan,
                                            child: Text(kegiatan)))
                                        .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    item.jenis = value;
                                    item.kelasController.clear();
                                  });
                                },
                                validator: (value) => value == null
                                    ? 'Pilih jenis kegiatan'
                                    : null,
                              ),
                              // Input Jenis Lainnya
                              if (item.jenis == _manualInputOption)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 8.0), // Padding input
                                  child: TextFormField(
                                    controller: item.customJenisController,
                                    decoration: const InputDecoration(
                                        labelText:
                                            'Tulis Jenis Kegiatan (Lainnya)'),
                                  ),
                                ),
                              // Input Kelas (Dropdown atau Manual)
                              if (isKelasManual && item.jenis != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 8.0), // Padding input
                                  child: TextFormField(
                                    controller: item.kelasController,
                                    decoration: const InputDecoration(
                                        labelText: 'Kelas (Input Manual)'),
                                  ),
                                )
                              else if (!isKelasManual)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 8.0), // Padding input
                                  child: DropdownButtonFormField<String>(
                                    value: kelasOptions
                                            .contains(item.kelasController.text)
                                        ? item.kelasController.text
                                        : null,
                                    decoration: const InputDecoration(
                                        labelText: 'Pilih Kelas'),
                                    items: kelasOptions // Pakai variabel ini
                                        .map((kelas) => DropdownMenuItem(
                                            value: kelas, child: Text(kelas)))
                                        .toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        item.kelasController.text = value ?? '';
                                      });
                                    },
                                    validator: (value) =>
                                        (value == null || value.isEmpty)
                                            ? 'Pilih kelas'
                                            : null,
                                  ),
                                ),
                              // Input Jumlah Hadir
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 8.0), // Padding input
                                child: TextFormField(
                                  controller: item.hadirController,
                                  decoration: const InputDecoration(
                                      labelText: 'Jumlah Hadir'),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  validator: (value) =>
                                      (value == null || value.isEmpty)
                                          ? 'Masukkan jumlah'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 100), // Beri ruang ekstra di bawah
          ],
        ),
      ),
      // BottomSheet Tombol Simpan
      bottomSheet: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.all(16.0), // Padding BottomSheet
        child: _isLoading // Pakai _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton.icon(
                icon: const Icon(Icons.save_alt_outlined),
                label: const Text("Simpan Data Kegiatan"),
                onPressed: _kegiatanItems.isEmpty
                    ? null
                    : _simpanKegiatan, // Panggil _simpanKegiatan
                style: ElevatedButton.styleFrom(/* ... */),
              ),
      ),
      // FloatingActionButton Tambah Kegiatan
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahKegiatan, // Panggil _tambahKegiatan
        tooltip: "Tambah Kegiatan",
        child: const Icon(Icons.add),
      ),
    );
  }
}
