import 'package:flutter/material.dart';
import '../../services/payment_service.dart';
import '../../models/payment_model.dart';
import '../../widgets/loading_indicator.dart';

class VerifyPaymentsScreen extends StatefulWidget {
  const VerifyPaymentsScreen({super.key});

  @override
  State<VerifyPaymentsScreen> createState() => _VerifyPaymentsScreenState();
}

class _VerifyPaymentsScreenState extends State<VerifyPaymentsScreen> {
  List<PaymentModel> _payments = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    setState(() => _isLoading = true);
    try {
      final payments = await PaymentService.getAllPayments();
      setState(() => _payments = payments.where((p) => p.status == 'pending').toList());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyPayment(PaymentModel payment) async {
    try {
      await PaymentService.verifyPayment(payment.id!);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran diverifikasi'), backgroundColor: Colors.green));
      _fetchPayments();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Pembayaran'), backgroundColor: const Color(0xFF36ADA3), foregroundColor: Colors.white),
      body: _isLoading
          ? const LoadingIndicator()
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _payments.isEmpty
                  ? const Center(child: Text('Tidak ada pembayaran yang menunggu verifikasi'))
                  : ListView.builder(
                      itemCount: _payments.length,
                      itemBuilder: (context, index) {
                        final p = _payments[index];
                        return Card(
                          margin: const EdgeInsets.all(8),
                          child: ListTile(
                            title: Text('Payment Code: ${p.paymentCode}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Booking ID: ${p.bookingId}'), // ✅ aman
                                Text('Jumlah: Rp ${p.amount.toStringAsFixed(0)}'),
                                Text('Metode: ${p.method}'),
                                if (p.bankName != null) Text('Bank: ${p.bankName}'),
                              ],
                            ),
                            trailing: ElevatedButton(
                              onPressed: () => _verifyPayment(p),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              child: const Text('Verifikasi'),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}