// lib/features/admin_panel/screens/registration_request_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

// Import Model, Service, & Theme
import '../../../core/models/request_model.dart';
import '../services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class RegistrationRequestScreen extends StatefulWidget {
  const RegistrationRequestScreen({super.key});

  @override
  State<RegistrationRequestScreen> createState() =>
      _RegistrationRequestScreenState();
}

class _RegistrationRequestScreenState extends State<RegistrationRequestScreen> {
  final AdminService _adminService = AdminService();
  String _loadingRequestId = ''; // Untuk melacak item mana yang sedang diproses

  Future<void> _processRequest(RequestModel request) async {
    setState(() => _loadingRequestId = request.id);

    // Panggil fungsi approve di service
    final result = await _adminService.approveRegistration(request);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result, style: GoogleFonts.poppins()),
      backgroundColor: result.toLowerCase().contains('berhasil')
          ? AppColors.primary
          : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));

    setState(() => _loadingRequestId = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- 1. APP BAR ---
          SliverAppBar(
            title: Text("Pendaftaran",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold, color: AppColors.textDark)),
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            floating: true,
            pinned: true,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: AppColors.textDark),
          ),

          // --- 2. LIST REQUEST ---
          StreamBuilder<List<RequestModel>>(
            stream: _adminService.getRegistrationRequests(),
            builder: (context, snapshot) {
              // Loading
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                    child: Padding(
                        padding: EdgeInsets.all(50),
                        child: Center(child: CircularProgressIndicator())));
              }

              // Kosong
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.user_tick,
                            size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text("Tidak ada pendaftaran baru.",
                            style: GoogleFonts.poppins(color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              }

              final requests = snapshot.data!;

              // List Item
              return SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildRequestCard(requests[index]),
                    childCount: requests.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(RequestModel request) {
    final bool isProcessing = _loadingRequestId == request.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          // Header Card (Nama & Badge Baru)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Iconsax.user_add, color: AppColors.accent),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.nama,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textDark)),
                      Text(request.email,
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: AppColors.textGrey)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text("Baru",
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                )
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // Detail Info
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _infoRow(Iconsax.location, "Lokasi", request.lokasiPondasi),
                const SizedBox(height: 12),
                _infoRow(Iconsax.map, "Provinsi", request.provinsi),
                const SizedBox(height: 12),
                _infoRow(Iconsax.user_tag, "Koordinator", request.koordinator),
                const SizedBox(height: 12),
                _infoRow(Iconsax.calendar_1, "Mulai", request.tahunDimulai),
              ],
            ),
          ),

          // Tombol Aksi
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing ? null : () => _processRequest(request),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text("Setujui & Buat Akun",
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textGrey),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: Text(label,
              style:
                  GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey)),
        ),
        Expanded(
          child: Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark),
              textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
