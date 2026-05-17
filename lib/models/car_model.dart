class CarModel {
  final String? id;
  final String name;
  final String brand;
  final String? model;
  final String type;
  final int year;
  final String licensePlate;
  final String? color;
  final double pricePerDay;
  final int seats;
  final String transmission;
  final String fuel;
  final double? mileage;
  final List<String> images;
  final List<String> features;
  final bool isAvailable;
  final String? location;
  final String? description;

  CarModel({
    this.id,
    required this.name,
    required this.brand,
    this.model,
    this.type = 'sedan',
    required this.year,
    required this.licensePlate,
    this.color,
    required this.pricePerDay,
    required this.seats,
    this.transmission = 'manual',
    this.fuel = 'bensin',
    this.mileage,
    this.images = const [],
    this.features = const [],
    this.isAvailable = true,
    this.location,
    this.description,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['_id'] as String?,
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String?,
      type: json['type'] as String? ?? 'sedan',
      year: json['year'] as int? ?? 0,
      licensePlate: json['licensePlate'] as String? ?? '',
      color: json['color'] as String?,
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble() ?? 0,
      seats: json['seats'] as int? ?? 0,
      transmission: json['transmission'] as String? ?? 'manual',
      fuel: json['fuel'] as String? ?? 'bensin',
      mileage: (json['mileage'] as num?)?.toDouble(),
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      features: json['features'] != null ? List<String>.from(json['features']) : [],
      isAvailable: json['isAvailable'] as bool? ?? true,
      location: json['location'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'brand': brand,
      'year': year,
      'licensePlate': licensePlate,
      'pricePerDay': pricePerDay,
      'seats': seats,
      'isAvailable': isAvailable,
      'type': type,
      'transmission': transmission,
      'fuel': fuel,
    };
    if (model != null && model!.isNotEmpty) map['model'] = model;
    if (color != null && color!.isNotEmpty) map['color'] = color;
    if (mileage != null) map['mileage'] = mileage;
    if (images.isNotEmpty) map['images'] = images;
    if (features.isNotEmpty) map['features'] = features;
    if (location != null && location!.isNotEmpty) map['location'] = location;
    if (description != null && description!.isNotEmpty) map['description'] = description;
    return map;
  }
}