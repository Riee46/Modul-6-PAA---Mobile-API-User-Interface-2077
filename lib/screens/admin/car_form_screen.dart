import 'package:flutter/material.dart';
import '../../models/car_model.dart';
import '../../services/car_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_indicator.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car;
  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _licenseController;
  late TextEditingController _colorController;
  late TextEditingController _priceController;
  late TextEditingController _seatsController;
  late TextEditingController _mileageController;
  late TextEditingController _locationController;
  late TextEditingController _descController;
  
  String _selectedType = 'sedan';
  String _selectedTransmission = 'manual';
  String _selectedFuel = 'bensin';
  bool _isAvailable = true;
  bool _isLoading = false;
  
  final List<String> _types = ['sedan', 'suv', 'mpv', 'hatchback', 'pickup', 'van'];
  final List<String> _transmissions = ['manual', 'automatic'];
  final List<String> _fuels = ['bensin', 'diesel', 'hybrid', 'electric'];

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _nameController = TextEditingController(text: c?.name ?? '');
    _brandController = TextEditingController(text: c?.brand ?? '');
    _modelController = TextEditingController(text: c?.model ?? '');
    _yearController = TextEditingController(text: c?.year.toString() ?? '');
    _licenseController = TextEditingController(text: c?.licensePlate ?? '');
    _colorController = TextEditingController(text: c?.color ?? '');
    _priceController = TextEditingController(text: c?.pricePerDay.toStringAsFixed(0) ?? '');
    _seatsController = TextEditingController(text: c?.seats.toString() ?? '');
    _mileageController = TextEditingController(text: c?.mileage?.toStringAsFixed(0) ?? '');
    _locationController = TextEditingController(text: c?.location ?? '');
    _descController = TextEditingController(text: c?.description ?? '');
    
    if (c != null) {
      if (_types.contains(c.type)) _selectedType = c.type;
      if (_transmissions.contains(c.transmission)) _selectedTransmission = c.transmission;
      if (_fuels.contains(c.fuel)) _selectedFuel = c.fuel;
      _isAvailable = c.isAvailable;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final car = CarModel(
        id: widget.car?.id,
        name: _nameController.text.trim(),
        brand: _brandController.text.trim(),
        model: _modelController.text.trim().isEmpty ? null : _modelController.text.trim(),
        type: _selectedType,
        year: int.parse(_yearController.text.trim()),
        licensePlate: _licenseController.text.trim(),
        color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
        pricePerDay: double.parse(_priceController.text.trim()),
        seats: int.parse(_seatsController.text.trim()),
        transmission: _selectedTransmission,
        fuel: _selectedFuel,
        mileage: _mileageController.text.trim().isEmpty ? null : double.parse(_mileageController.text.trim()),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        isAvailable: _isAvailable,
      );
      
      if (widget.car == null) {
        await CarService.createCar(car);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mobil berhasil ditambahkan'), backgroundColor: Colors.green),
        );
      } else {
        await CarService.updateCar(widget.car!.id!, car);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mobil berhasil diperbarui'), backgroundColor: Colors.green),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licenseController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _mileageController.dispose();
    _locationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(widget.car == null ? 'Tambah Mobil' : 'Edit Mobil'),
        backgroundColor: const Color(0xFF36ADA3),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Menyimpan data...')
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CustomTextField(label: 'Nama Mobil *', controller: _nameController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(label: 'Merek *', controller: _brandController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null)),
                        const SizedBox(width: 16),
                        Expanded(child: CustomTextField(label: 'Model', controller: _modelController)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(label: 'Tahun *', controller: _yearController, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Wajib diisi' : (int.tryParse(v) == null ? 'Harus angka' : null))),
                        const SizedBox(width: 16),
                        Expanded(child: CustomTextField(label: 'Plat Nomor *', controller: _licenseController, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(label: 'Harga/hari (Rp) *', controller: _priceController, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Wajib diisi' : (double.tryParse(v) == null ? 'Harus angka' : null))),
                        const SizedBox(width: 16),
                        Expanded(child: CustomTextField(label: 'Jumlah Kursi *', controller: _seatsController, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Wajib diisi' : (int.tryParse(v) == null ? 'Harus angka' : null))),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(label: 'Warna', controller: _colorController)),
                        const SizedBox(width: 16),
                        Expanded(child: CustomTextField(label: 'Jarak Tempuh (km)', controller: _mileageController, keyboardType: TextInputType.number)),
                      ],
                    ),
                    _buildDropdown('Tipe Mobil', _types, _selectedType, (val) => setState(() => _selectedType = val!)),
                    _buildDropdown('Transmisi', _transmissions, _selectedTransmission, (val) => setState(() => _selectedTransmission = val!)),
                    _buildDropdown('Bahan Bakar', _fuels, _selectedFuel, (val) => setState(() => _selectedFuel = val!)),
                    CustomTextField(label: 'Lokasi', controller: _locationController),
                    CustomTextField(label: 'Deskripsi', controller: _descController, maxLines: 3),
                    SwitchListTile(title: const Text('Tersedia'), value: _isAvailable, onChanged: (val) => setState(() => _isAvailable = val), activeColor: Colors.green, contentPadding: EdgeInsets.zero),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF36ADA3), padding: const EdgeInsets.symmetric(vertical: 16), minimumSize: const Size(double.infinity, 0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item.toUpperCase()))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}