
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Future<Map<String, dynamic>>? _summaryFuture;
  Future<List<Map<String, dynamic>>>? _historyFuture;
  Future<List<Map<String, dynamic>>>? _dateFuture;

  final Color primaryColor = const Color(0xFF168AAD);

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    setState(() {
      _summaryFuture =
          DatabaseHelper.instance.getBookingReportSummary();

      _historyFuture =
          DatabaseHelper.instance.getBookingReportHistory();

      _dateFuture =
          DatabaseHelper.instance.getBookingReportByDate();
    });
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  String _currency(dynamic value) {
    final number = _toInt(value);
    final text = number.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);

      final remaining = text.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _summaryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat ringkasan laporan.');
        }

        final data = snapshot.data ?? {};

        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 850
                ? 3
                : constraints.maxWidth > 500
                    ? 2
                    : 1;

            final cards = [
              _buildStatCard(
                'Total Pesanan',
                '${_toInt(data['total_pesanan'])}',
                Icons.shopping_bag_outlined,
                Colors.blue,
              ),
              _buildStatCard(
                'Menunggu',
                '${_toInt(data['menunggu'])}',
                Icons.hourglass_empty,
                Colors.orange,
              ),
              _buildStatCard(
                'Diproses',
                '${_toInt(data['diproses'])}',
                Icons.cleaning_services_outlined,
                Colors.purple,
              ),
              _buildStatCard(
                'Selesai',
                '${_toInt(data['selesai'])}',
                Icons.check_circle_outline,
                Colors.green,
              ),
              _buildStatCard(
                'Ditolak / Dibatalkan',
                '${_toInt(data['dibatalkan'])}',
                Icons.cancel_outlined,
                Colors.red,
              ),
              _buildStatCard(
                'Total Pendapatan',
                _currency(data['total_pendapatan']),
                Icons.payments_outlined,
                primaryColor,
              ),
            ];

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: columns == 1 ? 3.2 : 2.2,
              children: cards,
            );
          },
        );
      },
    );
  }

  Widget _buildChart() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _dateFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat grafik.');
        }

        final data = snapshot.data ?? [];

        if (data.isEmpty) {
          return const SizedBox(
            height: 160,
            child: Center(
              child: Text('Belum ada data untuk grafik.'),
            ),
          );
        }

        final chartData = data.take(7).toList().reversed.toList();

        final values = chartData
            .map((item) => _toInt(item['pendapatan']).toDouble())
            .toList();

        final maxValue = values.fold<double>(
          0,
          (previous, value) =>
              value > previous ? value : previous,
        );

        return SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              maxY: maxValue <= 0 ? 100 : maxValue * 1.2,
              alignment: BarChartAlignment.spaceAround,
              gridData: const FlGridData(show: true),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 45,
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();

                      if (index < 0 ||
                          index >= chartData.length) {
                        return const SizedBox();
                      }

                      final date =
                          chartData[index]['booking_date']
                              .toString();

                      final label = date.length >= 10
                          ? date.substring(5, 10)
                          : date;

                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          label,
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(
                chartData.length,
                (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: values[index],
                        color: primaryColor,
                        width: 22,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistory() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat riwayat pesanan.');
        }

        final bookings = snapshot.data ?? [];

        if (bookings.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: Text('Belum ada riwayat pesanan.'),
            ),
          );
        }

        return Column(
          children: bookings.map((booking) {
            final status =
                booking['status']?.toString() ?? '-';

            Color statusColor = Colors.orange;

            if (status.toLowerCase() == 'selesai') {
              statusColor = Colors.green;
            } else if (status.toLowerCase() == 'diproses') {
              statusColor = Colors.purple;
            } else if (status.toLowerCase() == 'ditolak' ||
                status.toLowerCase() == 'dibatalkan') {
              statusColor = Colors.red;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking['service']?.toString() ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Text(
                        '#${booking['id']}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pelanggan: ${booking['customer_name'] ?? 'Pengguna tidak tersedia'}',
                  ),
                  Text(
                    'Tanggal: ${booking['booking_date'] ?? '-'}',
                  ),
                  Text(
                    'Alamat: ${booking['address'] ?? '-'}',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currency(booking['price']),
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Laporan Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadReports,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh laporan',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadReports();
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Ringkasan Laporan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            _buildSummary(),
            const SizedBox(height: 28),
            const Text(
              'Grafik Pendapatan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: _buildChart(),
            ),
            const SizedBox(height: 28),
            const Text(
              'Riwayat Pesanan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            _buildHistory(),
          ],
        ),
      ),
    );
  }
}
