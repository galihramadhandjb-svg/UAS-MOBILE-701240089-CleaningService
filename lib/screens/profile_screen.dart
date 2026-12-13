
import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import 'address_screen.dart';
import 'orders_screen.dart';
import 'help_screen.dart';
import 'about_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Map<String, dynamic> currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = Map<String, dynamic>.from(widget.user);
  }

  Future<void> _openEditProfile() async {
    final updatedUser = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          user: currentUser,
        ),
      ),
    );

    if (updatedUser != null && mounted) {
      setState(() {
        currentUser = updatedUser;
      });
    }
  }

  void _openAddress() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddressScreen(
          user: currentUser,
        ),
      ),
    );
  }

  void _openOrderHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrdersScreen(
          user: currentUser,
        ),
      ),
    );
  }

  void _openHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HelpScreen(),
      ),
    );
  }

  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AboutScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun MadanClean?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String userName =
        currentUser['name']?.toString() ?? 'Pengguna';

    final String userEmail =
        currentUser['email']?.toString() ?? '-';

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

            Text(
              userName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              userEmail,
              style: const TextStyle(color: Colors.grey),
            ),

            const Text(
              'Pelanggan MadanClean',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            profileMenu(
              Icons.person_outline,
              'Informasi Profil',
              'Lihat dan ubah informasi akun',
              onTap: _openEditProfile,
            ),

            profileMenu(
              Icons.location_on_outlined,
              'Alamat Saya',
              'Informasi alamat pemesanan',
              onTap: _openAddress,
            ),

            profileMenu(
              Icons.history,
              'Riwayat Pesanan',
              'Lihat riwayat layanan',
              onTap: _openOrderHistory,
            ),

            profileMenu(
              Icons.help_outline,
              'Bantuan',
              'Informasi bantuan aplikasi',
              onTap: _openHelp,
            ),

            profileMenu(
              Icons.info_outline,
              'Tentang Aplikasi',
              'Informasi MadanClean',
              onTap: _openAbout,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget profileMenu(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: const Color(0xFF168AAD),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}
