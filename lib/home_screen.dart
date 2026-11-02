import 'package:flutter/material.dart';
import 'setting_screen.dart';
import 'warning_screen.dart';

// 1. MODEL & DATA DUMMY
class EvacuationStep {
  final String number;
  final Color color;
  final String title;
  final String description;

  EvacuationStep(this.number, this.color, this.title, this.description);
}

final List<EvacuationStep> dummySteps = [
  EvacuationStep('1', Colors.orange, 'Matikan Listrik & Gas', 'Turunkan saklar utama (MCB) dan cabut regulator gas untuk mencegah korsleting.'),
  EvacuationStep('2', Colors.blue, 'Bawa Tas Siaga Bencana', 'Pastikan dokumen penting, obat-obatan, dan pakaian ganti siap dalam tas kedap air.'),
  EvacuationStep('3', Colors.red, 'Menuju Titik Kumpul', 'Segera bergerak menuju titik evakuasi terdekat yang ada di menu evakuasi.'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulasi data dinamis dari API/GPS
    const String currentLocation = 'Nanggalo, Kota Padang';
    const String weatherStatus = 'Hujan Lebat';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER DENGAN TOMBOL WARNING DAN SETTINGS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.water_drop, color: Colors.blue),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'FloodGuard',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Tombol Test Warning Screen
                      IconButton(
                        icon: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                        tooltip: 'Test Warning Screen',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const WarningScreen()),
                          );
                        },
                      ),
                      // Tombol Settings Screen
                      IconButton(
                        icon: const Icon(Icons.settings_outlined, color: Colors.grey),
                        tooltip: 'Pengaturan',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SettingsScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // WIDGET LOKASI SAAT INI
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Lokasi Saat Ini', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        SizedBox(height: 4),
                        Text(currentLocation, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.cloudy_snowing, color: Colors.blue, size: 16),
                          SizedBox(width: 5),
                          Text(
                            weatherStatus,
                            style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // PUSAT INFORMASI & EVAKUASI
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pusat Informasi & Evakuasi',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Panduan keselamatan BPBD Sumbar. Ikuti langkah-langkah di bawah ini.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.call, size: 18, color: Colors.white),
                            label: const Text('SAR Padang', style: TextStyle(color: Colors.white, fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.medical_services, size: 18, color: Colors.white),
                            label: const Text('Darurat Medis', style: TextStyle(color: Colors.white, fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE53935),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // LANGKAH EVAKUASI
              const Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.orange, size: 24),
                  SizedBox(width: 10),
                  Text('Langkah Evakuasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 15),
              
              // LIST LANGKAH EVAKUASI
              ...dummySteps.map((step) => _buildEvacuationStep(step.number, step.color, step.title, step.description)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEvacuationStep(String number, Color color, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border(left: BorderSide(color: color, width: 5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: color.withOpacity(0.2),
            child: Text(
              number,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 5),
                Text(description, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}