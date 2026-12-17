import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class EvakuasiScreen extends StatefulWidget {
  const EvakuasiScreen({super.key});

  @override
  State<EvakuasiScreen> createState() => _EvakuasiScreenState();
}

class _EvakuasiScreenState extends State<EvakuasiScreen> {
  final MapController _mapController = MapController();

  // Koordinat default: Universitas Negeri Padang (Air Tawar, Padang)
  LatLng _userLocation = const LatLng(-0.8972, 100.3507);
  bool _hasUserLocation = false;
  int _selectedPoskoIndex = 0;

  // Daftar Titik Aman Evakuasi Banjir di Kota Padang
  final List _poskoList = [
    {
      'nama': 'Posko Auditorium UNP',
      'alamat': 'Jl. Prof. Dr. Hamka, Air Tawar Barat, Padang',
      'lokasi': const LatLng(-0.8976, 100.3503),
      'jarak': '0.4 km',
      'kapasitas': '120 / 200 Jiwa',
      'fasilitas': 'Dapur Umum, Medis, Tenda Darurat',
      'status': 'Tersedia',
    },
    {
      'nama': 'Posko Masjid Raya Sumbar',
      'alamat': 'Jl. Khatib Sulaiman, Alai Parak Kopi, Padang',
      'lokasi': const LatLng(-0.9242, 100.3625),
      'jarak': '3.5 km',
      'kapasitas': '85 / 150 Jiwa',
      'fasilitas': 'Lantai Tinggi, Logistik, Air Bersih',
      'status': 'Tersedia',
    },
    {
      'nama': 'Posko Utama BPBD Kota Padang',
      'alamat': 'Jl. Bypass KM 10, Sungai Sapih, Kuranji, Padang',
      'lokasi': const LatLng(-0.9218, 100.3982),
      'jarak': '5.8 km',
      'kapasitas': '40 / 100 Jiwa',
      'fasilitas': 'Perahu Karet, Ambulans, Pos Kesehatan',
      'status': 'Tersedia',
    },
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (mounted) {
        setState(() {
          _userLocation = LatLng(position.latitude, position.longitude);
          _hasUserLocation = true;
        });
        _mapController.move(_userLocation, 14.0);
      }
    } catch (e) {
      debugPrint('Gagal mengambil lokasi GPS: $e');
    }
  }

  Future<void> _openGoogleMapsNavigation(LatLng destination) async {
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}&travelmode=driving',
    );
    if (!await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi peta.')),
        );
      }
    }
  }

  void _focusOnPosko(int index) {
    setState(() {
      _selectedPoskoIndex = index;
    });
    _mapController.move(_poskoList[index]['lokasi'] as LatLng, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    final LatLng selectedPoskoLocation =
        _poskoList[_selectedPoskoIndex]['lokasi'] as LatLng;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Halaman
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Titik Aman Evakuasi',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Peta Posko Pengungsian Banjir Kota Padang',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  IconButton.filledTonal(
                    onPressed: _getCurrentLocation,
                    tooltip: 'Lokasi Saya Saat Ini',
                    icon: const Icon(Icons.my_location, color: Color(0xFF1E60E1)),
                  ),
                ],
              ),
            ),

            // Peta Interaktif OpenStreetMap
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 250,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _userLocation,
                          initialZoom: 13.5,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.flood_guard',
                          ),
                          // Garis rute dari posisi pengguna ke posko terpilih
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: [
                                  _userLocation,
                                  selectedPoskoLocation,
                                ],
                                strokeWidth: 4.0,
                                color: const Color(0xFF1E60E1),
                              ),
                            ],
                          ),
                          // Marker Posko & Lokasi Pengguna
                          MarkerLayer(
                            markers: [
                              // Marker Lokasi Pengguna
                              Marker(
                                point: _userLocation,
                                width: 45,
                                height: 45,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.person_pin_circle,
                                      color: Color(0xFF1E60E1),
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                              // Marker Semua Posko Evakuasi
                              ...List.generate(_poskoList.length, (index) {
                                final posko = _poskoList[index];
                                final bool isSelected = index == _selectedPoskoIndex;
                                return Marker(
                                  point: posko['lokasi'] as LatLng,
                                  width: 48,
                                  height: 48,
                                  child: GestureDetector(
                                    onTap: () => _focusOnPosko(index),
                                    child: Icon(
                                      Icons.location_on,
                                      color: isSelected
                                          ? const Color(0xFFE53935)
                                          : Colors.orange.shade800,
                                      size: isSelected ? 44 : 34,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                      // Badge Indikator GPS di pojok kiri atas peta
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: _hasUserLocation ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _hasUserLocation ? 'GPS Aktif' : 'Area Padang (Default)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Daftar Kartu Posko Evakuasi
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _poskoList.length,
                itemBuilder: (context, index) {
                  final posko = _poskoList[index];
                  final bool isSelected = index == _selectedPoskoIndex;

                  return GestureDetector(
                    onTap: () => _focusOnPosko(index),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1E60E1)
                              : Colors.grey.shade200,
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  posko['nama'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  posko['status'] as String,
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            posko['alamat'] as String,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.people_alt_outlined,
                                size: 15,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                posko['kapasitas'] as String,
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(width: 14),
                              Icon(
                                Icons.medical_services_outlined,
                                size: 15,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  posko['fasilitas'] as String,
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E60E1),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              onPressed: () => _openGoogleMapsNavigation(
                                posko['lokasi'] as LatLng,
                              ),
                              icon: const Icon(Icons.directions, size: 18),
                              label: const Text(
                                'Arahkan Rute ke Posko',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}