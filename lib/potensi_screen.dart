import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 1. MODEL & DATA DUMMY SUNGAI SUMBAR
class RiverModel {
  final String name;
  final String status;
  final String description;
  final Color statusColor;
  final Color bgColor;
  final List<FlSpot> chartSpots;

  RiverModel(this.name, this.status, this.description, this.statusColor, this.bgColor, this.chartSpots);
}

final List<RiverModel> dummyRivers = [
  RiverModel(
    'Batang Kuranji', 'Siaga 2 (Waspada)', 
    'Debit air dari hulu Gunung Padang meningkat. Warga Nanggalo dan sekitarnya diharap waspada.', 
    Colors.orange.shade700, Colors.orange.shade50,
    const [FlSpot(0, 150), FlSpot(4, 180), FlSpot(8, 250), FlSpot(12, 320), FlSpot(16, 350), FlSpot(20, 330), FlSpot(24, 310)]
  ),
  RiverModel(
    'Batang Anai', 'Siaga 1 (Awas)', 
    'Meluap parah. Warga Padang Pariaman di sekitar bantaran sungai segera evakuasi menuju posko.', 
    const Color(0xFFE53935), const Color(0xFFFDECEA),
    const [FlSpot(0, 200), FlSpot(4, 250), FlSpot(8, 380), FlSpot(12, 450), FlSpot(16, 480), FlSpot(20, 460), FlSpot(24, 430)]
  ),
  RiverModel(
    'Batang Arau', 'Normal', 
    'Debit air stabil. Aktivitas pelabuhan muaro berjalan normal.', 
    Colors.green, Colors.green.shade50,
    const [FlSpot(0, 80), FlSpot(4, 90), FlSpot(8, 120), FlSpot(12, 110), FlSpot(16, 130), FlSpot(20, 100), FlSpot(24, 90)]
  ),
];

class PotensiScreen extends StatefulWidget {
  const PotensiScreen({super.key});

  @override
  State<PotensiScreen> createState() => _PotensiScreenState();
}

class _PotensiScreenState extends State<PotensiScreen> {
  // Secara default memilih sungai pertama (Batang Kuranji)
  int _selectedRiverIndex = 0; 

  @override
  Widget build(BuildContext context) {
    final selectedRiver = dummyRivers[_selectedRiverIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pemantauan Debit Air', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Row(
                children: [
                  Icon(Icons.update, size: 14, color: Colors.grey),
                  SizedBox(width: 5),
                  Text('Update terakhir: Hari ini, 10:45 WIB', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 15),

              // Filter Sungai Dinamis
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(dummyRivers.length, (index) {
                    final isActive = index == _selectedRiverIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRiverIndex = index),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: isActive ? Colors.blue : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isActive ? Colors.blue : Colors.grey.shade300)),
                        child: Text(dummyRivers[index].name, style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade700, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),

              // Banner Status Dinamis
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: selectedRiver.bgColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: selectedRiver.statusColor.withOpacity(0.3))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(backgroundColor: selectedRiver.statusColor, radius: 16, child: Icon(selectedRiver.status == 'Normal' ? Icons.check_circle_outline : Icons.warning_amber_rounded, color: Colors.white, size: 20)),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(selectedRiver.status, style: TextStyle(color: selectedRiver.statusColor, fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 6),
                          Text(selectedRiver.description, style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Grafik Dinamis
              Container(
                height: 280,
                padding: const EdgeInsets.only(right: 20, left: 10, top: 20, bottom: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: LineChart(
                  LineChartData(
                    minY: 0, maxY: 600,
                    gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 150),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22, interval: 4, getTitlesWidget: (value, meta) => Text('${value.toInt().toString().padLeft(2, '0')}:00', style: const TextStyle(color: Colors.grey, fontSize: 10)))),
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 150, reservedSize: 35, getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10)))),
                    ),
                    borderData: FlBorderData(show: false),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(y: 400, color: Colors.redAccent, strokeWidth: 1.5, dashArray: [4, 4], label: HorizontalLineLabel(show: true, alignment: Alignment.topLeft, style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold), labelResolver: (_) => 'Batas Siaga 1')),
                        HorizontalLine(y: 300, color: Colors.orangeAccent, strokeWidth: 1.5, dashArray: [4, 4], label: HorizontalLineLabel(show: true, alignment: Alignment.topLeft, style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold), labelResolver: (_) => 'Batas Siaga 2')),
                      ],
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: selectedRiver.chartSpots, // Data berubah sesuai sungai
                        isCurved: true, color: const Color(0xFF1E60E1), barWidth: 3, isStrokeCapRound: true, dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [const Color(0xFF1E60E1).withOpacity(0.3), const Color(0xFF1E60E1).withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}