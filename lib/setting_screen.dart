import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
    final User? user = FirebaseAuth.instance.currentUser;
    final String displayName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : 'Pengguna FloodGuard';
    final String email = user?.email ?? 'Belum ada email';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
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
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          children: [
            // Header Profil (dinamis dari Firebase Auth)
            Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.lightBlue.shade100,
                  child: const Icon(Icons.person_outline, size: 40, color: Color(0xFF0088CC)),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Edit Profil',
                    style: TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Section Pengaturan Akun
            _buildSectionHeader('PENGATURAN AKUN'),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _buildListTile(Icons.lock_outline, 'Keamanan & Privasi', () {}, showDivider: true),
                  _buildListTile(Icons.location_on_outlined, 'Alamat Tersimpan', () {}, showDivider: true),
                  _buildListTile(Icons.language_outlined, 'Bahasa', () {}, showDivider: false),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section Pengaturan Aplikasi
            _buildSectionHeader('PENGATURAN APLIKASI'),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _notifikasiPeringatan,
                    onChanged: (val) => setState(() => _notifikasiPeringatan = val),
                    secondary: const Icon(Icons.notifications_none_outlined, color: Color(0xFF0088CC)),
                    title: const Text('Notifikasi Peringatan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    activeThumbColor: const Color(0xFF0088CC),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    value: _suaraSirine,
                    onChanged: (val) => setState(() => _suaraSirine = val),
                    secondary: const Icon(Icons.volume_up_outlined, color: Color(0xFF0088CC)),
                    title: const Text('Suara Sirine', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    activeThumbColor: const Color(0xFF0088CC),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildListTile(Icons.palette_outlined, 'Tema Tampilan', () {}, showDivider: true),
                  _buildListTile(Icons.help_outline, 'Bantuan & FAQ', () {}, showDivider: false),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Keluar dari Akun (Logout Firebase)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.red, size: 18),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Version Info
            Text(
              'FloodGuard App v1.0',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 0.5),
        ),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap, {required bool showDivider}) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: const Color(0xFF0088CC)),
          title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          onTap: onTap,
        ),
        if (showDivider) const Divider(height: 1, indent: 56),
      ],
    );
  }
}