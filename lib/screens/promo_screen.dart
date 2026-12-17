
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class PromoScreen extends StatefulWidget {
  const PromoScreen({super.key});

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen> {
  late Future<List<Map<String, dynamic>>> _promosFuture;

  final Color primaryColor = const Color(0xFF168AAD);

  @override
  void initState() {
    super.initState();
    _loadPromos();
  }

  void _loadPromos() {
    _promosFuture = DatabaseHelper.instance.getPromos();
  }

  Future<void> _refreshPromos() async {
    setState(() {
      _loadPromos();
    });
    await _promosFuture;
  }

  String _formatDate(String? value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value);
    if (date == null) return '-';

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _showPromoDialog({
    Map<String, dynamic>? promo,
  }) async {
    final isEditing = promo != null;

    final nameController = TextEditingController(
      text: promo?['name']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: promo?['description']?.toString() ?? '',
    );

    final discountController = TextEditingController(
      text: promo?['discount_percent']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              isEditing ? 'Edit Promo' : 'Tambah Promo',
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Promo',
                        prefixIcon: Icon(Icons.local_offer_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama promo wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Promo',
                        prefixIcon: Icon(Icons.description_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Deskripsi promo wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: discountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Diskon (%)',
                        prefixIcon: Icon(Icons.percent),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final discount = int.tryParse(value ?? '');

                        if (discount == null ||
                            discount < 1 ||
                            discount > 100) {
                          return 'Masukkan diskon 1 sampai 100';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;

                  final discount = int.parse(
                    discountController.text.trim(),
                  );

                  final navigator = Navigator.of(dialogContext);
                  final messenger = ScaffoldMessenger.of(context);

                  try {
                    if (isEditing) {
                      await DatabaseHelper.instance.updatePromo(
                        id: promo['id'] as int,
                        name: nameController.text,
                        description: descriptionController.text,
                        discountPercent: discount,
                      );
                    } else {
                      await DatabaseHelper.instance.addPromo(
                        name: nameController.text,
                        description: descriptionController.text,
                        discountPercent: discount,
                      );
                    }

                    if (!mounted || !dialogContext.mounted) return;

                    navigator.pop();

                    await _refreshPromos();

                    if (!mounted) return;

                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          isEditing
                              ? 'Promo berhasil diperbarui.'
                              : 'Promo berhasil ditambahkan.',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;

                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Gagal menyimpan promo: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: Text(isEditing ? 'Simpan' : 'Tambah'),
              ),
            ],
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      discountController.dispose();
    }
  }

  Future<void> _togglePromo(
    int id,
    bool isActive,
  ) async {
    try {
      await DatabaseHelper.instance.updatePromoStatus(
        id,
        isActive,
      );

      await _refreshPromos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActive
                ? 'Promo berhasil diaktifkan.'
                : 'Promo berhasil dinonaktifkan.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status promo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deletePromo(Map<String, dynamic> promo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Promo'),
        content: Text(
          'Apakah kamu yakin ingin menghapus promo "${promo['name']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await DatabaseHelper.instance.deletePromo(
        promo['id'] as int,
      );

      await _refreshPromos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promo berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus promo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPromoCard(Map<String, dynamic> promo) {
    final isActive = promo['is_active'] == 1;

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_offer,
                    color: Colors.orange,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo['name']?.toString() ?? '-',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        promo['description']?.toString() ?? '-',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${promo['discount_percent']}%',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            Row(
              children: [
                Icon(
                  isActive ? Icons.check_circle : Icons.pause_circle,
                  color: isActive ? Colors.green : Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Text(
                  isActive ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    color: isActive ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Dibuat: ${_formatDate(promo['created_at']?.toString())}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Status promo',
                  style: TextStyle(fontSize: 13),
                ),
                Switch(
                  value: isActive,
                  activeThumbColor: primaryColor,
                  onChanged: (value) {
                    _togglePromo(
                      promo['id'] as int,
                      value,
                    );
                  },
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit promo',
                  onPressed: () {
                    _showPromoDialog(promo: promo);
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus promo',
                  onPressed: () {
                    _deletePromo(promo);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          'Manajemen Promo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        actions: [
          IconButton(
            onPressed: _refreshPromos,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPromoDialog(),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Promo'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _promosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Terjadi kesalahan: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final promos = snapshot.data ?? [];

          if (promos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshPromos,
              child: ListView(
                children: const [
                  SizedBox(height: 130),
                  Icon(
                    Icons.local_offer_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'Belum ada promo.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Tekan Tambah Promo untuk membuat promo baru.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshPromos,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              children: [
                const Text(
                  'Daftar Promo',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Total promo: ${promos.length}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                ...promos.map(_buildPromoCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
