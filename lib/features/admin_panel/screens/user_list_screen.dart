// lib/features/admin_panel/screens/user_list_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

// Import Model, Service, Theme & Edit Screen
import '../../../core/models/user_model.dart';
import '../services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';
import 'edit_user_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- FUNGSI HAPUS USER ---
  Future<void> _confirmDelete(UserModel user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Iconsax.warning_2, color: AppColors.error),
            const SizedBox(width: 10),
            Text("Hapus Guru?",
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
            "Anda yakin ingin menghapus data '${user.nama}'? Tindakan ini tidak dapat dibatalkan.",
            style:
                GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("Batal",
                style: GoogleFonts.poppins(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text("Hapus",
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          )
        ],
      ),
    );

    if (confirm == true) {
      final msg = await _adminService.deleteUser(user.uid);
      if (mounted) {
        Navigator.pop(context); // Tutup BottomSheet
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.primary,
        ));
      }
    }
  }

  // --- MENAMPILKAN DETAIL (OVERVIEW) ---
  void _showUserDetail(UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Drag Handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10)),
              ),

              // Foto Profil Besar
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.background,
                  backgroundImage: user.photoUrl != null
                      ? CachedNetworkImageProvider(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null
                      ? Text(
                          user.nama.isNotEmpty
                              ? user.nama[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(user.nama,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark),
                  textAlign: TextAlign.center),
              Text(user.email,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppColors.textGrey),
                  textAlign: TextAlign.center),

              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: user.status == 'Aktif'
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: user.status == 'Aktif'
                          ? Colors.green.shade200
                          : Colors.red.shade200),
                ),
                child: Text(
                  user.status,
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: user.status == 'Aktif'
                          ? Colors.green.shade700
                          : Colors.red.shade700),
                ),
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Detail Info Grid
              _detailRow(Iconsax.user, "Username", user.username),
              _detailRow(Iconsax.location, "Lokasi", user.lokasiPondasi),
              _detailRow(Iconsax.map, "Provinsi", user.provinsi),
              _detailRow(Iconsax.user_tag, "Koordinator", user.koordinator),
              _detailRow(Iconsax.calendar_1, "Tahun Mulai", user.tahunDimulai),

              const SizedBox(height: 30),

              // Tombol Aksi
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(user),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Iconsax.trash),
                      label: const Text("Hapus"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context); // Tutup sheet
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EditUserScreen(user: user)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Iconsax.edit),
                      label: const Text("Edit Data"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.textGrey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textGrey)),
                Text(value.isEmpty ? '-' : value,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark)),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            title: Text("Data Guru",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold, color: AppColors.textDark)),
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            pinned: true,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: AppColors.textDark),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: "Cari nama guru...",
                    hintStyle: GoogleFonts.poppins(
                        color: Colors.grey.shade400, fontSize: 14),
                    prefixIcon: const Icon(Iconsax.search_normal,
                        color: AppColors.primary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                  ),
                ),
              ),
            ),
          ),
          StreamBuilder<List<UserModel>>(
            stream: _adminService.getGuruList(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                    child: Padding(
                        padding: EdgeInsets.all(50),
                        child: Center(child: CircularProgressIndicator())));
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                      child: Text("Belum ada data guru.",
                          style: GoogleFonts.poppins(color: Colors.grey))),
                );
              }

              final users = snapshot.data!;
              final filteredUsers = users
                  .where((u) => u.nama.toLowerCase().contains(_searchQuery))
                  .toList();

              if (filteredUsers.isEmpty) {
                return SliverToBoxAdapter(
                    child: Center(
                        child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Text("Tidak ditemukan",
                                style:
                                    GoogleFonts.poppins(color: Colors.grey)))));
              }

              return SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildUserItem(filteredUsers[index]),
                    childCount: filteredUsers.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUserItem(UserModel user) {
    final bool isActive = user.status == 'Aktif';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.background,
          backgroundImage: user.photoUrl != null
              ? CachedNetworkImageProvider(user.photoUrl!)
              : null,
          child: user.photoUrl == null
              ? Text(
                  user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.primary),
                )
              : null,
        ),
        title: Text(
          user.nama,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.textDark),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Icon(Iconsax.location, size: 14, color: AppColors.textGrey),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                user.lokasiPondasi,
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textGrey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing:
            Icon(Iconsax.arrow_right_3, size: 18, color: AppColors.textGrey),
        onTap: () => _showUserDetail(user), // <-- BUKA DETAIL
      ),
    );
  }
}
