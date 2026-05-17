import 'package:flutter/material.dart';
import '../../services/car_service.dart';
import '../../models/car_model.dart';
import '../../widgets/car_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../screens/user/car_detail_screen.dart';
import '../../services/auth_service.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/user/my_bookings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _error = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCars();
  }

  Future<void> _fetchCars([String? query]) async {
    setState(() => _isLoading = true);
    try {
      final cars = await CarService.getCars(search: query);
      setState(() => _cars = cars);
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Keluar')),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Mobil'),
        backgroundColor: const Color(0xFF36ADA3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBookingsScreen())), icon: const Icon(Icons.history)),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari mobil...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _fetchCars();
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: _fetchCars,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: 'Memuat mobil...')
                : _error.isNotEmpty
                    ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(_error), ElevatedButton(onPressed: () => _fetchCars(), child: const Text('Coba Lagi'))]))
                    : _cars.isEmpty
                        ? const Center(child: Text('Tidak ada mobil'))
                        : RefreshIndicator(
                            onRefresh: () => _fetchCars(),
                            child: ListView.builder(
                              itemCount: _cars.length,
                              itemBuilder: (context, index) {
                                final car = _cars[index];
                                return CarCard(
                                  car: car,
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(car: car))),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}