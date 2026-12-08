import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/models.dart';
import 'package:http/http.dart' as http;

class CarService {
  const CarService();

  Future<List<Car>> fetchAvailableCars() async {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/cars.php'))
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Car API returned HTTP ${response.statusCode}.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final cars = body['data'] as List<dynamic>;
    return cars
        .map((car) => Car.fromJson(car as Map<String, dynamic>))
        .toList();
  }
}
