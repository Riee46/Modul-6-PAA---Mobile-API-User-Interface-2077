import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'auth_service.dart';

class BookingService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Create booking (user)
  static Future<BookingModel> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required double totalPrice,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();
    final duration = endDate.difference(startDate).inDays;
    final body = {
      'car': carId,
      'startDate': DateFormat('yyyy-MM-dd').format(startDate),
      'endDate': DateFormat('yyyy-MM-dd').format(endDate),
      'duration': duration,
      'totalPrice': totalPrice,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    final response = await http.post(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      return BookingModel.fromJson(resBody['data']['booking']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal membuat booking');
    }
  }

  // Get user's own bookings (user)
  static Future<List<BookingModel>> getMyBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();
    final response = await http.get(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> bookingsJson = resBody['data']['bookings'] ?? [];
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception(resBody['message'] ?? 'Gagal mengambil riwayat booking');
    }
  }

  // Admin: get all bookings
  static Future<List<BookingModel>> getAllBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();
    final response = await http.get(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> bookingsJson = resBody['data']['bookings'] ?? [];
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception(resBody['message'] ?? 'Gagal mengambil semua booking');
    }
  }

  // Admin: confirm booking
  static Future<BookingModel> confirmBooking(String bookingId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/confirm');
    final headers = await _authHeaders();
    final response = await http.put(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return BookingModel.fromJson(resBody['data']['booking']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal konfirmasi booking');
    }
  }

  // Admin: complete booking
  static Future<BookingModel> completeBooking(String bookingId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/complete');
    final headers = await _authHeaders();
    final response = await http.put(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return BookingModel.fromJson(resBody['data']['booking']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal menyelesaikan booking');
    }
  }

  // Cancel booking (user or admin)
  static Future<BookingModel> cancelBooking(String bookingId, {String? reason}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/cancel');
    final headers = await _authHeaders();
    final body = reason != null ? {'reason': reason} : {};
    final response = await http.put(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return BookingModel.fromJson(resBody['data']['booking']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal membatalkan booking');
    }
  }
}