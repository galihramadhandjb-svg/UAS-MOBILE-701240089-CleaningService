
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';
import 'users_screen.dart';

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
  String _selectedMenu = 'Dashboard';

  final Color primaryColor = const Color(0xFF168AAD);
  final Color sidebarColor = const Color(0xFF123B50);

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

  void _selectMenu(String menu) {
    setState(() {
      _selectedMenu = menu;
    });
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
        (route) => false,
      );
    }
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
          content: Text('Pesanan berhasil diubah menjadi $status.'),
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

  // SIDEBAR KIRI - SUDAH DIPERBAIKI

  Widget _buildSidebar() {
    return Container(
      width: 235,
      color: sidebarColor,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 28, 16, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.cleaning_services,
                    color: Colors.white,
                    size: 30,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'MadanClean',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(24, 5, 16, 25),
              child: Text(
                'ADMIN PANEL',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
            ),

            _buildMenuItem('Dashboard', Icons.dashboard_outlined),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Divider(color: Colors.white24),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 16, 10),
              child: Text(
                'MANAJEMEN PESANAN',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            _buildMenuItem(
              'Semua Pesanan',
              Icons.receipt_long_outlined,
            ),

            _buildMenuItem(
              'Menunggu',
              Icons.hourglass_empty,
            ),

            _buildMenuItem(
              'Diproses',
              Icons.cleaning_services_outlined,
            ),

            _buildMenuItem(
              'Selesai',
              Icons.check_circle_outline,
            ),

            _buildMenuItem(
              'Ditolak',
              Icons.cancel_outlined,
            ),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Divider(color: Colors.white24),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 16, 10),
              child: Text(
                'MANAJEMEN PENGGUNA',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            _buildMenuItem(
              'Manajemen Pengguna',
              Icons.people_outline,
            ),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Divider(color: Colors.white24),
            ),

            InkWell(
              onTap: _logout,
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: Colors.white,
                    ),
                    SizedBox(width: 14),
                    Text(
                      'Keluar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(String title, IconData icon) {
    final selected = _selectedMenu == title;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 3,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _selectMenu(title),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: selected ? primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 13),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // KART STATISTIK

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 14),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // GRAFIK STATISTIK PESANAN

  Widget _buildStatusChart({
    required int waiting,
    required int processing,
    required int completed,
    required int rejected,
  }) {
    final data = [
      {
        'label': 'Menunggu',
        'value': waiting,
        'color': Colors.orange,
      },
      {
        'label': 'Diproses',
        'value': processing,
        'color': Colors.blue,
      },
      {
        'label': 'Selesai',
        'value': completed,
        'color': Colors.green,
      },
      {
        'label': 'Ditolak',
        'value': rejected,
        'color': Colors.red,
      },
    ];

    final highestValue = data
        .map((item) => item['value'] as int)
        .fold<int>(
          0,
          (previous, value) =>
              value > previous ? value : previous,
        );

    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Grafik Statistik Pesanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Jumlah pesanan berdasarkan status',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: highestValue == 0
                      ? 5
                      : highestValue.toDouble() + 2,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(
                    enabled: true,
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  titlesData: FlTitlesData(
                    show: false,
                  ),
                  barGroups: List.generate(
                    data.length,
                    (index) {
                      final item = data[index];

                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: (item['value'] as int).toDouble(),
                            color: item['color'] as Color,
                            width: 30,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: data.map((item) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: item['color'] as Color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${item['label']} (${item['value']})',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // DASHBOARD KANAN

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

    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        const Text(
          'Dashboard Admin',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Selamat datang, ${widget.user['name'] ?? 'Admin'}!',
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 28),

        const Text(
          'Ringkasan Pesanan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.8,
          children: [
            _buildStatCard(
              title: 'Total Pesanan',
              value: total,
              icon: Icons.receipt_long,
              color: primaryColor,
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

        const SizedBox(height: 25),

        _buildStatusChart(
          waiting: waiting,
          processing: processing,
          completed: completed,
          rejected: rejected,
        ),

        const SizedBox(height: 30),

        const Text(
          'Pesanan Terbaru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        if (orders.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text('Belum ada pesanan masuk.'),
              ),
            ),
          )
        else
          ...orders.take(5).map(_buildOrderCard),
      ],
    );
  }

  // TOMBOL AKSI PESANAN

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
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Tandai Selesai'),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // KARTU DETAIL PESANAN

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
      elevation: 1,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order['service']?.toString() ?? '-',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: _getStatusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            const Text(
              'Informasi Pelanggan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 7),

            Text(
              'Nama: ${order['customer_name'] ?? 'Tidak diketahui'}',
            ),

            Text(
              'Email: ${order['customer_email'] ?? 'Tidak diketahui'}',
            ),

            const SizedBox(height: 15),

            const Text(
              'Informasi Pesanan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 7),

            Text('ID Pesanan: ${order['id']}'),
            Text('Alamat: ${order['address'] ?? '-'}'),
            Text('Tanggal: $formattedDate'),

            if ((order['notes']?.toString() ?? '').isNotEmpty)
              Text('Catatan: ${order['notes']}'),

            const SizedBox(height: 15),

            _buildActionButtons(order),
          ],
        ),
      ),
    );
  }

  // HALAMAN DAFTAR PESANAN

  Widget _buildOrderPage(
    List<Map<String, dynamic>> orders,
    String filter,
  ) {
    final filteredOrders = filter == 'Semua Pesanan'
        ? orders
        : orders
            .where((order) => order['status'] == filter)
            .toList();

    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        Text(
          filter,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Jumlah pesanan: ${filteredOrders.length}',
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 20),

        if (filteredOrders.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(35),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('Tidak ada pesanan pada kategori ini.'),
                ],
              ),
            ),
          )
        else
          ...filteredOrders.map(_buildOrderCard),
      ],
    );
  }

  // BUILD UTAMA

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),

      appBar: _selectedMenu == 'Manajemen Pengguna'
          ? null
          : AppBar(
              title: Text(
                _selectedMenu,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 1,
              actions: [
                IconButton(
                  onPressed: _refreshOrders,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Muat ulang data',
                ),
                const SizedBox(width: 12),
              ],
            ),

      body: Row(
        children: [
          _buildSidebar(),

          Expanded(
            child: _selectedMenu == 'Manajemen Pengguna'
                ? const UsersScreen()
                : FutureBuilder<List<Map<String, dynamic>>>(
                    future: _ordersFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Terjadi kesalahan: ${snapshot.error}',
                          ),
                        );
                      }

                      final orders = snapshot.data ?? [];

                      if (_selectedMenu == 'Dashboard') {
                        return _buildDashboard(orders);
                      }

                      return _buildOrderPage(
                        orders,
                        _selectedMenu,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
