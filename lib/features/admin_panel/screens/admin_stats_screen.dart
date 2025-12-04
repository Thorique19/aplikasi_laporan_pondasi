// lib/features/admin_panel/screens/admin_stats_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';
import 'package:aplikasi_laporan/core/theme/app_colors.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final AdminService _adminService = AdminService();
  int _selectedTahun = DateTime.now().year;
  Map<int, int> _monthlyCounts = {};
  int _totalReports = 0;
  double _avgReports = 0.0;
  bool _isLoading = true;

  final List<int> _tahunOptions = [
    DateTime.now().year,
    DateTime.now().year - 1,
    DateTime.now().year - 2,
    DateTime.now().year + 1,
    DateTime.now().year + 2
  ];

  @override
  void initState() {
    super.initState();
    _fetchAndProcessData(_selectedTahun);
  }

  Future<void> _fetchAndProcessData(int tahun) async {
    setState(() => _isLoading = true);
    try {
      final reports = await _adminService.getReportsForYear(tahun);
      final counts = <int, int>{};
      for (int i = 1; i <= 12; i++) counts[i] = 0;

      for (var report in reports) {
        counts[report.bulan] = (counts[report.bulan] ?? 0) + 1;
      }

      int total = reports.length;
      double avg = total > 0 ? total / 12 : 0.0;

      if (mounted) {
        setState(() {
          _monthlyCounts = counts;
          _totalReports = total;
          _avgReports = avg;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching stats: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: canPop
          ? AppBar(
              title: Text("Statistik Data",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              backgroundColor: AppColors.background,
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textDark, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _fetchAndProcessData(_selectedTahun),
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- 1. HEADER & FILTER ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Analisis Laporan",
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark)),
                        Text("Performa pengumpulan data",
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppColors.textGrey)),
                      ],
                    ),
                    // Filter Tahun
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2))
                          ]),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _selectedTahun,
                          icon: const Icon(Iconsax.calendar_1,
                              size: 18, color: AppColors.primary),
                          items: _tahunOptions
                              .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text("$t",
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark))))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedTahun = val);
                              _fetchAndProcessData(val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 2. SUMMARY CARDS ---
            SliverToBoxAdapter(
              child: Container(
                height: 110,
                margin: const EdgeInsets.only(bottom: 20),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildSummaryCard(
                        "Total Laporan",
                        "$_totalReports",
                        Iconsax.document_text5,
                        AppColors.primary,
                        Colors.white),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                        "Rata-rata / Bulan",
                        _avgReports.toStringAsFixed(1),
                        Iconsax.chart_215,
                        Colors.white,
                        AppColors.textDark,
                        iconColor: AppColors.accent,
                        borderColor: Colors.grey.shade200),
                  ],
                ),
              ),
            ),

            // --- 3. CHART SECTION ---
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Grafik Bulanan",
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark)),
                    const SizedBox(height: 20),
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: (_monthlyCounts.values.isEmpty
                                        ? 5
                                        : _monthlyCounts.values.reduce(
                                                (a, b) => a > b ? a : b) +
                                            2)
                                    .toDouble(),
                                barTouchData: BarTouchData(
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (group) =>
                                        AppColors.textDark,
                                    getTooltipItem:
                                        (group, groupIndex, rod, rodIndex) {
                                      return BarTooltipItem(
                                        '${rod.toY.round()}',
                                        GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  rightTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      getTitlesWidget: (value, meta) {
                                        if (value % 1 != 0)
                                          return const SizedBox();
                                        return Text(
                                          value.toInt().toString(),
                                          style: GoogleFonts.poppins(
                                              color: AppColors.textGrey,
                                              fontSize: 10),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget:
                                          (double value, TitleMeta meta) {
                                        const style = TextStyle(
                                          color: AppColors.textGrey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        );
                                        String text;
                                        switch (value.toInt()) {
                                          case 1:
                                            text = 'Jan';
                                            break;
                                          case 3:
                                            text = 'Mar';
                                            break;
                                          case 5:
                                            text = 'Mei';
                                            break;
                                          case 7:
                                            text = 'Jul';
                                            break;
                                          case 9:
                                            text = 'Sep';
                                            break;
                                          case 11:
                                            text = 'Nov';
                                            break;
                                          default:
                                            text = '';
                                        }
                                        // PERBAIKAN DI SINI: Hapus axisSide, ganti dengan meta
                                        return SideTitleWidget(
                                          meta: meta, // Gunakan parameter meta
                                          space: 4,
                                          child: Text(text, style: style),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 2,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: Colors.grey.shade100,
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                barGroups: _monthlyCounts.entries.map((e) {
                                  return BarChartGroupData(
                                    x: e.key,
                                    barRods: [
                                      BarChartRodData(
                                        toY: e.value.toDouble(),
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            AppColors.primaryLight
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                        width: 12,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(6)),
                                        backDrawRodData:
                                            BackgroundBarChartRodData(
                                          show: true,
                                          toY: (_monthlyCounts.values.isEmpty
                                                  ? 5
                                                  : _monthlyCounts.values
                                                          .reduce((a, b) =>
                                                              a > b ? a : b) +
                                                      2)
                                              .toDouble(),
                                          color: AppColors.background,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 4. LIST DETAIL HEADER ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 10),
                child: Text("Rincian Bulanan",
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
              ),
            ),

            // --- 5. LIST DETAIL ITEM ---
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final monthIndex = index + 1;
                  if (monthIndex > 12) return null;

                  final count = _monthlyCounts[monthIndex] ?? 0;
                  final percentage =
                      _totalReports > 0 ? count / _totalReports : 0.0;
                  final safePercentage = percentage > 1.0 ? 1.0 : percentage;

                  const months = [
                    '',
                    'Januari',
                    'Februari',
                    'Maret',
                    'April',
                    'Mei',
                    'Juni',
                    'Juli',
                    'Agustus',
                    'September',
                    'Oktober',
                    'November',
                    'Desember'
                  ];

                  return Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 6,
                              offset: const Offset(0, 2))
                        ]),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                  color: count > 0
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                DateFormat('MMM')
                                    .format(DateTime(2000, monthIndex)),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: count > 0
                                        ? AppColors.primary
                                        : Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                months[monthIndex],
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textDark),
                              ),
                            ),
                            Text(
                              "$count Laporan",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: count > 0
                                      ? AppColors.textDark
                                      : Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: safePercentage,
                            backgroundColor: Colors.grey.shade100,
                            color: AppColors.accent,
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                childCount: 12,
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 50)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
      String label, String value, IconData icon, Color bgColor, Color textColor,
      {Color? iconColor, Color? borderColor}) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: borderColor != null ? Border.all(color: borderColor) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor ?? textColor, size: 20),
              if (label.contains("Total"))
                Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                        color: AppColors.accent, shape: BoxShape.circle))
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      height: 1.0)),
              const SizedBox(height: 4),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: textColor.withOpacity(0.8))),
            ],
          )
        ],
      ),
    ).animate().fadeIn().scale();
  }
}
