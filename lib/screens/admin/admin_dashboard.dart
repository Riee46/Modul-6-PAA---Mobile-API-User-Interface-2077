import 'package:flutter/material.dart';
import '../../services/car_service.dart';
import '../../services/auth_service.dart';
import '../../models/car_model.dart';
import '../../widgets/car_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../screens/admin/car_form_screen.dart';
import '../../screens/admin/manage_bookings_screen.dart';
import '../../screens/admin/verify_payments_screen.dart';
import '../../screens/auth/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchCars();
  }

  Future<void> _fetchCars() async {
    setState(() => _isLoading = true);
    try {
      final cars = await CarService.getCars();
      setState(() => _cars = cars);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Mobil'),
        content: Text('Hapus ${car.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await CarService.deleteCar(car.id!);
        _fetchCars();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mobil dihapus'), backgroundColor: Colors.green));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFF36ADA3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageBookingsScreen())), icon: const Icon(Icons.book_online)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VerifyPaymentsScreen())), icon: const Icon(Icons.verified)),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : RefreshIndicator(
                  onRefresh: _fetchCars,
                  child: ListView.builder(
                    itemCount: _cars.length,
                    itemBuilder: (context, index) {
                      final car = _cars[index];
                      return CarCard(
                        car: car,
                        onEdit: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => CarFormScreen(car: car)));
                          if (result == true) _fetchCars();
                        },
                        onDelete: () => _deleteCar(car),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CarFormScreen()));
          if (result == true) _fetchCars();
        },
        backgroundColor: const Color(0xFF36ADA3),
        child: const Icon(Icons.add),
      ),
    );
  }
}