import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/car_model.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/custom_text_field.dart';
import 'payment_screen.dart';

class CarDetailScreen extends StatefulWidget {
  final CarModel car;
  const CarDetailScreen({super.key, required this.car});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  DateTimeRange? _selectedDateRange;
  bool _isLoading = false;
  double _totalCost = 0;
  
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.car.location != null) {
      _pickupController.text = widget.car.location!;
      _returnController.text = widget.car.location!;
    }
  }

  void _calculateTotal() {
    if (_selectedDateRange != null) {
      final days = _selectedDateRange!.end.difference(_selectedDateRange!.start).inDays;
      _totalCost = days > 0 ? days * widget.car.pricePerDay : widget.car.pricePerDay;
    } else {
      _totalCost = 0;
    }
    setState(() {});
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _selectedDateRange,
    );
    if (picked != null) {
      setState(() => _selectedDateRange = picked);
      _calculateTotal();
    }
  }

  Future<void> _bookNow() async {
    if (_selectedDateRange == null) {
      _showSnackbar('Pilih tanggal sewa terlebih dahulu', Colors.orange);
      return;
    }
    if (_pickupController.text.trim().isEmpty) {
      _showSnackbar('Isi lokasi penjemputan', Colors.orange);
      return;
    }
    if (_returnController.text.trim().isEmpty) {
      _showSnackbar('Isi lokasi pengembalian', Colors.orange);
      return;
    }

    final token = await AuthService.getToken();
    if (token == null) {
      _showSnackbar('Silakan login terlebih dahulu', Colors.red);
      return;
    }

    final days = _selectedDateRange!.end.difference(_selectedDateRange!.start).inDays;
    final total = days > 0 ? days * widget.car.pricePerDay : widget.car.pricePerDay;

    setState(() => _isLoading = true);
    try {
      final booking = await BookingService.createBooking(
        carId: widget.car.id!,
        startDate: _selectedDateRange!.start,
        endDate: _selectedDateRange!.end,
        totalPrice: total,
        pickupLocation: _pickupController.text.trim(),
        returnLocation: _returnController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(bookingId: booking.id!, amount: total),
        ),
      );
    } catch (e) {
      _showSnackbar(e.toString().replaceAll('Exception: ', ''), Colors.red);
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _returnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(widget.car.name),
        backgroundColor: const Color(0xFF36ADA3),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Membuat pesanan...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade200,
                      image: widget.car.images.isNotEmpty
                          ? DecorationImage(image: NetworkImage(widget.car.images.first), fit: BoxFit.cover)
                          : null,
                    ),
                    child: widget.car.images.isEmpty ? const Icon(Icons.directions_car, size: 80) : null,
                  ),
                  const SizedBox(height: 16),
                  Text(widget.car.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('${widget.car.brand} • ${widget.car.type.toUpperCase()}', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _infoChip(Icons.person, '${widget.car.seats} kursi'),
                      const SizedBox(width: 8),
                      _infoChip(Icons.settings, widget.car.transmission == 'automatic' ? 'AT' : 'MT'),
                      const SizedBox(width: 8),
                      _infoChip(Icons.local_gas_station, widget.car.fuel),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Rp ${_formatPrice(widget.car.pricePerDay)} / hari',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF36ADA3)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Pilih Tanggal Sewa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectDateRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range),
                          const SizedBox(width: 12),
                          Text(
                            _selectedDateRange == null
                                ? 'Pilih tanggal mulai dan selesai'
                                : '${DateFormat('dd MMM yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Lokasi Penjemputan',
                    controller: _pickupController,
                    prefixIcon: Icons.location_on,
                    validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                  ),
                  CustomTextField(
                    label: 'Lokasi Pengembalian',
                    controller: _returnController,
                    prefixIcon: Icons.location_on,
                    validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                  ),
                  CustomTextField(
                    label: 'Catatan (opsional)',
                    controller: _notesController,
                    maxLines: 2,
                    prefixIcon: Icons.note,
                  ),
                  if (_selectedDateRange != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Total: Rp ${_formatPrice(_totalCost)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _bookNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF36ADA3),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Sewa Sekarang', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(label)]),
    );
  }

  String _formatPrice(double price) {
    final str = price.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      count++;
      result = str[i] + result;
      if (count % 3 == 0 && i != 0) result = '.$result';
    }
    return result;
  }
}