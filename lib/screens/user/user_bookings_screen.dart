import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:turf_time/models/booking_model.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/booking_service.dart';
import 'package:turf_time/widgets/empty_state.dart';

import '../../theme.dart';

class UserBookingsScreen extends StatelessWidget {
  const UserBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).cardColor,
            child: const TabBar(
              tabs: [
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _BookingList(isPast: false),
                _BookingList(isPast: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final bool isPast;

  const _BookingList({required this.isPast});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<List<BookingModel>>(
      stream: BookingService().getUserBookings(user.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return EmptyState(
              icon: Icons.error_outline,
              title: 'Error',
              message: 'Something went wrong');
        }

        final allBookings = snapshot.data ?? [];
        final now = DateTime.now();

        // 🔍 Filter: Upcoming vs Past
        final bookings = allBookings.where((b) {
          if (isPast) {
            return b.endTime.isBefore(now);
          } else {
            return b.endTime.isAfter(now);
          }
        }).toList();

        bookings.sort((a, b) => b.startTime.compareTo(a.startTime)); // Newest first

        if (bookings.isEmpty) {
          return EmptyState(
            icon: isPast ? Icons.history : Icons.event_available,
            title: isPast ? 'No Past Bookings' : 'No Upcoming Bookings',
            message: isPast
                ? 'You haven\'t booked any turfs yet'
                : 'Book a turf to see it here',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final booking = bookings[index];
            return _BookingCard(booking: booking, isPast: isPast);
          },
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isPast;

  const _BookingCard({required this.booking, required this.isPast});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(booking.status);
    final dateStr = DateFormat('dd MMM yyyy').format(booking.startTime.toLocal());
    final timeStr =
        '${DateFormat('hh:mm a').format(booking.startTime.toLocal())} - ${DateFormat('hh:mm a').format(booking.endTime.toLocal())}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.turfName,
                    style: context.textStyles.titleMedium?.bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    booking.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(dateStr, style: context.textStyles.bodyMedium),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(timeStr, style: context.textStyles.bodyMedium),
              ],
            ),
            if (!isPast && booking.status == 'confirmed') ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Row(children:[
                     const Icon(Icons.attach_money, size: 16, color: Colors.green),
                     Text('${booking.totalPrice.toInt()}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green))
                   ]),
                   // In real app, maybe add "Get Directions" or "Show QR" here
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
