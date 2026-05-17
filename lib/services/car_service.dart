import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/car_model.dart';
import 'auth_service.dart';

class CarService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<CarModel>> getCars({
    String? search,
    String? type,
    String? brand,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}')
        .replace(queryParameters: queryParams);
    final response = await http.get(url);
    final body = json.decode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> carsJson = body['data']['cars'] ?? [];
      return carsJson.map((json) => CarModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data mobil');
    }
  }

  static Future<CarModel> getCarById(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final response = await http.get(url);
    final body = json.decode(response.body);
    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception('Mobil tidak ditemukan');
    }
  }

  static Future<CarModel> createCar(CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}');
    final headers = await _authHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(car.toJson()),
    );
    final body = json.decode(response.body);
    if (response.statusCode == 201) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception(body['message'] ?? 'Gagal menambah mobil');
    }
  }

  static Future<CarModel> updateCar(String id, CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authHeaders();
    final response = await http.put(
      url,
      headers: headers,
      body: json.encode(car.toJson()),
    );
    final body = json.decode(response.body);
    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception(body['message'] ?? 'Gagal update mobil');
    }
  }

  static Future<void> deleteCar(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authHeaders();
    final response = await http.delete(url, headers: headers);
    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal hapus mobil');
    }
  }
}