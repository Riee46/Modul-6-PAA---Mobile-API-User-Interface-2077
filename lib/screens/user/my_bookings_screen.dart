import 'package:flutter/material.dart';
import '../../services/booking_service.dart';
import '../../models/booking_model.dart';
import '../../widgets/loading_indicator.dart';
import 'payment_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() => _isLoading = true);
    try {
      final bookings = await BookingService.getMyBookings();
      setState(() => _bookings = bookings);
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _continuePayment(BookingModel booking) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(bookingId: booking.id!, amount: booking.totalPrice)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan'), backgroundColor: const Color(0xFF36ADA3), foregroundColor: Colors.white),
      body: _isLoading
          ? const LoadingIndicator()
          : _error.isNotEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(_error), ElevatedButton(onPressed: _fetchBookings, child: const Text('Coba Lagi'))]))
              : _bookings.isEmpty
                  ? const Center(child: Text('Belum ada pesanan'))
                  : ListView.builder(
                      itemCount: _bookings.length,
                      itemBuilder: (context, index) {
                        final booking = _bookings[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.calendar_today),
                            title: Text('Booking ID: ${booking.id?.substring(0, 6)}...'),
                            subtitle: Text('${booking.formattedStartDate} - ${booking.formattedEndDate} | Total: Rp ${booking.totalPrice.toStringAsFixed(0)} | Status: ${booking.status}'),
                            trailing: booking.status == 'pending' && booking.paymentStatus == 'unpaid'
                                ? ElevatedButton(
                                    onPressed: () => _continuePayment(booking),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    child: const Text('Bayar'),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
    );
  }
}