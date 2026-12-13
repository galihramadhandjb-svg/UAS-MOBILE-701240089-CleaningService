
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AdminScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const AdminScreen({
    super.key,
    required this.user,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    _ordersFuture = DatabaseHelper.instance.getBookings();
  }

  Future<void> _refreshOrders() async {
    setState(() {
      _loadOrders();
    });

    await _ordersFuture;
  }

  Future<void> _updateStatus(int id, String status) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      final result = await DatabaseHelper.instance.updateBookingStatus(
        id,
        status,
      );

      if (!mounted) return;

      if (result == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan tidak ditemukan.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _loadOrders();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status pesanan berhasil diubah menjadi $status.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pesanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Menunggu':
        return Colors.orange;
      case 'Diproses':
        return Colors.blue;
      case 'Ditolak':
        return Colors.red;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildActionButtons(Map<String, dynamic> order) {
    final id = order['id'] as int;
    final status = order['status']?.toString() ?? 'Menunggu';

    if (status == 'Menunggu') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isUpdating
                  ? null
                  : () => _updateStatus(id, 'Diproses'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Terima'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: _isUpdating
                  ? null
                  : () => _updateStatus(id, 'Ditolak'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tolak'),
            ),
          ),
        ],
      );
    }

    if (status == 'Diproses') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isUpdating
              ? null
              : () => _updateStatus(id, 'Selesai'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF168AAD),
            foregroundColor: Colors.white,
          ),
          child: const Text('Tandai Selesai'),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      appBar: AppBar(
        title: const Text('Admin MadanClean'),
        backgroundColor: const Color(0xFF168AAD),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refreshOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang pesanan',
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Terjadi kesalahan: ${snapshot.error}'),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshOrders,
              child: ListView(
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.inbox_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada pesanan masuk',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                final date = DateTime.parse(
                  order['booking_date'] as String,
                );

                final formattedDate =
                    '${date.day}/${date.month}/${date.year}';

                final status =
                    order['status']?.toString() ?? 'Menunggu';

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['service']?.toString() ?? '-',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        const Text(
                          'Informasi Pelanggan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Nama: ${order['customer_name'] ?? 'Tidak diketahui'}',
                        ),
                        Text(
                          'Email: ${order['customer_email'] ?? 'Tidak diketahui'}',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Informasi Pesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('ID Pesanan: ${order['id']}'),
                        Text('Alamat: ${order['address'] ?? '-'}'),
                        Text('Tanggal: $formattedDate'),
                        if ((order['notes']?.toString() ?? '').isNotEmpty)
                          Text('Catatan: ${order['notes']}'),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text('Status: '),
                            Text(
                              status,
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildActionButtons(order),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
