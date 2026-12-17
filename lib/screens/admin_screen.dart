
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../database/database_helper.dart';
import 'users_screen.dart';
import 'admin_services_screen.dart';
import 'reports_screen.dart';
import 'promo_screen.dart';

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
  late Future<List<Map<String, dynamic>>> _notificationsFuture;

  bool _isUpdating = false;
  bool _isMarkingNotifications = false;

  String _selectedMenu = 'Dashboard';

  final Color primaryColor = const Color(0xFF168AAD);
  final Color sidebarColor = const Color(0xFF123B50);

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _loadNotifications();
  }

  void _loadOrders() {
    _ordersFuture = DatabaseHelper.instance.getBookings();
  }

  void _loadNotifications() {
    _notificationsFuture =
        DatabaseHelper.instance.getAdminNotifications();
  }

  Future<void> _refreshOrders() async {
    setState(() {
      _loadOrders();
      _loadNotifications();
    });

    await Future.wait([
      _ordersFuture,
      _notificationsFuture,
    ]);
  }

  Future<void> _refreshNotifications() async {
    setState(() {
      _loadNotifications();
    });

    await _notificationsFuture;
  }

  void _selectMenu(String menu) {
    setState(() {
      _selectedMenu = menu;

      if (menu == 'Notifikasi') {
        _loadNotifications();
      }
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
        _loadNotifications();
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

  // NOTIFIKASI ADMIN

  Future<void> _markNotificationAsRead(int id) async {
    try {
      await DatabaseHelper.instance.markNotificationAsRead(id);

      if (!mounted) return;

      setState(() {
        _loadNotifications();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui notifikasi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _markAllNotificationsAsRead() async {
    if (_isMarkingNotifications) return;

    setState(() {
      _isMarkingNotifications = true;
    });

    try {
      await DatabaseHelper.instance.markAllAdminNotificationsAsRead();

      if (!mounted) return;

      setState(() {
        _loadNotifications();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua notifikasi sudah dibaca.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui notifikasi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingNotifications = false;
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

  String _formatNotificationDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  // SIDEBAR KIRI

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

            _buildMenuItem(
              'Notifikasi',
              Icons.notifications_outlined,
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

            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 16, 10),
              child: Text(
                'MANAJEMEN LAYANAN',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            _buildMenuItem(
              'Manajemen Layanan',
              Icons.cleaning_services_outlined,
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
                'MANAJEMEN PROMO',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            _buildMenuItem(
              'Manajemen Promo',
              Icons.local_offer_outlined,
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
                'LAPORAN',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            _buildMenuItem(
              'Laporan Pesanan',
              Icons.bar_chart_outlined,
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
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),

              if (title == 'Notifikasi')
                FutureBuilder<int>(
                  future: DatabaseHelper.instance
                      .getUnreadAdminNotificationsCount(),
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;

                    if (count <= 0) {
                      return const SizedBox.shrink();
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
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

  // DASHBOARD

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

  // HALAMAN NOTIFIKASI

  Widget _buildNotificationPage() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _notificationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat notifikasi: ${snapshot.error}',
            ),
          );
        }

        final notifications = snapshot.data ?? [];

        final unreadCount = notifications
            .where((item) => item['is_read'] == 0)
            .length;

        return ListView(
          padding: const EdgeInsets.all(25),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Notifikasi Admin',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: _refreshNotifications,
                  tooltip: 'Muat ulang',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              '${notifications.length} notifikasi • $unreadCount belum dibaca',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 18),

            if (unreadCount > 0)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _isMarkingNotifications
                      ? null
                      : _markAllNotificationsAsRead,
                  icon: const Icon(Icons.done_all),
                  label: const Text('Tandai semua dibaca'),
                ),
              ),

            const SizedBox(height: 12),

            if (notifications.isEmpty)
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(35),
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 60,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Belum ada notifikasi.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Notifikasi pesanan baru akan muncul di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...notifications.map(_buildNotificationCard),
          ],
        );
      },
    );
  }

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
  ) {
    final isRead = notification['is_read'] == 1;

    final title =
        notification['title']?.toString() ?? 'Notifikasi';

    final message =
        notification['message']?.toString() ?? '';

    final createdAt = _formatNotificationDate(
      notification['created_at'],
    );

    final id = notification['id'] as int;

    return Card(
      elevation: 1,
      color: isRead ? Colors.white : const Color(0xFFEAF7FC),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isRead
            ? null
            : () => _markNotificationAsRead(id),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: primaryColor,
                  size: 23,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),

                        if (!isRead)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 13,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          createdAt,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),

                        const Spacer(),

                        if (!isRead)
                          const Text(
                            'Ketuk untuk dibaca',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF168AAD),
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else
                          const Text(
                            'Sudah dibaca',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
                    color: _getStatusColor(status).withValues(alpha: 0.12),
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
    final isManagementPage =
        _selectedMenu == 'Manajemen Pengguna' ||
        _selectedMenu == 'Manajemen Layanan' ||
        _selectedMenu == 'Laporan Pesanan' ||
        _selectedMenu == 'Manajemen Promo';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),

      appBar: isManagementPage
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
                if (_selectedMenu != 'Notifikasi')
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          _selectMenu('Notifikasi');
                        },
                        icon: const Icon(
                          Icons.notifications_outlined,
                        ),
                        tooltip: 'Notifikasi',
                      ),

                      Positioned(
                        right: 8,
                        top: 7,
                        child: FutureBuilder<int>(
                          future: DatabaseHelper.instance
                              .getUnreadAdminNotificationsCount(),
                          builder: (context, snapshot) {
                            final count = snapshot.data ?? 0;

                            if (count <= 0) {
                              return const SizedBox.shrink();
                            }

                            return Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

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
                : _selectedMenu == 'Manajemen Layanan'
                    ? const AdminServicesScreen()
                    : _selectedMenu == 'Laporan Pesanan'
                        ? const ReportsScreen()
                        : _selectedMenu == 'Manajemen Promo'
                            ? const PromoScreen()
                            : _selectedMenu == 'Notifikasi'
                                ? _buildNotificationPage()
                                : FutureBuilder<
                                    List<Map<String, dynamic>>>(
                                    future: _ordersFuture,
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Center(
                                          child:
                                              CircularProgressIndicator(),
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
