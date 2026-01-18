import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_time/models/booking_model.dart';
import 'package:turf_time/models/turf_model.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/booking_service.dart';
import 'package:turf_time/services/turf_service.dart';
import 'package:turf_time/screens/owner/add_turf_screen.dart';
import 'package:turf_time/screens/owner/my_turfs_screen.dart';
import 'package:turf_time/screens/owner/owner_bookings_screen.dart';


class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;
  final BookingService _bookingService = BookingService();
  final TurfService _turfService = TurfService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // LEFT SIDEBAR
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTurfScreen()),
                );
                return;
              }
              if (index == 5) {
                // Logout
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                authProvider.signOut().then((_) {
                  if (context.mounted) {
                    context.go('/login');
                  }
                });
                return;
              }
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: Colors.green),
            selectedLabelTextStyle: const TextStyle(color: Colors.green),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.sports_soccer_outlined),
                selectedIcon: Icon(Icons.sports_soccer),
                label: Text('My Turfs'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.add_circle_outline),
                selectedIcon: Icon(Icons.add_circle),
                label: Text('Add Turf'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.star_border),
                selectedIcon: Icon(Icons.star),
                label: Text('Reviews'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.book_outlined),
                selectedIcon: Icon(Icons.book),
                label: Text('Bookings'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.logout),
                selectedIcon: Icon(Icons.logout),
                label: Text('Logout'),
              ),
            ],
          ),

          // MAIN CONTENT (FIXED)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _selectedIndex == 0
                  ? _buildDashboard()
                  : _selectedIndex == 1
                  ? const MyTurfsScreen()
                  : _selectedIndex == 4
                  ? const OwnerBookingsScreen()
                  : const SizedBox(),
            ),
          ),
        ],
      ),
    );
  }

  // DASHBOARD UI
  Widget _buildDashboard() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final ownerId = user?.userId;

    if (ownerId == null) {
      return const Center(child: Text("Error: Owner ID not found"));
    }

    return StreamBuilder<List<TurfModel>>(
      stream: _turfService.getTurfsByOwner(ownerId),
      builder: (context, turfSnapshot) {
        return StreamBuilder<List<BookingModel>>(
          stream: _bookingService.getOwnerBookings(ownerId),
          builder: (context, bookingSnapshot) {
            // Loading States (optional, can show 0 or loading)
            if (turfSnapshot.connectionState == ConnectionState.waiting || 
                bookingSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // Data
            final turfs = turfSnapshot.data ?? [];
            final bookings = bookingSnapshot.data ?? [];

            // Calculations
            final totalTurfs = turfs.length;
            final totalReviews = turfs.fold(0, (sum, t) => sum + t.totalReviews);
            
            final totalBookings = bookings.length;
            // Revenue: Only confirmed bookings
            final totalRevenue = bookings
                .where((b) => b.status == 'confirmed')
                .fold(0.0, (sum, b) => sum + b.totalPrice);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Owner Dashboard',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 24),

                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.2,
                  children: [
                    _DashboardCard(
                      title: 'Total Bookings',
                      value: totalBookings.toString(),
                      icon: Icons.calendar_month,
                    ),
                    _DashboardCard(
                      title: 'Total Reviews',
                      value: totalReviews.toString(),
                      icon: Icons.star,
                    ),
                    _DashboardCard(
                      title: 'Total Revenue',
                      value: '৳${totalRevenue.toStringAsFixed(0)}',
                      icon: Icons.attach_money,
                    ),
                    _DashboardCard(
                      title: 'Total Turfs',
                      value: totalTurfs.toString(),
                      icon: Icons.sports_soccer,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Expanded(
                  child: Row(
                    children: const [
                      _ChartPlaceholder(title: 'Bookings per Turf'),
                      SizedBox(width: 16),
                      _ChartPlaceholder(title: 'Revenue Over Time'),
                    ],
                  ),
                ),
              ],
            );
          }
        );
      }
    );
  }
}

// DASHBOARD CARD
class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                    const TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Icon(icon, size: 36, color: Colors.green),
          ],
        ),
      ),
    );
  }
}

// CHART PLACEHOLDER
class _ChartPlaceholder extends StatelessWidget {
  final String title;

  const _ChartPlaceholder({required this.title});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Chart will be here',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
