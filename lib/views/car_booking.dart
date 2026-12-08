import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/auth_controller.dart';
import 'package:flutter_application_1/models.dart';
import 'package:flutter_application_1/services/booking_service.dart';

class CarBookingScreen extends StatefulWidget {
  const CarBookingScreen({
    super.key,
    required this.car,
    required this.onNavigate,
  });

  final Car car;
  final ValueChanged<int> onNavigate;

  @override
  State<CarBookingScreen> createState() => _CarBookingScreenState();
}

class _CarBookingScreenState extends State<CarBookingScreen> {
  final _bookingService = const BookingService();
  late DateTime _pickupDate;
  late DateTime _returnDate;
  bool _isSubmitting = false;
  String? _errorMessage;

  int get _rentalDays => _returnDate.difference(_pickupDate).inDays;
  double get _totalPrice => widget.car.dailyRate * _rentalDays;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    _pickupDate = tomorrow;
    _returnDate = tomorrow.add(const Duration(days: 2));
  }

  Future<void> _selectDate({required bool isPickup}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = isPickup
        ? today
        : _pickupDate.add(const Duration(days: 1));
    final currentDate = isPickup ? _pickupDate : _returnDate;
    final initialDate = currentDate.isBefore(firstDate)
        ? firstDate
        : currentDate;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFDB5038),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF182327),
          ),
        ),
        child: child!,
      ),
    );

    if (selectedDate == null || !mounted) return;
    setState(() {
      if (isPickup) {
        _pickupDate = selectedDate;
        if (!_returnDate.isAfter(selectedDate)) {
          _returnDate = selectedDate.add(const Duration(days: 1));
        }
      } else {
        _returnDate = selectedDate;
      }
      _errorMessage = null;
    });
  }

  Future<void> _submitBooking() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final booking = await _bookingService.createBooking(
        carId: widget.car.id,
        pickupDate: _pickupDate,
        returnDate: _returnDate,
      );
      if (mounted) Navigator.of(context).pop(booking);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      setState(() {
        _errorMessage = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F4),
      appBar: AppBar(
        title: const Text('Hire this car'),
        backgroundColor: const Color(0xFFF3F5F4),
        foregroundColor: const Color(0xFF182327),
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth > 760
                ? 760.0
                : constraints.maxWidth;
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCarHeader(car),
                      const SizedBox(height: 28),
                      _buildSectionTitle('Choose your dates'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _DateChoice(
                              label: 'Pick-up',
                              date: _pickupDate,
                              onTap: () => _selectDate(isPickup: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DateChoice(
                              label: 'Return',
                              date: _returnDate,
                              onTap: () => _selectDate(isPickup: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      _buildSectionTitle('Your details'),
                      const SizedBox(height: 12),
                      _buildCustomerAccount(),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECE8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFF9D3224),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Requests are pending confirmation. No payment is taken here.',
                        style: TextStyle(
                          color: Colors.blueGrey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8E6))),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${car.currency == 'KES' ? 'KSh' : car.currency} ${_totalPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Color(0xFF182327),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '$_rentalDays ${_rentalDays == 1 ? 'day' : 'days'} total',
                              style: const TextStyle(
                                color: Color(0xFF657273),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _submitBooking,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.key_rounded),
                        label: Text(
                          _isSubmitting ? 'Sending' : 'Request hire',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFDB5038),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            NavigationBar(
              height: 64,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFF9E5E0),
              selectedIndex: 0,
              onDestinationSelected: widget.onNavigate,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded),
                  label: 'My trips',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarHeader(Car car) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: car.imageUrl == null || car.imageUrl!.isEmpty
                ? _imagePlaceholder()
                : ColoredBox(
                    color: const Color(0xFFE4EAE8),
                    child: Image.network(
                      car.imageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => _imagePlaceholder(),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Text(
                car.name,
                style: const TextStyle(
                  color: Color(0xFF182327),
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${car.currency == 'KES' ? 'KSh' : car.currency} ${car.dailyRate.toStringAsFixed(0)} / day',
              style: const TextStyle(
                color: Color(0xFF167C70),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _CarFact(icon: Icons.category_outlined, label: car.category),
            _CarFact(
              icon: Icons.event_seat_outlined,
              label: '${car.seats} seats',
            ),
            _CarFact(icon: Icons.settings_outlined, label: car.transmission),
            _CarFact(
              icon: Icons.location_on_outlined,
              label: car.pickupLocation,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF182327),
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildCustomerAccount() {
    final username = AuthController.currentUsername ?? 'Your account';
    final email = AuthController.currentEmail ?? '';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8E6)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F0ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Color(0xFF167C70),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF182327),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF657273),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.verified_user_outlined, color: Color(0xFF167C70)),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const ColoredBox(
      color: Color(0xFFE4EAE8),
      child: Center(
        child: Icon(
          Icons.directions_car_filled_rounded,
          size: 54,
          color: Color(0xFF82908E),
        ),
      ),
    );
  }
}

class _DateChoice extends StatelessWidget {
  const _DateChoice({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF182327),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFE2E8E6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF657273),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CarFact extends StatelessWidget {
  const _CarFact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF657273)),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF536365), fontSize: 12),
        ),
      ],
    );
  }
}
