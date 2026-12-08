import 'package:flutter/material.dart';
import 'package:flutter_application_1/models.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({
    super.key,
    required this.bookings,
    required this.isLoading,
    required this.errorMessage,
    required this.onBrowseCars,
    required this.onRetry,
  });

  final List<Booking> bookings;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onBrowseCars;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'My trips',
                    style: TextStyle(
                      color: Color(0xFF182327),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh trips',
                  onPressed: isLoading ? null : onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFFDB5038)),
                ),
              )
            else if (errorMessage != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 36,
                        color: Color(0xFF657273),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF536365)),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: onRetry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (bookings.isEmpty)
              Expanded(child: _buildEmptyState())
            else
              Expanded(
                child: ListView.separated(
                  itemCount: bookings.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _BookingCard(booking: bookings[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFE6EEEC),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: Color(0xFF167C70),
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No trips yet',
            style: TextStyle(
              color: Color(0xFF182327),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Your bookings will appear here.',
            style: TextStyle(color: Color(0xFF657273), fontSize: 14),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onBrowseCars,
            icon: const Icon(Icons.search_rounded),
            label: const Text('Find a car'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDB5038),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.bookingCode,
                  style: const TextStyle(
                    color: Color(0xFF657273),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  booking.status.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF8A5A00),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            booking.carName,
            style: const TextStyle(
              color: Color(0xFF182327),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '${_formatDate(booking.pickupDate)}  -  ${_formatDate(booking.returnDate)}',
            style: const TextStyle(color: Color(0xFF536365), fontSize: 13),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Text(
                '${booking.days} ${booking.days == 1 ? 'day' : 'days'}',
                style: const TextStyle(color: Color(0xFF657273), fontSize: 12),
              ),
              const Spacer(),
              Text(
                '${booking.currency == 'KES' ? 'KSh' : booking.currency} ${booking.totalPrice.toStringAsFixed(0)} total',
                style: const TextStyle(
                  color: Color(0xFF182327),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
