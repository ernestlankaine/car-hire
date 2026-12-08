import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/controllers/auth_controller.dart';
import 'package:flutter_application_1/models.dart';
import 'package:http/http.dart' as http;

class BookingService {
  const BookingService();

  Future<Booking> createBooking({
    required int carId,
    required DateTime pickupDate,
    required DateTime returnDate,
  }) async {
    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/bookings.php'),
          headers: _headers,
          body: jsonEncode({
            'car_id': carId,
            'pickup_date': _dateOnly(pickupDate),
            'return_date': _dateOnly(returnDate),
          }),
        )
        .timeout(const Duration(seconds: 12));

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201) {
      throw Exception(body['error'] as String? ?? 'Booking request failed.');
    }

    return Booking.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<List<Booking>> fetchMyBookings() async {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/bookings.php'), headers: _headers)
        .timeout(const Duration(seconds: 12));

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(body['error'] as String? ?? 'Trips could not be loaded.');
    }

    final items = body['data'] as List<dynamic>;
    return items
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Map<String, String> get _headers {
    final token = AuthController.token;
    if (token == null) {
      throw Exception('Sign in before making a hire request.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  String _dateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
