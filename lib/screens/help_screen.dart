
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  final List<Map<String, String>> helpItems = const [
    {
      'question': 'Bagaimana cara memesan layanan?',
      'answer':
          'Buka menu Layanan, pilih layanan kebersihan yang diinginkan, '
          'isi alamat dan tanggal pemesanan, kemudian kirim pesanan.',
    },
    {
      'question': 'Bagaimana cara melihat pesanan?',
      'answer':
          'Buka menu Pesanan atau Profil lalu pilih Riwayat Pesanan '
          'untuk melihat daftar pesanan dan statusnya.',
    },
    {
      'question': 'Bagaimana cara mengubah informasi profil?',
      'answer':
          'Buka menu Profil, pilih Informasi Profil, ubah nama, '
          'kemudian tekan tombol Simpan.',
    },
    {
      'question': 'Bagaimana cara mengelola alamat?',
      'answer':
          'Buka Profil lalu pilih Alamat Saya. Kamu dapat menambahkan, '
          'mengubah, dan menghapus alamat yang tersimpan.',
    },
    {
      'question': 'Apa arti status pesanan?',
      'answer':
          'Menunggu berarti pesanan belum diproses. Diproses berarti '
          'pesanan sedang ditangani. Selesai berarti layanan telah selesai. '
          'Ditolak berarti pesanan tidak dapat diproses.',
    },
    {
      'question': 'Bagaimana cara keluar dari akun?',
      'answer':
          'Buka menu Profil, tekan tombol Logout, kemudian konfirmasi '
          'untuk keluar dari akun.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Bantuan'),
        backgroundColor: const Color(0xFF168AAD),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE2F3F8),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.support_agent,
                    size: 55,
                    color: Color(0xFF168AAD),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Pusat Bantuan MadanClean',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Temukan jawaban atas pertanyaan '
                    'seputar penggunaan aplikasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Pertanyaan Umum (FAQ)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ...helpItems.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.help_outline,
                    color: Color(0xFF168AAD),
                  ),
                  title: Text(
                    item['question']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        16,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item['answer']!,
                          style: const TextStyle(
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 15),

            const Center(
              child: Text(
                'MadanClean - Layanan Kebersihan',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
