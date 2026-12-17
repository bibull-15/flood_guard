import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';


class PotensiScreen extends StatefulWidget {
  const PotensiScreen({super.key});

  @override
  State<PotensiScreen> createState() => _PotensiScreenState();
}

class _PotensiScreenState extends State<PotensiScreen> {
  String statusAir = "Menghubungkan ke Kamera...";
  double debitAir = 0.0;
  Timer? _timer;

  // Menyimpan 7 titik data terakhir untuk grafik bergerak real-time
  List<FlSpot> chartData = [
    const FlSpot(0, 0),
    const FlSpot(1, 0),
    const FlSpot(2, 0),
    const FlSpot(3, 0),
    const FlSpot(4, 0),
    const FlSpot(5, 0),
    const FlSpot(6, 0),
  ];

  @override
  void initState() {
    super.initState();
    _fetchFirebaseData();

    // Ambil data dari Firebase setiap 2 detik (sinkron dengan script Python)
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchFirebaseData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }


  Future<void> _fetchFirebaseData() async {
    try {
      final url = Uri.parse(
        'https://floodguard-b2f68-default-rtdb.asia-southeast1.firebasedatabase.app/sensor_kuranji.json',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && mounted) {
  setState(() {
    debitAir = (data['debit'] ?? 0).toDouble();
    statusAir = data['status'] ?? "Normal";

    for (int i = 0; i < chartData.length - 1; i++) {
      chartData[i] = FlSpot(i.toDouble(), chartData[i + 1].y);
    }
    chartData[6] = FlSpot(6, debitAir);
  });

  
}
      }
    } catch (e) {
      debugPrint('Error fetch Firebase: $e');
      if (mounted) {
        setState(() {
          statusAir = "Gagal terhubung ke server";
        });
      }
    }
  }

Widget _buildLegendItem({
    required Color color,
    required bool isDashed,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: isDashed
              ? Row(
                  children: [
                    Container(width: 8, height: 3, color: color),
                    const SizedBox(width: 3),
                    Container(width: 8, height: 3, color: color),
                  ],
                )
              : Container(
                  width: 19,
                  height: 3,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87)),
              Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = Colors.green;
    Color bgColor = Colors.green.shade50;
    IconData statusIcon = Icons.check_circle_outline;

    if (statusAir.contains("Siaga 1")) {
      statusColor = const Color(0xFFE53935);
      bgColor = const Color(0xFFFDECEA);
      statusIcon = Icons.warning_amber_rounded;
    } else if (statusAir.contains("Siaga 2")) {
      statusColor = Colors.orange.shade700;
      bgColor = Colors.orange.shade50;
      statusIcon = Icons.warning_amber_rounded;
    } else if (statusAir.contains("Gagal") || statusAir.contains("Menghubungkan")) {
      statusColor = Colors.grey;
      bgColor = Colors.grey.shade200;
      statusIcon = Icons.sync;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pemantauan Batang Kuranji', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(Icons.videocam, size: 16, color: Colors.blue),
                  const SizedBox(width: 5),
                  Text('Live Monitoring', style: TextStyle(color: Colors.grey.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),

              // Banner Status Air Real-time
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: statusColor,
                      radius: 18,
                      child: Icon(statusIcon, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(statusAir, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            'Ketinggian Air Terbaca: ${debitAir.toStringAsFixed(0)} cm',
                            style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Grafik Live
              Container(
                height: 280,
                padding: const EdgeInsets.only(right: 20, left: 10, top: 20, bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5)],
                ),
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: 600,
                    minX: 0,
                    maxX: 6,
                    gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 150),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 150,
                          reservedSize: 35,
                          getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10)),
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(
                          y: 400,
                          color: Colors.redAccent,
                          strokeWidth: 1.5,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            alignment: Alignment.topLeft,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                            labelResolver: (_) => 'Siaga 1',
                          ),
                        ),
                        HorizontalLine(
                          y: 300,
                          color: Colors.orangeAccent,
                          strokeWidth: 1.5,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            alignment: Alignment.topLeft,
                            style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold),
                            labelResolver: (_) => 'Siaga 2',
                          ),
                        ),
                      ],
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: chartData,
                        isCurved: true,
                        color: const Color(0xFF1E60E1),
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [const Color(0xFF1E60E1).withValues(alpha: 0.3), const Color(0xFF1E60E1).withValues(alpha: 0.0)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                ),
              ),
              const SizedBox(height: 16),

              // Legenda Penjelasan Grafik
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Keterangan Grafik',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    _buildLegendItem(
                      color: const Color(0xFF1E60E1),
                      isDashed: false,
                      title: 'Ketinggian / Debit Air Real-time',
                      subtitle: 'Pergerakan permukaan air terkini dari pemantauan kamera',
                    ),
                    const SizedBox(height: 8),
                    _buildLegendItem(
                      color: Colors.orangeAccent,
                      isDashed: true,
                      title: 'Batas Siaga 2 (> 300 cm)',
                      subtitle: 'Status Waspada — debit air mulai meningkat signifikan',
                    ),
                    const SizedBox(height: 8),
                    _buildLegendItem(
                      color: Colors.redAccent,
                      isDashed: true,
                      title: 'Batas Siaga 1 (> 400 cm)',
                      subtitle: 'Status Awas — memicu peringatan darurat & alarm evakuasi',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}