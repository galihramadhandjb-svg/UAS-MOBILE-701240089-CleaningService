
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFE2F3F8),
              child: Icon(
                Icons.person,
                size: 55,
                color: Color(0xFF168AAD),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Pengguna MadanClean',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Text(
              'Pelanggan MadanClean',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            profileMenu(
              Icons.person_outline,
              'Informasi Profil',
              'Lihat informasi akun',
            ),

            profileMenu(
              Icons.location_on_outlined,
              'Alamat Saya',
              'Informasi alamat pemesanan',
            ),

            profileMenu(
              Icons.history,
              'Riwayat Pesanan',
              'Lihat riwayat layanan',
            ),

            profileMenu(
              Icons.help_outline,
              'Bantuan',
              'Informasi bantuan aplikasi',
            ),

            profileMenu(
              Icons.info_outline,
              'Tentang Aplikasi',
              'Informasi MadanClean',
            ),
          ],
        ),
      ),
    );
  }

  Widget profileMenu(IconData icon, String title, String subtitle) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF168AAD),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
