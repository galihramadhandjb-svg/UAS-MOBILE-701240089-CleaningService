
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
        backgroundColor: const Color(0xFF168AAD),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),

            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFE2F3F8),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.cleaning_services,
                size: 70,
                color: Color(0xFF168AAD),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'MadanClean',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF168AAD),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Layanan Kebersihan Rumah',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            const Divider(),

            const SizedBox(height: 15),

            const Text(
              'Tentang MadanClean',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'MadanClean merupakan aplikasi layanan kebersihan '
              'yang dirancang untuk memudahkan pelanggan dalam '
              'memesan berbagai layanan kebersihan rumah. '
              'Melalui aplikasi ini, pelanggan dapat memilih '
              'layanan, melakukan pemesanan, mengelola alamat, '
              'dan memantau status pesanan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 25),

            const Divider(),

            const SizedBox(height: 15),

            _aboutItem(
              Icons.apps,
              'Nama Aplikasi',
              'MadanClean',
            ),

            _aboutItem(
              Icons.category_outlined,
              'Kategori',
              'Layanan Kebersihan',
            ),

            _aboutItem(
              Icons.phone_android,
              'Platform',
              'Flutter',
            ),

            _aboutItem(
              Icons.storage,
              'Database',
              'SQLite',
            ),

            _aboutItem(
              Icons.info_outline,
              'Versi Aplikasi',
              '1.0.0',
            ),

            const SizedBox(height: 25),

            const Text(
              'Terima kasih telah menggunakan MadanClean.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _aboutItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF168AAD),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(value),
      ),
    );
  }
}
