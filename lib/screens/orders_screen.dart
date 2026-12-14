
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class OrdersScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const OrdersScreen({
    super.key,
    required this.user,
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;
  late Future<List<Map<String, dynamic>>> _notificationsFuture;

  final Color primaryColor = const Color(0xFF168AAD);

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _loadNotifications();
  }

  void _loadOrders() {
    _ordersFuture = DatabaseHelper.instance.getBookingsByUser(
      widget.user['id'] as int,
    );
  }

  void _loadNotifications() {
    _notificationsFuture =
        DatabaseHelper.instance.getUserNotifications(
      widget.user['id'] as int,
    );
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
    setState(_loadNotifications);
    await _notificationsFuture;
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

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatNotificationDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  // ==========================================
  // NOTIFIKASI PELANGGAN
  // ==========================================

  Future<void> _markNotificationAsRead(int id) async {
    try {
      await DatabaseHelper.instance.markNotificationAsRead(id);

      if (!mounted) return;
      setState(_loadNotifications);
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
    try {
      await DatabaseHelper.instance.markAllUserNotificationsAsRead(
        widget.user['id'] as int,
      );

      if (!mounted) return;
      setState(_loadNotifications);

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
    }
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: Color(0xFFF4F7FA),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Notifikasi Saya',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            await _refreshNotifications();
                            if (context.mounted) {
                              setSheetState(() {});
                            }
                          },
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _notificationsFuture,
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
                              'Gagal memuat notifikasi: ${snapshot.error}',
                            ),
                          );
                        }

                        final notifications = snapshot.data ?? [];

                        final unreadCount = notifications
                            .where((item) => item['is_read'] == 0)
                            .length;

                        if (notifications.isEmpty) {
                          return const Center(
                            child: Text('Belum ada notifikasi.'),
                          );
                        }

                        return Column(
                          children: [
                            if (unreadCount > 0)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    await _markAllNotificationsAsRead();
                                    if (context.mounted) {
                                      setSheetState(() {});
                                    }
                                  },
                                  icon: const Icon(Icons.done_all),
                                  label: const Text('Tandai semua dibaca'),
                                ),
                              ),
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                itemCount: notifications.length,
                                itemBuilder: (context, index) {
                                  final item = notifications[index];
                                  final isRead = item['is_read'] == 1;
                                  final id = item['id'] as int;

                                  return Card(
                                    color: isRead
                                        ? Colors.white
                                        : const Color(0xFFEAF7FC),
                                    child: ListTile(
                                      leading: Icon(
                                        Icons.notifications_active,
                                        color: primaryColor,
                                      ),
                                      title: Text(
                                        item['title']?.toString() ??
                                            'Notifikasi',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['message']?.toString() ?? '',
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            _formatNotificationDate(
                                              item['created_at'],
                                            ),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            isRead
                                                ? 'Sudah dibaca'
                                                : 'Ketuk untuk menandai sudah dibaca',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isRead
                                                  ? Colors.green
                                                  : primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: isRead
                                          ? null
                                          : const Icon(
                                              Icons.circle,
                                              color: Colors.red,
                                              size: 10,
                                            ),
                                      onTap: isRead
                                          ? null
                                          : () async {
                                              await _markNotificationAsRead(
                                                id,
                                              );
                                              if (context.mounted) {
                                                setSheetState(() {});
                                              }
                                            },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================
  // FORM RATING DAN ULASAN
  // ==========================================

  Future<void> _showReviewDialog(
    Map<String, dynamic> order,
  ) async {
    int rating = 5;
    bool isSaving = false;

    final commentController = TextEditingController();

    final bookingId = order['id'] as int;
    final userId = widget.user['id'] as int;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Beri Rating & Ulasan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      order['service']?.toString() ?? 'Layanan MadanClean',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Bagaimana pengalaman layanan kamu?'),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starNumber = index + 1;

                        return IconButton(
                          onPressed: isSaving
                              ? null
                              : () {
                                  setDialogState(() {
                                    rating = starNumber;
                                  });
                                },
                          icon: Icon(
                            starNumber <= rating
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 34,
                          ),
                        );
                      }),
                    ),
                    Text(
                      '$rating dari 5 bintang',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: commentController,
                      enabled: !isSaving,
                      maxLines: 4,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Komentar atau ulasan',
                        hintText: 'Ceritakan pengalaman kamu...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            await DatabaseHelper.instance.addReview(
                              bookingId: bookingId,
                              userId: userId,
                              rating: rating,
                              review: commentController.text.trim(),
                            );

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);

                            if (!mounted) return;
                            await _refreshOrders();

                            if (!mounted) return;

                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Terima kasih! Rating dan ulasan berhasil dikirim.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              isSaving = false;
                            });

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Gagal mengirim ulasan: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim Ulasan'),
                ),
              ],
            );
          },
        );
      },
    );

    commentController.dispose();
  }

  // ==========================================
  // STATUS RATING PESANAN
  // ==========================================

  Widget _buildReviewSection(Map<String, dynamic> order) {
    final bookingId = order['id'] as int;

    return FutureBuilder<bool>(
      future: DatabaseHelper.instance.hasReviewed(bookingId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 12),
            child: LinearProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              'Tidak dapat memeriksa status ulasan.',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final hasReviewed = snapshot.data ?? false;

        if (hasReviewed) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ulasan sudah diberikan. Terima kasih!',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 14),
          child: ElevatedButton.icon(
            onPressed: () => _showReviewDialog(order),
            icon: const Icon(Icons.star),
            label: const Text('Beri Rating & Ulasan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // KARTU PESANAN
  // ==========================================

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? 'Menunggu';
    final formattedDate = _formatDate(order['booking_date']);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFD9F0F5),
                  child: Icon(
                    Icons.cleaning_services,
                    color: Color(0xFF168AAD),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    order['service']?.toString() ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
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
            Text('ID Pesanan: ${order['id']}'),
            const SizedBox(height: 6),
            Text('Alamat: ${order['address'] ?? '-'}'),
            const SizedBox(height: 6),
            Text('Tanggal: $formattedDate'),
            if ((order['notes']?.toString() ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Catatan: ${order['notes']}'),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 17,
                  color: _getStatusColor(status),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    status == 'Menunggu'
                        ? 'Pesanan sedang menunggu konfirmasi admin.'
                        : status == 'Diproses'
                            ? 'Pesanan sedang diproses.'
                            : status == 'Selesai'
                                ? 'Pesanan telah selesai.'
                                : status == 'Ditolak'
                                    ? 'Pesanan tidak dapat diproses.'
                                    : 'Status pesanan diperbarui.',
                    style: TextStyle(
                      color: _getStatusColor(status),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (status == 'Selesai') _buildReviewSection(order),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          FutureBuilder<int>(
            future: DatabaseHelper.instance.getUnreadUserNotificationsCount(
              widget.user['id'] as int,
            ),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;

              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    onPressed: _showNotifications,
                    icon: const Icon(Icons.notifications_outlined),
                    tooltip: 'Notifikasi',
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 7,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 17,
                          minHeight: 17,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            count > 99 ? '99+' : '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            onPressed: _refreshOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang pesanan',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshOrders,
        child: FutureBuilder<List<Map<String, dynamic>>>(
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
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.receipt_long,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada pesanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Pesanan yang kamu buat akan muncul di sini.',
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return _buildOrderCard(orders[index]);
              },
            );
          },
        ),
      ),
    );
  }
}
