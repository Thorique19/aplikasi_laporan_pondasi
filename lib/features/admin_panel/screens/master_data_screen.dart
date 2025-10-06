// lib/features/admin_panel/screens/master_data_screen.dart
import 'package:flutter/material.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({Key? key}) : super(key: key);

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminService _adminService =
      AdminService(); // <-- Service diinisialisasi di sini

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pindahkan AppBar ke dalam Scaffold utama agar lebih konsisten
      appBar: AppBar(
        // Jangan gunakan AppBar di dalam Scaffold anak dari _buildMasterDataList
        title: Text("Master Data"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Lokasi", icon: Icon(Icons.location_city)),
            Tab(text: "Koordinator", icon: Icon(Icons.person_pin)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMasterDataView(context, 'lokasi', 'Lokasi Baru'),
          _buildMasterDataView(context, 'koordinator', 'Koordinator Baru'),
        ],
      ),
    );
  }

  // Widget ini hanya untuk menampilkan list dan tombol
  Widget _buildMasterDataView(
      BuildContext context, String docId, String dialogTitle) {
    final TextEditingController _textController = TextEditingController();

    void _showAddItemDialog() {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Tambah $dialogTitle"),
            content: TextField(
              controller: _textController,
              decoration:
                  InputDecoration(hintText: "Masukkan nama $dialogTitle"),
              autofocus: true,
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal")),
              ElevatedButton(
                onPressed: () async {
                  if (_textController.text.isNotEmpty) {
                    // Panggil fungsi dari _adminService
                    await _adminService.addMasterDataItem(
                        docId, _textController.text.trim());
                    _textController.clear();
                    Navigator.pop(context);
                  }
                },
                child: const Text("Simpan"),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      body: StreamBuilder<List<String>>(
        // Panggil fungsi dari _adminService
        stream: _adminService.getMasterDataList(docId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child: Text("Tidak ada data. Tekan '+' untuk menambah."));
          }
          final items = snapshot.data!;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    // Panggil fungsi dari _adminService
                    await _adminService.removeMasterDataItem(docId, item);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: const Icon(Icons.add),
        tooltip: 'Tambah $dialogTitle',
      ),
    );
  }
}
