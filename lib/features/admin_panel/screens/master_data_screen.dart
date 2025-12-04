import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({super.key});

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminService _adminService = AdminService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final bool showAppBar = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              title: Text("Master Data",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: AppColors.textDark),
            )
          : null,
      body: Column(
        children: [
          // Custom Tab Bar Container
          Container(
            margin: const EdgeInsets.all(20),
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(25),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textGrey,
              dividerColor: Colors.transparent,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: "Lokasi Pondasi"),
                Tab(text: "Koordinator"),
              ],
            ),
          ),

          // Content View
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListView('lokasi', 'Nama Lokasi Baru'),
                _buildListView('koordinator', 'Nama Koordinator Baru'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(String docId, String hint) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<List<String>>(
        stream: _adminService.getMasterDataList(docId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.data, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  Text("Data masih kosong.",
                      style: GoogleFonts.poppins(color: Colors.grey)),
                ],
              ),
            );
          }

          final items = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
                20, 0, 20, 100), // Padding bawah untuk FAB
            itemCount: items.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 5,
                          offset: const Offset(0, 2))
                    ]),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8)),
                    child: Icon(
                        docId == 'lokasi' ? Iconsax.location : Iconsax.user,
                        size: 20,
                        color: AppColors.textGrey),
                  ),
                  title: Text(items[index],
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  trailing: IconButton(
                    icon: const Icon(Iconsax.trash,
                        color: AppColors.error, size: 20),
                    onPressed: () => _confirmDelete(docId, items[index]),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(docId, hint),
        backgroundColor: AppColors.primary,
        child:
            const Icon(Iconsax.add, color: Colors.white), // Ikon tambah putih
      ),
    );
  }

  Future<void> _confirmDelete(String docId, String item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Hapus Data?",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("'$item' akan dihapus permanen.",
            style: GoogleFonts.poppins()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          )
        ],
      ),
    );
    if (confirm == true) {
      _adminService.removeMasterDataItem(docId, item);
    }
  }

  void _showAddDialog(String docId, String hint) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Iconsax.add_circle, color: AppColors.primary),
            const SizedBox(width: 10),
            Text("Tambah Data",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: TextField(
          controller: controller,
          style: GoogleFonts.poppins(),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal",
                  style: GoogleFonts.poppins(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _adminService.addMasterDataItem(docId, controller.text.trim());
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Text("Simpan",
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
