import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

import 'login_screen.dart';
import 'home_screen.dart';
import 'potensi_screen.dart';
import 'evakuasi_screen.dart';
import 'news_screen.dart';
import 'warning_screen.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.initialize();
  runApp(const FloodGuardApp());
}

class FloodGuardApp extends StatelessWidget {
  const FloodGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FloodGuard',
      theme: ThemeData(
        primaryColor: const Color(0xFF1E60E1),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        fontFamily: 'Roboto',
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Saat aplikasi mengecek sesi login
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Jika user sudah login -> langsung masuk ke halaman utama
          if (snapshot.hasData) {
            return const MainNavigationScreen();
          }
          // Jika belum login -> tampilkan halaman Login
          return const LoginScreen();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  StreamSubscription<DatabaseEvent>? _floodSubscription;

  // Penanda agar peringatan hanya muncul 1x per kejadian Siaga 1
  bool _hasAcknowledgedSiaga1 = false;

  static final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const PotensiScreen(),
    const EvakuasiScreen(),
    const NewsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _listenFloodStatus();
  }

  @override
  void dispose() {
    _floodSubscription?.cancel();
    super.dispose();
  }

  void _listenFloodStatus() {
    final DatabaseReference ref = FirebaseDatabase.instance.ref('sensor_kuranji');

    _floodSubscription = ref.onValue.listen(
      (DatabaseEvent event) {
        final value = event.snapshot.value;
        if (value is Map && mounted) {
          final String statusAir = (value['status'] ?? 'Normal').toString();

          if (statusAir.contains('Siaga 1')) {
            // Hanya tampilkan jika peringatan untuk Siaga 1 saat ini belum ditutup user
            if (!_hasAcknowledgedSiaga1) {
              _hasAcknowledgedSiaga1 = true;
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const WarningScreen()),
              );
            }
          } else {
            // Reset penanda HANYA ketika air sudah surut (bukan Siaga 1 lagi)
            _hasAcknowledgedSiaga1 = false;
          }
        }
      },
      onError: (error) {
        debugPrint('Global monitor stream error: $error');
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Potensi'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Evakuasi'),
          BottomNavigationBarItem(icon: Icon(Icons.newspaper), label: 'News'),
        ],
      ),
    );
  }
}