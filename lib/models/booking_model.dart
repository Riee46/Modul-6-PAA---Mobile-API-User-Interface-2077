import 'package:intl/intl.dart';
import 'car_model.dart';

class BookingModel {
  final String? id;
  final String bookingCode;
  final dynamic user;      // bisa String ID atau Map (user object)
  final dynamic car;       // bisa String ID atau Map (car object)
  final DateTime startDate;
  final DateTime endDate;
  final int duration;
  final double totalPrice;
  final String status;
  final String pickupLocation;
  final String returnLocation;
  final String? notes;
  final String paymentStatus;

  BookingModel({
    this.id,
    required this.bookingCode,
    required this.user,
    required this.car,
    required this.startDate,
    required this.endDate,
    required this.duration,
    required this.totalPrice,
    required this.status,
    required this.pickupLocation,
    required this.returnLocation,
    this.notes,
    required this.paymentStatus,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Handle user: bisa String atau Map
    dynamic userData = json['user'];
    if (userData is Map<String, dynamic>) {
      // Jika berupa Map, bisa diambil nama atau ID
      userData = userData; // simpan sebagai Map
    }
    // Handle car: bisa String atau Map
    dynamic carData = json['car'];
    if (carData is Map<String, dynamic>) {
      carData = CarModel.fromJson(carData);
    }
    return BookingModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      bookingCode: json['bookingCode'] as String? ?? '',
      user: userData,
      car: carData,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      duration: json['duration'] as int? ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'pending',
      pickupLocation: json['pickupLocation'] as String? ?? '',
      returnLocation: json['returnLocation'] as String? ?? '',
      notes: json['notes'] as String?,
      paymentStatus: json['paymentStatus'] as String? ?? 'unpaid',
    );
  }

  // Getter untuk nama user (jika user adalah Map)
  String get userName {
    if (user is Map) {
      return (user as Map)['name']?.toString() ?? 'User';
    } else if (user is String) {
      return user;
    }
    return 'User';
  }

  // Getter untuk ID user
  String get userId {
    if (user is Map) {
      return (user as Map)['_id']?.toString() ?? '';
    } else if (user is String) {
      return user;
    }
    return '';
  }

  // Getter untuk nama mobil
  String get carName {
    if (car is CarModel) {
      return (car as CarModel).name;
    } else if (car is Map) {
      return (car as Map)['name']?.toString() ?? 'Mobil';
    } else if (car is String) {
      return car;
    }
    return 'Mobil';
  }

  // Getter untuk ID mobil
  String get carId {
    if (car is CarModel) {
      return (car as CarModel).id ?? '';
    } else if (car is Map) {
      return (car as Map)['_id']?.toString() ?? '';
    } else if (car is String) {
      return car;
    }
    return '';
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingCode': bookingCode,
      'user': userId,
      'car': carId,
      'startDate': DateFormat('yyyy-MM-dd').format(startDate),
      'endDate': DateFormat('yyyy-MM-dd').format(endDate),
      'duration': duration,
      'totalPrice': totalPrice,
      'status': status,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      'notes': notes,
      'paymentStatus': paymentStatus,
    };
  }

  String get formattedStartDate => DateFormat('dd MMM yyyy').format(startDate);
  String get formattedEndDate => DateFormat('dd MMM yyyy').format(endDate);
  int get totalDays => duration;
}