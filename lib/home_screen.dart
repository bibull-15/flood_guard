import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'dart:convert';

import 'setting_screen.dart';
import 'warning_screen.dart';
import 'package:url_launcher/url_launcher.dart';

// 1. MODEL & DATA DUMMY
class EvacuationStep {
  final String number;
  final Color color;
  final String title;
  final String description;

  EvacuationStep(this.number, this.color, this.title, this.description);
}

final List<EvacuationStep> dummySteps = [
  EvacuationStep(
    '1',
    Colors.orange,
    'Matikan Listrik & Gas',
    'Turunkan saklar utama (MCB) dan cabut regulator gas untuk mencegah korsleting.',
  ),
  EvacuationStep(
    '2',
    Colors.blue,
    'Bawa Tas Siaga Bencana',
    'Pastikan dokumen penting, obat-obatan, dan pakaian ganti siap dalam tas kedap air.',
  ),
  EvacuationStep(
    '3',
    Colors.red,
    'Menuju Titik Kumpul',
    'Segera bergerak menuju titik evakuasi terdekat yang ada di menu evakuasi.',
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel data lokasi & cuaca dinamis
  String _currentLocation = 'Mendeteksi lokasi...';
  String _weatherStatus = 'Memuat...';
  String _temperature = '';
  IconData _weatherIcon = Icons.cloud_queue;
  Color _weatherColor = Colors.blue;
  bool _isLoadingWeather = true;

  @override
  void initState() {
    super.initState();
    _fetchLocationAndWeather();
  }

  Future<void> _fetchLocationAndWeather() async {
    // Default fallback: Nanggalo, Kota Padang
    double lat = -0.8972;
    double lon = 100.3625;
    String lokasiTeks = 'Nanggalo, Kota Padang';

    // 1. Ambil koordinat GPS pengguna
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          Position position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
            ),
          );
          lat = position.latitude;
          lon = position.longitude;

          // 2. Ubah koordinat menjadi nama kecamatan/kota (Reverse Geocoding gratis)
          final geoUrl = Uri.parse(
            'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lon&localityLanguage=id',
          );
          final geoRes = await http.get(geoUrl);
          if (geoRes.statusCode == 200) {
            final geoData = json.decode(geoRes.body);
            final String locality = geoData['locality'] ?? '';
            final String city = geoData['city'] ?? '';
            if (locality.isNotEmpty && city.isNotEmpty) {
              lokasiTeks = '$locality, $city';
            } else if (locality.isNotEmpty) {
              lokasiTeks = locality;
            } else if (city.isNotEmpty) {
              lokasiTeks = city;
            } else {
              lokasiTeks = 'Lokasi Anda';
            }
          } else {
            lokasiTeks = 'Lokasi Anda';
          }
        }
      }
    } catch (e) {
      debugPrint('Gagal mendapatkan GPS/nama lokasi: $e');
    }

    // 3. Ambil data cuaca terkini dari Open-Meteo API
    try {
      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,weather_code&timezone=Asia%2FJakarta',
      );
      final response = await http.get(weatherUrl);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current'];
        final int weatherCode = current['weather_code'] ?? 0;
        final int temp = (current['temperature_2m'] as num).round();

        if (mounted) {
          setState(() {
            _currentLocation = lokasiTeks;
            _temperature = '$temp°C';
            _mapWeatherCode(weatherCode);
            _isLoadingWeather = false;
          });
        }
      } else {
        _setErrorWeather(lokasiTeks);
      }
    } catch (e) {
      debugPrint('Gagal mengambil data cuaca: $e');
      _setErrorWeather(lokasiTeks);
    }
  }

  void _setErrorWeather(String lokasiTeks) {
    if (mounted) {
      setState(() {
        _currentLocation = lokasiTeks;
        _weatherStatus = 'Offline';
        _temperature = '';
        _weatherIcon = Icons.cloud_off;
        _weatherColor = Colors.grey;
        _isLoadingWeather = false;
      });
    }
  }

  void _mapWeatherCode(int code) {
    if (code == 0) {
      _weatherStatus = 'Cerah';
      _weatherIcon = Icons.wb_sunny;
      _weatherColor = Colors.orange;
    } else if (code >= 1 && code <= 3) {
      _weatherStatus = 'Berawan';
      _weatherIcon = Icons.wb_cloudy;
      _weatherColor = Colors.blueGrey;
    } else if (code == 45 || code == 48) {
      _weatherStatus = 'Berkabut';
      _weatherIcon = Icons.foggy;
      _weatherColor = Colors.grey;
    } else if (code >= 51 && code <= 67) {
      _weatherStatus = 'Hujan Ringan';
      _weatherIcon = Icons.grain;
      _weatherColor = Colors.blue;
    } else if (code >= 80 && code <= 82) {
      _weatherStatus = 'Hujan Lebat';
      _weatherIcon = Icons.cloudy_snowing;
      _weatherColor = Colors.blue.shade700;
    } else if (code >= 95) {
      _weatherStatus = 'Badai Petir';
      _weatherIcon = Icons.thunderstorm;
      _weatherColor = Colors.deepPurple;
    } else {
      _weatherStatus = 'Berawan';
      _weatherIcon = Icons.cloud;
      _weatherColor = Colors.blueGrey;
    }
  }

  Future<void> _hubungiDarurat(String nomorTelepon) async {
    final Uri uri = Uri(scheme: 'tel', path: nomorTelepon);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka aplikasi telepon untuk $nomorTelepon'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() => _isLoadingWeather = true);
            await _fetchLocationAndWeather();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                          icon: const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Test Warning Screen',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WarningScreen(),
                              ),
                            );
                          },
                        ),
                        // Tombol Settings Screen
                        IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.grey,
                          ),
                          tooltip: 'Pengaturan',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // WIDGET LOKASI & CUACA DINAMIS
                GestureDetector(
                  onTap: () {
                    setState(() => _isLoadingWeather = true);
                    _fetchLocationAndWeather();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lokasi Saat Ini',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentLocation,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _weatherColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: _isLoadingWeather
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.blue,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _weatherIcon,
                                      color: _weatherColor,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      _temperature.isNotEmpty
                                          ? '$_weatherStatus · $_temperature'
                                          : _weatherStatus,
                                      style: TextStyle(
                                        color: _weatherColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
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
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
                              onPressed: () => _hubungiDarurat('115'),
                              icon: const Icon(
                                Icons.call,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'SAR Padang',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.2),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _hubungiDarurat('119'),
                              icon: const Icon(
                                Icons.medical_services,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Darurat Medis',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE53935),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // LANGKAH EVAKUASI
                const Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.orange, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'Langkah Evakuasi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // LIST LANGKAH EVAKUASI
                ...dummySteps.map(
                  (step) => _buildEvacuationStep(
                    step.number,
                    step.color,
                    step.title,
                    step.description,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEvacuationStep(
    String number,
    Color color,
    String title,
    String description,
  ) {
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
            backgroundColor: color.withValues(alpha: 0.2),
            child: Text(
              number,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}