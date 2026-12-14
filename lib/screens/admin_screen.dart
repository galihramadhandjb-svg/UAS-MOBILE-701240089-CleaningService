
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
  String _selectedFilter = 'Total Pesanan';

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
      final result =
          await DatabaseHelper.instance.updateBookingStatus(id, status);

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

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedFilter == title;

    return Card(
      elevation: isSelected ? 5 : 2,
      color: isSelected ? color.withOpacity(0.12) : Colors.white,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = title;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 28),
                  if (isSelected)
                    Icon(Icons.check_circle, color: color, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(List<Map<String, dynamic>> orders) {
    final total = orders.length;
    final waiting =
        orders.where((o) => o['status'] == 'Menunggu').length;
    final processing =
        orders.where((o) => o['status'] == 'Diproses').length;
    final completed =
        orders.where((o) => o['status'] == 'Selesai').length;
    final rejected =
        orders.where((o) => o['status'] == 'Ditolak').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _buildStatCard(
              title: 'Total Pesanan',
              value: total,
              icon: Icons.receipt_long,
              color: const Color(0xFF168AAD),
            ),
            _buildStatCard(
              title: 'Menunggu',
              value: waiting,
              icon: Icons.hourglass_empty,
              color: Colors.orange,
            ),
            _buildStatCard(
              title: 'Diproses',
              value: processing,
              icon: Icons.cleaning_services,
              color: Colors.blue,
            ),
            _buildStatCard(
              title: 'Selesai',
              value: completed,
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
            _buildStatCard(
              title: 'Ditolak',
              value: rejected,
              icon: Icons.cancel_outlined,
              color: Colors.red,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> order) {
    final id = order['id'] as int;
    final status = order['status']?.toString() ?? 'Menunggu';

    if (status == 'Menunggu') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _isUpdating ? null : () => _updateStatus(id, 'Diproses'),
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
              onPressed:
                  _isUpdating ? null : () => _updateStatus(id, 'Ditolak'),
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
          onPressed:
              _isUpdating ? null : () => _updateStatus(id, 'Selesai'),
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

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final date = DateTime.tryParse(
      order['booking_date']?.toString() ?? '',
    );

    final formattedDate = date == null
        ? '-'
        : '${date.day}/${date.month}/${date.year}';

    final status = order['status']?.toString() ?? 'Menunggu';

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
              style: TextStyle(fontWeight: FontWeight.bold),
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
              style: TextStyle(fontWeight: FontWeight.bold),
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

          final filteredOrders = _selectedFilter == 'Total Pesanan'
              ? orders
              : orders
                  .where((order) => order['status'] == _selectedFilter)
                  .toList();

          return RefreshIndicator(
            onRefresh: _refreshOrders,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildDashboard(orders),
                const SizedBox(height: 24),
                Text(
                  _selectedFilter == 'Total Pesanan'
                      ? 'Daftar Semua Pesanan'
                      : 'Daftar Pesanan $_selectedFilter',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (filteredOrders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 35),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          orders.isEmpty
                              ? 'Belum ada pesanan masuk'
                              : 'Tidak ada pesanan dengan status $_selectedFilter',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  ...filteredOrders.map(_buildOrderCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
