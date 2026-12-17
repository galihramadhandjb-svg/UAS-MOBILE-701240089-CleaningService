
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AdminServicesScreen extends StatefulWidget {
  const AdminServicesScreen({super.key});

  @override
  State<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends State<AdminServicesScreen> {
  late Future<List<Map<String, dynamic>>> _servicesFuture;

  bool _isSaving = false;

  final Color primaryColor = const Color(0xFF168AAD);

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  void _loadServices() {
    _servicesFuture = DatabaseHelper.instance.getServices();
  }

  Future<void> _refreshServices() async {
    setState(_loadServices);
    await _servicesFuture;
  }

  IconData _getServiceIcon(String? name) {
    switch (name) {
      case 'home':
        return Icons.home_outlined;
      case 'bed':
        return Icons.bed_outlined;
      case 'chair':
        return Icons.chair_outlined;
      case 'bath':
        return Icons.bathtub_outlined;
      default:
        return Icons.cleaning_services_outlined;
    }
  }

  String _formatPrice(dynamic price) {
    final value = int.tryParse(price.toString()) ?? 0;
    final formatted = value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  Future<void> _showServiceForm([
    Map<String, dynamic>? service,
  ]) async {
    final isEditing = service != null;

    final nameController = TextEditingController(
      text: service?['name']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: service?['description']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: service?['price']?.toString() ?? '',
    );

    String selectedIcon = service?['icon']?.toString() ?? 'cleaning';

    final formKey = GlobalKey<FormState>();

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Text(
                  isEditing ? 'Edit Layanan' : 'Tambah Layanan',
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Layanan',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.cleaning_services),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama layanan wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: descriptionController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Deskripsi',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.description_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Deskripsi wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga',
                              prefixText: 'Rp ',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: (value) {
                              final price = int.tryParse(
                                value?.trim() ?? '',
                              );

                              if (price == null || price <= 0) {
                                return 'Masukkan harga yang valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: selectedIcon,
                            decoration: const InputDecoration(
                              labelText: 'Ikon Layanan',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'home',
                                child: Text('Rumah'),
                              ),
                              DropdownMenuItem(
                                value: 'bed',
                                child: Text('Kamar'),
                              ),
                              DropdownMenuItem(
                                value: 'chair',
                                child: Text('Sofa'),
                              ),
                              DropdownMenuItem(
                                value: 'bath',
                                child: Text('Kamar Mandi'),
                              ),
                              DropdownMenuItem(
                                value: 'cleaning',
                                child: Text('Cleaning'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedIcon = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            final navigator = Navigator.of(dialogContext);
                            final messenger = ScaffoldMessenger.of(context);

                            setState(() {
                              _isSaving = true;
                            });

                            try {
                              final price = int.parse(
                                priceController.text.trim(),
                              );

                              if (isEditing) {
                                await DatabaseHelper.instance.updateService(
                                  id: service['id'] as int,
                                  name: nameController.text,
                                  description: descriptionController.text,
                                  price: price,
                                  icon: selectedIcon,
                                );
                              } else {
                                await DatabaseHelper.instance.addService(
                                  name: nameController.text,
                                  description: descriptionController.text,
                                  price: price,
                                  icon: selectedIcon,
                                );
                              }

                              if (!mounted || !dialogContext.mounted) {
                                return;
                              }

                              navigator.pop();

                              setState(_loadServices);

                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'Layanan berhasil diperbarui.'
                                        : 'Layanan berhasil ditambahkan.',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } catch (e) {
                              if (!mounted) return;

                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Gagal menyimpan layanan: $e',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _isSaving = false;
                                });
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'Simpan' : 'Tambah'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
    }
  }

  Future<void> _deleteService(Map<String, dynamic> service) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Layanan'),
        content: Text(
          'Yakin ingin menghapus layanan "${service['name']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await DatabaseHelper.instance.deleteService(
        service['id'] as int,
      );

      if (!mounted) return;

      setState(_loadServices);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Layanan berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus layanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildServiceCard(Map<String, dynamic> service) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFFE2F3F8),
              child: Icon(
                _getServiceIcon(service['icon']?.toString()),
                color: primaryColor,
                size: 27,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service['name']?.toString() ?? '-',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    service['description']?.toString() ?? '-',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatPrice(service['price']),
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showServiceForm(service);
                } else if (value == 'delete') {
                  _deleteService(service);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus'),
                    ],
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
          'Manajemen Layanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            onPressed: _refreshServices,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _servicesFuture,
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

          final services = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Layanan',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Kelola layanan yang tersedia di MadanClean.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showServiceForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cleaning_services_outlined,
                        color: primaryColor,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Total Layanan',
                        style: TextStyle(fontSize: 15),
                      ),
                      const Spacer(),
                      Text(
                        '${services.length}',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (services.isEmpty)
                const Card(
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(35),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 55,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text('Belum ada layanan.'),
                      ],
                    ),
                  ),
                )
              else
                ...services.map(_buildServiceCard),
            ],
          );
        },
      ),
    );
  }
}
