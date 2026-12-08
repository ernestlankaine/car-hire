class Car {
  const Car({
    required this.id,
    required this.name,
    required this.category,
    required this.seats,
    required this.transmission,
    required this.dailyRate,
    required this.currency,
    required this.imageUrl,
    required this.pickupLocation,
  });

  final int id;
  final String name;
  final String category;
  final int seats;
  final String transmission;
  final double dailyRate;
  final String currency;
  final String? imageUrl;
  final String pickupLocation;

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: int.parse(json['id'].toString()),
      name: json['name'] as String,
      category: json['category'] as String,
      seats: int.parse(json['seats'].toString()),
      transmission: json['transmission'] as String,
      dailyRate: double.parse(json['daily_rate'].toString()),
      currency: json['currency'] as String,
      imageUrl: json['image_url'] as String?,
      pickupLocation: json['pickup_location'] as String,
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.bookingCode,
    required this.carId,
    required this.carName,
    required this.customerName,
    required this.customerEmail,
    required this.pickupDate,
    required this.returnDate,
    required this.days,
    required this.dailyRate,
    required this.totalPrice,
    required this.currency,
    required this.status,
  });

  final int id;
  final String bookingCode;
  final int carId;
  final String carName;
  final String customerName;
  final String customerEmail;
  final DateTime pickupDate;
  final DateTime returnDate;
  final int days;
  final double dailyRate;
  final double totalPrice;
  final String currency;
  final String status;

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: int.parse(json['id'].toString()),
      bookingCode: json['booking_code'] as String,
      carId: int.parse(json['car_id'].toString()),
      carName: json['car_name'] as String,
      customerName: json['customer_name'] as String,
      customerEmail: json['customer_email'] as String,
      pickupDate: DateTime.parse(json['pickup_date'] as String),
      returnDate: DateTime.parse(json['return_date'] as String),
      days: int.parse(json['days'].toString()),
      dailyRate: double.parse(json['daily_rate'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      currency: json['currency'] as String,
      status: json['status'] as String,
    );
  }
}
