
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'screens/login_screen.dart';
import 'database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await DatabaseHelper.instance.promoteUserToAdmin('admin@gmail.com');

  runApp(const MadanCleanApp());
}

class MadanCleanApp extends StatelessWidget {
  const MadanCleanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MadanClean',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF168AAD),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F9FC),
      ),
      home: const LoginScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenServices;
  final VoidCallback onOpenOrders;

  const HomeScreen({
    super.key,
    required this.onOpenServices,
    required this.onOpenOrders,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'MadanClean',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF168AAD),
          ),
        ),
        actions: [
          IconButton(
            onPressed: onOpenOrders,
            tooltip: 'Lihat Pesanan',
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF168AAD),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Halo, Selamat Datang!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Rumah bersih, hidup lebih nyaman.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 25),

            // BANNER UTAMA
            InkWell(
              onTap: onOpenServices,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF168AAD),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Butuh Rumah Bersih?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Pesan layanan cleaning service '
                      'dengan mudah melalui MadanClean.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 15),
                    Icon(
                      Icons.cleaning_services,
                      color: Colors.white,
                      size: 40,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Ketuk untuk melihat layanan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Layanan Kami',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            serviceItem(
              Icons.home_outlined,
              'Cleaning Rumah',
              'Membersihkan seluruh area rumah',
              onOpenServices,
            ),

            serviceItem(
              Icons.bed_outlined,
              'Cleaning Kamar',
              'Membersihkan dan merapikan kamar',
              onOpenServices,
            ),

            serviceItem(
              Icons.chair_outlined,
              'Cleaning Sofa',
              'Membersihkan sofa dan kursi',
              onOpenServices,
            ),

            serviceItem(
              Icons.bathtub_outlined,
              'Cleaning Kamar Mandi',
              'Membersihkan kamar mandi',
              onOpenServices,
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenServices,
                icon: const Icon(Icons.cleaning_services),
                label: const Text('Lihat Semua Layanan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF168AAD),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceItem(
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE2F3F8),
          child: Icon(
            icon,
            color: const Color(0xFF168AAD),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}
