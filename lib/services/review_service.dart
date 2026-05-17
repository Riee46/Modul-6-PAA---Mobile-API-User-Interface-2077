import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/review_model.dart';
import 'auth_service.dart';

class ReviewService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<ReviewModel> createReview({
    required String bookingId,
    required int rating,
    required String comment,
    Map<String, int>? categories,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.reviewsPrefix}');
    final headers = await _authHeaders();
    final body = {
      'bookingId': bookingId,
      'rating': rating,
      'comment': comment,
      if (categories != null) 'categories': categories,
    };
    final response = await http.post(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      return ReviewModel.fromJson(resBody['data']['review']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal membuat review');
    }
  }

  static Future<ReviewModel> updateReview(String reviewId, int rating, String comment) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.reviewsPrefix}/$reviewId');
    final headers = await _authHeaders();
    final body = {'rating': rating, 'comment': comment};
    final response = await http.put(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return ReviewModel.fromJson(resBody['data']['review']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal update review');
    }
  }

  static Future<ReviewModel> replyToReview(String reviewId, String replyText) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.reviewsPrefix}/$reviewId/reply');
    final headers = await _authHeaders();
    final body = {'text': replyText};
    final response = await http.put(url, headers: headers, body: json.encode(body));
    final resBody = json.decode(response.body);
    if (response.statusCode == 200) {
      return ReviewModel.fromJson(resBody['data']['review']);
    } else {
      throw Exception(resBody['message'] ?? 'Gagal membalas review');
    }
  }
}