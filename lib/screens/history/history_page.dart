import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

const Color iosBg = Color(0xFFF2F2F7);
const Color iosGreen = Color(0xFF006D2C);
const Color iosDark = Color(0xFF1C1C1E);
const Color iosGrey = Color(0xFF8E8E93);

class HistoryPage extends StatefulWidget {
  final VoidCallback? onBack;

  const HistoryPage({super.key, this.onBack});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String selectedFilter = "1 Hari";

  double _getStartTimeThreshold() {
    DateTime now = DateTime.now();
    if (selectedFilter == "1 Hari")
      return now
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch
          .toDouble();
    if (selectedFilter == "7 Hari")
      return now
          .subtract(const Duration(days: 7))
          .millisecondsSinceEpoch
          .toDouble();
    if (selectedFilter == "1 Bulan")
      return now
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch
          .toDouble();
    return 0;
  }

  List<FlSpot> _getSpots(Map<dynamic, dynamic> data, String field) {
    double threshold = _getStartTimeThreshold();

    // 1. Filter berdasarkan rentang waktu yang dipilih dan urutkan
    List<MapEntry<dynamic, dynamic>> filteredEntries =
        data.entries
            .where((e) => (e.value['timestamp'] ?? 0) >= threshold)
            .toList()
          ..sort(
            (a, b) => a.value['timestamp'].compareTo(b.value['timestamp']),
          );

    List<FlSpot> spots = [];

    // 2. SAMPLING: Ambil data tiap kelipatan 10
    // Kita gunakan perulangan 'for' dengan increment 'i += 10'
    for (int i = 0; i < filteredEntries.length; i += 10) {
      double yValue = (filteredEntries[i].value[field] ?? 0.0).toDouble();

      // xValue menggunakan 'i' agar jarak antar titik di grafik tetap proporsional
      spots.add(FlSpot(i.toDouble(), yValue));
    }

    // 3. Opsional: Pastikan data paling terakhir (terbaru) selalu masuk
    // agar grafik tidak ketinggalan data real-time
    if (filteredEntries.isNotEmpty && (filteredEntries.length - 1) % 10 != 0) {
      spots.add(
        FlSpot(
          (filteredEntries.length - 1).toDouble(),
          (filteredEntries.last.value[field] ?? 0.0).toDouble(),
        ),
      );
    }

    return spots;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: iosBg,
      appBar: AppBar(
        backgroundColor: iosBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: iosGreen, size: 20),
          onPressed: () {
            if (widget.onBack != null) {
              // Jika ada fungsi onBack (dari MainPage), jalankan itu
              widget.onBack!();
            } else if (Navigator.canPop(context)) {
              // Jika dibuka lewat Navigator.push, lakukan pop biasa
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          "History",
          style: TextStyle(
            color: iosDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref()
            .child('sensor_history')
            .orderByChild('timestamp')
            .startAt(_getStartTimeThreshold())
            .onValue,
        builder: (context, snapshot) {
          List<FlSpot> phSpots = [];
          List<FlSpot> ecSpots = [];

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
            phSpots = _getSpots(data, 'ph');
            ecSpots = _getSpots(data, 'ec');
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildAppleFilter(),
                const SizedBox(height: 24),
                Expanded(child: _buildIosCard("pH Level", phSpots, "pH")),
                const SizedBox(height: 20),
                Expanded(
                  child: _buildIosCard(
                    "Electrical Conductivity",
                    ecSpots,
                    "ppm",
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppleFilter() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFE3E3E8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: ["1 Hari", "7 Hari", "1 Bulan"].map((e) {
          bool isSel = selectedFilter == e;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedFilter = e),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSel ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSel
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    e,
                    style: TextStyle(
                      color: isSel ? iosDark : iosGrey,
                      fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildIosCard(String title, List<FlSpot> spots, String unit) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: iosGrey,
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: iosGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    // 🔥 Ubah warna kotak jadi putih dengan bayangan lembut
                    getTooltipColor: (touchedSpot) =>
                        Colors.white.withOpacity(0.9),
                    tooltipBorderRadius: BorderRadius.circular(12),
                    tooltipPadding: const EdgeInsets.all(8),
                    tooltipMargin: 10,
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        return LineTooltipItem(
                          // 🔥 Ubah warna teks jadi gelap
                          barSpot.y.toStringAsFixed(2),
                          const TextStyle(
                            color: iosDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        );
                      }).toList();
                    },
                  ),
                  // Menghilangkan garis vertikal yang muncul saat ditekan
                  getTouchedSpotIndicator:
                      (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((index) {
                          return TouchedSpotIndicatorData(
                            const FlLine(
                              color: Colors.transparent,
                            ), // garis jadi transparan
                            FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) =>
                                  FlDotCirclePainter(
                                    radius: 6,
                                    color: iosGreen,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  ),
                            ),
                          );
                        }).toList();
                      },
                ),
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.4,
                    color: iosGreen,
                    barWidth: 3.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          iosGreen.withOpacity(0.2),
                          iosGreen.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // --- BAGIAN STATISTIK ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("MIN", _getStat(spots, "min")),
              _buildStatItem("MAX", _getStat(spots, "max")),
              _buildStatItem("AVG", _getStat(spots, "mean")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: iosGrey,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
            color: iosDark,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  double _getStat(List<FlSpot> spots, String type) {
    if (spots.isEmpty) return 0.0;
    if (type == "min")
      return spots.map((e) => e.y).reduce((a, b) => a < b ? a : b);
    if (type == "max")
      return spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    return spots.fold(0.0, (prev, e) => prev + e.y) / spots.length;
  }
}
