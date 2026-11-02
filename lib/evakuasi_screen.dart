import 'package:flutter/material.dart';

// 1. MODEL & DATA DUMMY POSKO SUMBAR
class EvacuationModel {
  final String name;
  final String distance;
  final String status;
  final Color statusColor;
  final List<String> facilities;

  EvacuationModel(this.name, this.distance, this.status, this.statusColor, this.facilities);
}

final List<EvacuationModel> dummyPosko = [
  EvacuationModel('Kantor Camat Nanggalo', 'Jarak: 450 meter', 'Tersedia', Colors.green, ['Medis', 'Dapur Umum', 'Tenda']),
  EvacuationModel('Masjid Raya Sumatera Barat', 'Jarak: 2.1 KM', 'Hampir Penuh', Colors.orange, ['Logistik', 'Ibadah', 'Medis']),
  EvacuationModel('Balai Kota Aie Pacah', 'Jarak: 5.5 KM', 'Tersedia', Colors.green, ['Dapur Umum', 'Parkir Luas', 'MCK']),
  EvacuationModel('GOR H. Agus Salim', 'Jarak: 4.2 KM', 'Penuh', Colors.red, ['Tenda Darurat', 'Bantuan Pakaian']),
];

class EvakuasiScreen extends StatelessWidget {
  const EvakuasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Titik Evakuasi Terdekat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.blue.shade50.withOpacity(0.5), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue.shade100)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.map_outlined, size: 50, color: Colors.blue),
                    SizedBox(height: 10),
                    Text('Peta Interaktif Padang Dimuat...', style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const Text('Daftar Posko Terdekat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              
              // Render List Dinamis
              ...dummyPosko.asMap().entries.map((entry) {
                int index = entry.key + 1;
                EvacuationModel posko = entry.value;
                return _buildEvacuationLocation(index.toString(), posko.name, posko.distance, posko.status, posko.statusColor, posko.facilities);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEvacuationLocation(String number, String name, String distance, String status, Color statusColor, List<String> facilities) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(radius: 18, backgroundColor: Colors.blue.shade50, child: Text(number, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(distance, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const Text(' • ', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                child: IconButton(icon: const Icon(Icons.directions, color: Colors.white, size: 20), onPressed: () {}, constraints: const BoxConstraints(minWidth: 40, minHeight: 40)),
              )
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: facilities.map((facility) => Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                child: Text(facility, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
              )).toList(),
            ),
          )
        ],
      ),
    );
  }
}