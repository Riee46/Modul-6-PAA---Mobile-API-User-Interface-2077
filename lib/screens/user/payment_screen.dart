import 'package:flutter/material.dart';
import '../../services/payment_service.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/custom_text_field.dart';

class PaymentScreen extends StatefulWidget {
  final String bookingId;
  final double amount;
  const PaymentScreen({super.key, required this.bookingId, required this.amount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'transfer_bank';
  bool _isLoading = false;
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController(); // field baru untuk nama pemilik rekening
  final _notesController = TextEditingController();

  Future<void> _submitPayment() async {
    FocusScope.of(context).unfocus();
    
    if (_selectedMethod == 'transfer_bank') {
      if (_bankNameController.text.trim().isEmpty) {
        _showSnackbar('Nama bank wajib diisi', Colors.orange);
        return;
      }
      if (_accountNumberController.text.trim().isEmpty) {
        _showSnackbar('Nomor rekening wajib diisi', Colors.orange);
        return;
      }
      if (_accountNameController.text.trim().isEmpty) {
        _showSnackbar('Nama pemilik rekening wajib diisi', Colors.orange);
        return;
      }
    }
    setState(() => _isLoading = true);
    try {
      await PaymentService.createPayment(
        bookingId: widget.bookingId,
        method: _selectedMethod,
        bankName: _selectedMethod == 'transfer_bank' ? _bankNameController.text.trim() : null,
        accountNumber: _selectedMethod == 'transfer_bank' ? _accountNumberController.text.trim() : null,
        accountName: _selectedMethod == 'transfer_bank' ? _accountNameController.text.trim() : null, // tambahkan
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );
      _showSnackbar('Pembayaran berhasil dikirim, menunggu verifikasi admin', Colors.green);
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      _showSnackbar(e.toString().replaceAll('Exception: ', ''), Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 🔥 Cegah bug keyboard
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: const Color(0xFF36ADA3),
        foregroundColor: Colors.white,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _isLoading
            ? const LoadingIndicator(message: 'Memproses pembayaran...')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.payment, size: 80, color: Color(0xFF36ADA3)),
                    const SizedBox(height: 24),
                    Text(
                      'Total: Rp ${widget.amount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    const Text('Metode Pembayaran', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedMethod,
                      items: const [
                        DropdownMenuItem(value: 'transfer_bank', child: Text('Transfer Bank')),
                        DropdownMenuItem(value: 'tunai', child: Text('Tunai (di tempat)')),
                      ],
                      onChanged: (val) => setState(() => _selectedMethod = val!),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (_selectedMethod == 'transfer_bank') ...[
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Nama Bank',
                        controller: _bankNameController,
                        prefixIcon: Icons.account_balance,
                      ),
                      CustomTextField(
                        label: 'Nomor Rekening',
                        controller: _accountNumberController,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.numbers,
                      ),
                      CustomTextField(
                        label: 'Nama Pemilik Rekening',
                        controller: _accountNameController,
                        prefixIcon: Icons.person,
                      ),
                    ],
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Catatan (opsional)',
                      controller: _notesController,
                      maxLines: 2,
                      prefixIcon: Icons.note,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _submitPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 0),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Konfirmasi Pembayaran',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}