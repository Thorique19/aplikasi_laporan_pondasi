// lib/features/admin_panel/screens/admin_stats_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:aplikasi_laporan/features/admin_panel/services/admin_service.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({Key? key}) : super(key: key);

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final AdminService _adminService = AdminService();

  int _selectedTahun = DateTime.now().year;
  Map<int, int> _monthlyCounts = {};
  bool _isLoading = true;

  final List<int> _tahunOptions = [
    DateTime.now().year,
    DateTime.now().year - 1,
    DateTime.now().year - 2,
  ];

  @override
  void initState() {
    super.initState();
    _fetchAndProcessData(_selectedTahun);
  }

  Future<void> _fetchAndProcessData(int tahun) async {
    setState(() => _isLoading = true);

    final reports = await _adminService.getReportsForYear(tahun);

    final counts = <int, int>{};
    for (int i = 1; i <= 12; i++) {
      counts[i] = 0;
    }
    for (var report in reports) {
      counts[report.bulan] = (counts[report.bulan] ?? 0) + 1;
    }

    if (mounted) {
      setState(() {
        _monthlyCounts = counts;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          DropdownButtonFormField<int>(
            value: _selectedTahun,
            decoration: const InputDecoration(
                labelText: 'Pilih Tahun Rekap', border: OutlineInputBorder()),
            items: _tahunOptions
                .map((t) =>
                    DropdownMenuItem(value: t, child: Text(t.toString())))
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedTahun = val);
                _fetchAndProcessData(val);
              }
            },
          ),
          const SizedBox(height: 24),
          Text("Grafik Laporan per Bulan",
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 24, 24, 12),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : BarChart(
                        BarChartData(
                          // --- BAGIAN YANG DISEDERHANAKAN ---
                          barTouchData: BarTouchData(
                              touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              String month;
                              switch (group.x.toInt()) {
                                case 1:
                                  month = 'Januari';
                                  break;
                                case 2:
                                  month = 'Februari';
                                  break;
                                case 3:
                                  month = 'Maret';
                                  break;
                                case 4:
                                  month = 'April';
                                  break;
                                case 5:
                                  month = 'Mei';
                                  break;
                                case 6:
                                  month = 'Juni';
                                  break;
                                case 7:
                                  month = 'Juli';
                                  break;
                                case 8:
                                  month = 'Agustus';
                                  break;
                                case 9:
                                  month = 'September';
                                  break;
                                case 10:
                                  month = 'Oktober';
                                  break;
                                case 11:
                                  month = 'November';
                                  break;
                                case 12:
                                  month = 'Desember';
                                  break;
                                default:
                                  throw Error();
                              }
                              return BarTooltipItem(
                                '$month\n',
                                const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: (rod.toY).toInt().toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              );
                            },
                          )),
                          // --- AKHIR BAGIAN YANG DISEDERHANAKAN ---
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (_monthlyCounts.values.isEmpty
                                  ? 2
                                  : _monthlyCounts.values
                                          .reduce((a, b) => a > b ? a : b) +
                                      2)
                              .toDouble(),
                          barGroups: _monthlyCounts.entries.map((entry) {
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                    toY: entry.value.toDouble(),
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.deepPurple.shade400,
                                        Colors.deepPurple.shade700,
                                      ],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                    width: 16,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(4),
                                      topRight: Radius.circular(4),
                                    )),
                              ],
                            );
                          }).toList(),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 32,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      if (value == 0 || value % 1 != 0) {
                                        return const SizedBox();
                                      }
                                      return Text(value.toInt().toString(),
                                          style: const TextStyle(fontSize: 10));
                                    })),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const style = TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold);
                                  String text;
                                  switch (value.toInt()) {
                                    case 1:
                                      text = 'JAN';
                                      break;
                                    case 2:
                                      text = 'FEB';
                                      break;
                                    case 3:
                                      text = 'MAR';
                                      break;
                                    case 4:
                                      text = 'APR';
                                      break;
                                    case 5:
                                      text = 'MEI';
                                      break;
                                    case 6:
                                      text = 'JUN';
                                      break;
                                    case 7:
                                      text = 'JUL';
                                      break;
                                    case 8:
                                      text = 'AGS';
                                      break;
                                    case 9:
                                      text = 'SEP';
                                      break;
                                    case 10:
                                      text = 'OKT';
                                      break;
                                    case 11:
                                      text = 'NOV';
                                      break;
                                    case 12:
                                      text = 'DES';
                                      break;
                                    default:
                                      text = '';
                                      break;
                                  }
                                  return SideTitleWidget(
                                    meta: meta,
                                    child: Text(text, style: style),
                                  );
                                },
                                reservedSize: 28,
                              ),
                            ),
                          ),
                          gridData: const FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 1),
                          borderData: FlBorderData(show: false),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          Text("Rekapan Data Tahun $_selectedTahun",
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            child: DataTable(
              columns: const [
                DataColumn(
                    label: Text('Bulan',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Jumlah Laporan',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    numeric: true),
              ],
              rows: _monthlyCounts.entries.map((entry) {
                const bulanMap = [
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
                return DataRow(cells: [
                  DataCell(Text(bulanMap[entry.key])),
                  DataCell(Text(entry.value.toString())),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
