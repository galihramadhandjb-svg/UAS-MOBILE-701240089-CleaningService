
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    this.selectedService,
    required this.user,
  });

  final String? selectedService;
  final Map<String, dynamic> user;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedService;
  DateTime? _selectedDate;
  int? _selectedPromoId;

  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _promos = [];

  bool _isSubmitting = false;
  bool _isLoading = true;

  final Color primaryColor = const Color(0xFF168AAD);

  @override
  void initState() {
    super.initState();
    _selectedService = widget.selectedService;
    _loadData();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final services =
          await DatabaseHelper.instance.getServices();

      final promos =
          await DatabaseHelper.instance.getActivePromos();

      if (!mounted) return;

      setState(() {
        _services = services;
        _promos = promos;
        _isLoading = false;

        // Pastikan layanan awal memang tersedia.
        if (_selectedService != null &&
            !_services.any(
              (service) =>
                  service['name'] == _selectedService,
            )) {
          _selectedService = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Map<String, dynamic>? get _selectedServiceData {
    for (final service in _services) {
      if (service['name'] == _selectedService) {
        return service;
      }
    }
    return null;
  }

  Map<String, dynamic>? get _selectedPromo {
    for (final promo in _promos) {
      if (promo['id'] == _selectedPromoId) {
        return promo;
      }
    }
    return null;
  }

  int get _originalPrice {
    final service = _selectedServiceData;

    if (service == null) return 0;

    return (service['price'] as num).toInt();
  }

  int get _discountPercent {
    final promo = _selectedPromo;

    if (promo == null) return 0;

    return (promo['discount_percent'] as num).toInt();
  }

  int get _discountAmount {
    return (_originalPrice * _discountPercent / 100).round();
  }

  int get _finalPrice {
    return _originalPrice - _discountAmount;
  }

  String _formatRupiah(int value) {
    final text = value.toString();
    final result = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      result.write(text[i]);

      final remaining = text.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }

  Future<void> _chooseDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 90),
      ),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal layanan.'),
        ),
      );
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await DatabaseHelper.instance.createBooking({
        'user_id': widget.user['id'],
        'service': _selectedService!,
        'address': _addressController.text.trim(),
        'booking_date': _selectedDate!.toIso8601String(),
        'notes': _notesController.text.trim(),
        'status': 'Menunggu',
        'promo_id': _selectedPromoId,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pesanan berhasil dikirim. Menunggu persetujuan Admin.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      _formKey.currentState!.reset();
      _addressController.clear();
      _notesController.clear();

      setState(() {
        _selectedService = null;
        _selectedPromoId = null;
        _selectedDate = null;
      });

      await _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pesanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildPriceSummary() {
    if (_selectedServiceData == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primaryColor.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Pembayaran',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Harga layanan'),
              Text(_formatRupiah(_originalPrice)),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Diskon ($_discountPercent%)',
                style: const TextStyle(
                  color: Colors.green,
                ),
              ),
              Text(
                '- ${_formatRupiah(_discountAmount)}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total pembayaran',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                _formatRupiah(_finalPrice),
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Pesanan'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Formulir Pemesanan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Lengkapi informasi berikut untuk memesan layanan.',
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Pilih Layanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedService,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Pilih layanan cleaning',
                      ),
                      items: _services.map((service) {
                        final name = service['name'] as String;
                        final price =
                            (service['price'] as num).toInt();

                        return DropdownMenuItem<String>(
                          value: name,
                          child: Text(
                            '$name - ${_formatRupiah(price)}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedService = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Silakan pilih layanan.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Pilih Promo',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<int?>(
                      initialValue: _selectedPromoId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_offer),
                        hintText: 'Pilih promo (opsional)',
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Tanpa promo'),
                        ),
                        ..._promos.map((promo) {
                          final id =
                              (promo['id'] as num).toInt();
                          final percent =
                              promo['discount_percent'];

                          return DropdownMenuItem<int?>(
                            value: id,
                            child: Text(
                              '${promo['name']} - Diskon $percent%',
                            ),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedPromoId = value;
                        });
                      },
                    ),

                    if (_promos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Belum ada promo aktif saat ini.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),

                    if (_selectedPromo != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_selectedPromo!['name']}: '
                          '${_selectedPromo!['description']}',
                          style: const TextStyle(
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    _buildPriceSummary(),

                    const SizedBox(height: 20),

                    const Text(
                      'Alamat Lengkap',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _addressController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Masukkan alamat lengkap',
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Alamat wajib diisi.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Tanggal Layanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    InkWell(
                      onTap: _chooseDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_month),
                        ),
                        child: Text(
                          _selectedDate == null
                              ? 'Pilih tanggal layanan'
                              : '${_selectedDate!.day}/'
                                  '${_selectedDate!.month}/'
                                  '${_selectedDate!.year}',
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Catatan Tambahan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Catatan (opsional)',
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : _submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Kirim Pesanan',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
