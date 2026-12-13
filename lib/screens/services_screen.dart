
import 'package:flutter/material.dart';
import 'booking_screen.dart';

class ServicesScreen extends StatelessWidget {
  final Map<String, dynamic> user;

  const ServicesScreen({
    super.key,
    required this.user,
  });

  final List<Map<String, dynamic>> services = const [
    {
      'name': 'Cleaning Rumah',
      'description': 'Membersihkan seluruh area rumah.',
      'price': 150000,
      'icon': Icons.home_outlined,
    },
    {
      'name': 'Cleaning Kamar',
      'description': 'Membersihkan dan merapikan kamar.',
      'price': 75000,
      'icon': Icons.bed_outlined,
    },
    {
      'name': 'Cleaning Sofa',
      'description': 'Membersihkan sofa dan kursi.',
      'price': 100000,
      'icon': Icons.chair_outlined,
    },
    {
      'name': 'Cleaning Kamar Mandi',
      'description': 'Membersihkan area kamar mandi.',
      'price': 85000,
      'icon': Icons.bathtub_outlined,
    },
    {
      'name': 'Deep Cleaning',
      'description': 'Pembersihan menyeluruh.',
      'price': 250000,
      'icon': Icons.cleaning_services,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Layanan MadanClean',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 15),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFE2F3F8),
                child: Icon(
                  service['icon'],
                  color: const Color(0xFF168AAD),
                ),
              ),
              title: Text(
                service['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(service['description']),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${service['price']}',
                    style: const TextStyle(
                      color: Color(0xFF168AAD),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingScreen(
                              selectedService: service['name'] as String,
                              user: user,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF168AAD),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Pesan Sekarang'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
