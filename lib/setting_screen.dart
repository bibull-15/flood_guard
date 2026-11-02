import 'package:flutter/material.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifikasiPeringatan = true;
  bool _suaraSirine = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pengaturan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              width: double.infinity,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.lightBlue.shade100,
                    child: const Icon(Icons.person, size: 40, color: Color(0xFF0088CC)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Ahmad Warga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('+62 812 3456 7890', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Edit Profil', style: TextStyle(color: Color(0xFF0088CC), fontSize: 13)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionHeader('PENGATURAN AKUN'),
            _buildListTile(Icons.shield_outlined, 'Keamanan & Privasi', () {}),
            _buildListTile(Icons.location_on_outlined, 'Alamat Tersimpan', () {}),
            _buildListTile(Icons.language_outlined, 'Bahasa', () {}),
            const SizedBox(height: 16),
            _buildSectionHeader('PENGATURAN APLIKASI'),
            Container(
              color: Colors.white,
              child: SwitchListTile(
                value: _notifikasiPeringatan,
                onChanged: (val) => setState(() => _notifikasiPeringatan = val),
                secondary: const Icon(Icons.notifications_outlined, color: Color(0xFF0088CC)),
                title: const Text('Notifikasi Peringatan', style: TextStyle(fontSize: 14)),
                activeColor: const Color(0xFF0088CC),
              ),
            ),
            const Divider(height: 1),
            Container(
              color: Colors.white,
              child: SwitchListTile(
                value: _suaraSirine,
                onChanged: (val) => setState(() => _suaraSirine = val),
                secondary: const Icon(Icons.volume_up_outlined, color: Color(0xFF0088CC)),
                title: const Text('Suara Sirine', style: TextStyle(fontSize: 14)),
                activeColor: const Color(0xFF0088CC),
              ),
            ),
            _buildListTile(Icons.palette_outlined, 'Tema Tampilan', () {}),
            _buildListTile(Icons.help_outline, 'Bantuan & FAQ', () {}),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.redAccent, size: 18),
                label: const Text('Keluar dari Akun', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          ListTile(
            leading: Icon(icon, color: const Color(0xFF0088CC)),
            title: Text(title, style: const TextStyle(fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: onTap,
          ),
          const Divider(height: 1, indent: 56),
        ],
      ),
    );
  }
}