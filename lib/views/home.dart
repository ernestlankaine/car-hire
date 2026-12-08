import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/auth_controller.dart';
import 'package:flutter_application_1/models.dart';
import 'package:flutter_application_1/services/booking_service.dart';
import 'package:flutter_application_1/services/car_service.dart';
import 'package:flutter_application_1/views/bookings.dart';
import 'package:flutter_application_1/views/car_booking.dart';
import 'package:flutter_application_1/views/profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _carService = const CarService();
  final _bookingService = const BookingService();
  final _searchController = TextEditingController();
  int _selectedTab = 0;
  List<Car> _cars = [];
  final List<Booking> _bookings = [];
  int _bookingLoadVersion = 0;
  bool _isLoadingBookings = true;
  String? _bookingsError;
  bool _isLoading = true;
  String? _errorMessage;

  List<Car> get _filteredCars {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _cars;

    return _cars
        .where(
          (car) =>
              car.name.toLowerCase().contains(query) ||
              car.category.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadCars();
    _loadBookings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCars() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cars = await _carService.fetchAvailableCars();
      if (!mounted) return;
      setState(() {
        _cars = cars;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load cars. $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _openBooking(Car car) async {
    final booking = await Navigator.of(context).push<Booking>(
      MaterialPageRoute(
        builder: (_) => CarBookingScreen(
          car: car,
          onNavigate: (index) {
            Navigator.of(context).pop();
            _selectTab(index);
          },
        ),
      ),
    );
    if (booking == null || !mounted) return;

    _bookingLoadVersion++;
    setState(() {
      _bookings.insert(0, booking);
      _bookingsError = null;
      _isLoadingBookings = false;
      _selectedTab = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Hire request ${booking.bookingCode} sent.')),
    );
  }

  Future<void> _loadBookings() async {
    final loadVersion = ++_bookingLoadVersion;
    if (!AuthController.isSignedIn) {
      setState(() {
        _bookings.clear();
        _isLoadingBookings = false;
      });
      return;
    }

    setState(() {
      _isLoadingBookings = true;
      _bookingsError = null;
    });

    try {
      final bookings = await _bookingService.fetchMyBookings();
      if (!mounted || loadVersion != _bookingLoadVersion) return;
      setState(() {
        _bookings
          ..clear()
          ..addAll(bookings);
        _isLoadingBookings = false;
      });
    } catch (error) {
      if (!mounted || loadVersion != _bookingLoadVersion) return;
      setState(() {
        _bookingsError = error.toString().replaceFirst('Exception: ', '');
        _isLoadingBookings = false;
      });
    }
  }

  void _selectTab(int index) {
    setState(() => _selectedTab = index);
    if (index == 1) _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F4),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildDashboardContent(),
          BookingsScreen(
            bookings: _bookings,
            isLoading: _isLoadingBookings,
            errorMessage: _bookingsError,
            onBrowseCars: () => _selectTab(0),
            onRetry: _loadBookings,
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF9E5E0),
        selectedIndex: _selectedTab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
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
    );
  }

  Widget _buildDashboardContent() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadCars,
        color: const Color(0xFFDB5038),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildTopBar(),
                  const SizedBox(height: 32),
                  const Text(
                    'Find a car\nfor the way.',
                    style: TextStyle(
                      color: Color(0xFF182327),
                      fontSize: 36,
                      height: 1.04,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildSearchField(),
                  const SizedBox(height: 28),
                  _buildSectionHeader(),
                  const SizedBox(height: 14),
                  _buildCarList(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFDB5038),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.directions_car_filled_rounded,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'MILE',
          style: TextStyle(
            color: Color(0xFF182327),
            fontSize: 17,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Refresh cars',
          onPressed: _isLoading ? null : _loadCars,
          icon: const Icon(Icons.refresh_rounded),
          color: const Color(0xFF182327),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search make or category',
        hintStyle: const TextStyle(color: Color(0xFF7C898A)),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF536365)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Text(
            'Available cars',
            style: TextStyle(
              color: Color(0xFF182327),
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          _isLoading ? 'Loading' : '${_filteredCars.length} found',
          style: const TextStyle(
            color: Color(0xFF657273),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCarList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFDB5038)),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildMessage(
        icon: Icons.cloud_off_rounded,
        message: _errorMessage!,
        actionLabel: 'Try again',
        onPressed: _loadCars,
      );
    }

    if (_filteredCars.isEmpty) {
      return _buildMessage(
        icon: Icons.search_off_rounded,
        message: _cars.isEmpty
            ? 'No cars are listed yet.'
            : 'No cars match that search.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final columns = constraints.maxWidth >= 900 ? 2 : 1;
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final car in _filteredCars)
              SizedBox(
                width: cardWidth,
                child: _CarCard(car: car, onTap: () => _openBooking(car)),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: const Color(0xFF657273)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF536365)),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onPressed, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  const _CarCard({required this.car, required this.onTap});

  final Car car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: car.imageUrl == null || car.imageUrl!.isEmpty
                  ? _imagePlaceholder()
                  : ColoredBox(
                      color: const Color(0xFFE4EAE8),
                      child: Image.network(
                        car.imageUrl!,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        errorBuilder: (_, _, _) => _imagePlaceholder(),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          car.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF182327),
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        car.category,
                        style: const TextStyle(
                          color: Color(0xFF167C70),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _CarDetail(
                        icon: Icons.event_seat_outlined,
                        label: '${car.seats} seats',
                      ),
                      const SizedBox(width: 14),
                      _CarDetail(
                        icon: Icons.settings_outlined,
                        label: car.transmission,
                      ),
                      const Spacer(),
                      Text(
                        '${car.currency.toUpperCase() == 'KES' ? 'KSh' : car.currency} ${car.dailyRate.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Color(0xFF182327),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        ' / day',
                        style: TextStyle(
                          color: Color(0xFF657273),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFF657273),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          car.pickupLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF657273),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'View and hire',
                        style: TextStyle(
                          color: Color(0xFFDB5038),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: Color(0xFFDB5038),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFE4EAE8),
      alignment: Alignment.center,
      child: const Icon(
        Icons.directions_car_filled_rounded,
        size: 54,
        color: Color(0xFF82908E),
      ),
    );
  }
}

class _CarDetail extends StatelessWidget {
  const _CarDetail({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF657273)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF536365), fontSize: 12),
        ),
      ],
    );
  }
}
