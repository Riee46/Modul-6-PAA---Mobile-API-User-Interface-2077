import 'package:flutter/material.dart';
import '../../services/review_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_indicator.dart';

class ReviewScreen extends StatefulWidget {
  final String bookingId;
  const ReviewScreen({super.key, required this.bookingId});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isLoading = false;

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tulis komentar terlebih dahulu'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ReviewService.createReview(
        bookingId: widget.bookingId,
        rating: _rating,
        comment: _commentController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Terima kasih atas ulasannya!'), backgroundColor: Colors.green));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Ulasan'), backgroundColor: const Color(0xFF36ADA3), foregroundColor: Colors.white),
      body: _isLoading
          ? const LoadingIndicator()
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text('Rating', style: TextStyle(fontSize: 18)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(index < _rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 40),
                        onPressed: () => setState(() => _rating = index + 1),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(label: 'Komentar', controller: _commentController, maxLines: 5),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _submitReview,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF36ADA3), padding: const EdgeInsets.symmetric(vertical: 16), minimumSize: const Size(double.infinity, 0)),
                    child: const Text('Kirim Ulasan', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
    );
  }
}