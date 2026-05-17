import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/payment_model.dart';
import 'auth_service.dart';

class PaymentService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<PaymentModel> createPayment({
    required String bookingId,
    required String method,
    String? bankName,
    String? accountNumber,
    String? accountName,
    String? transactionId,
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await _authHeaders();
    final body = {
      'bookingId': bookingId,
      'method': method,
      if (bankName != null) 'bankName': bankName,
      if (accountNumber != null) 'accountNumber': accountNumber,
      if (accountName != null) 'accountName': accountName,
      if (transactionId != null) 'transactionId': transactionId,
      if (notes != null) 'notes': notes,
    };
    final response = await http.post(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      return PaymentModel.fromJson(resBody['data']['payment']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal membuat pembayaran');
    }
  }

  static Future<PaymentModel> getPaymentById(String paymentId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$paymentId');
    final headers = await _authHeaders();
    final response = await http.get(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return PaymentModel.fromJson(resBody['data']['payment']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal mengambil data pembayaran');
    }
  }

  static Future<PaymentModel> verifyPayment(String paymentId, {String? notes}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$paymentId/verify');
    final headers = await _authHeaders();
    final body = {'status': 'success', if (notes != null) 'notes': notes};
    final response = await http.put(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return PaymentModel.fromJson(resBody['data']['payment']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal verifikasi pembayaran');
    }
  }

  static Future<List<PaymentModel>> getAllPayments() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await _authHeaders();
    final response = await http.get(url, headers: headers);
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> paymentsJson = resBody['data']['payments'] ?? [];
      return paymentsJson.map((json) => PaymentModel.fromJson(json)).toList();
    } else {
      throw Exception(resBody['message'] ?? 'Gagal mengambil daftar pembayaran');
    }
  }
}