import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/booking_service.dart';
import 'package:turf_time/services/owner_request_service.dart';
import 'package:turf_time/services/turf_service.dart';
import 'package:turf_time/services/user_service.dart';
import 'package:turf_time/models/booking_model.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final UserService _userService = UserService();
  final TurfService _turfService = TurfService();
  final BookingService _bookingService = BookingService();
  final OwnerRequestService _requestService = OwnerRequestService();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA), // Light grey bg
      body: Row(
        children: [
          // 🟢 SIDEBAR (Custom Implementation for Dropdowns)
          Container(
            width: 250,
            color: Colors.white,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E2742),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _SidebarItem(
                        icon: Icons.dashboard_outlined,
                        activeIcon: Icons.dashboard,
                        title: 'Dashboard',
                        isSelected: _selectedIndex == 0,
                        onTap: () => setState(() => _selectedIndex = 0),
                      ),
                      
                      // 🔽 OWNER REQUESTS DROPDOWN
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: Icon(
                            Icons.person_add_outlined,
                            color: (_selectedIndex == 1 || _selectedIndex == 2) 
                                ? const Color(0xFF00CFA2) 
                                : Colors.grey,
                          ),
                          title: Text(
                            'Owner Requests',
                            style: TextStyle(
                              color: (_selectedIndex == 1 || _selectedIndex == 2) 
                                  ? const Color(0xFF00CFA2) 
                                  : Colors.grey,
                              fontWeight: (_selectedIndex == 1 || _selectedIndex == 2) 
                                  ? FontWeight.bold 
                                  : FontWeight.normal,
                            ),
                          ),
                          initiallyExpanded: _selectedIndex == 1 || _selectedIndex == 2,
                          children: [
                            _SidebarItem(
                              icon: Icons.file_download_done,
                              title: 'New Requests',
                              isSelected: _selectedIndex == 1,
                              onTap: () => setState(() => _selectedIndex = 1),
                              isSubItem: true,
                            ),
                            _SidebarItem(
                              icon: Icons.cancel_outlined,
                              title: 'Rejected Requests',
                              isSelected: _selectedIndex == 2,
                              onTap: () => setState(() => _selectedIndex = 2),
                              isSubItem: true,
                            ),
                          ],
                        ),
                      ),

                      _SidebarItem(
                        icon: Icons.people_outline,
                        activeIcon: Icons.people,
                        title: 'Users',
                        isSelected: _selectedIndex == 3,
                        onTap: () => setState(() => _selectedIndex = 3),
                      ),
                      _SidebarItem(
                        icon: Icons.business_outlined,
                        activeIcon: Icons.business,
                        title: 'Owners',
                        isSelected: _selectedIndex == 4,
                        onTap: () => setState(() => _selectedIndex = 4),
                      ),
                      _SidebarItem(
                        icon: Icons.location_on_outlined,
                        activeIcon: Icons.location_on,
                        title: 'Turfs',
                        isSelected: _selectedIndex == 5,
                        onTap: () => setState(() => _selectedIndex = 5),
                      ),
                      _SidebarItem(
                        icon: Icons.receipt_long_outlined,
                        activeIcon: Icons.receipt_long,
                        title: 'Transactions',
                        isSelected: _selectedIndex == 6,
                        onTap: () => setState(() => _selectedIndex = 6),
                      ),
                    ],
                  ),
                ),
                // 🚪 LOGOUT BUTTON
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      await authProvider.signOut();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🟢 MAIN CONTENT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _selectedIndex == 0
                  ? _buildDashboardView()
                  : _selectedIndex == 1
                  ? _buildNewRequestsView()
                  : _selectedIndex == 2
                  ? _buildRejectedRequestsView()
                  : const Center(child: Text('Section under construction 🚧')),
            ),
          ),
        ],
      ),
    );
  }

  // 1️⃣ NEW REQUESTS VIEW
  Widget _buildNewRequestsView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'New Owner Requests',
          style: TextStyle(
            fontSize: 28, 
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E2742),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: StreamBuilder<List<dynamic>>( // Using dynamic to avoid import issues if model not imported
            stream: _requestService.getPendingRequests(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No new requests'));
              }

              final requests = snapshot.data!;
              
              return ListView.builder(
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final r = requests[index]; // Assuming OwnerRequestModel
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 50, height: 50,
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.person, color: Colors.blue),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.userName, 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text('Business: ${r.businessName}', style: TextStyle(color: Colors.grey[600])),
                                Text('Phone: ${r.phone}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.close, size: 18),
                                label: const Text('Reject'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                onPressed: () async {
                                  await _requestService.rejectRequest(r.requestId, 'Rejected by admin');
                                  if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request Rejected')));
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.check, size: 18),
                                label: const Text('Approve'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00CFA2), 
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () async {
                                  await _requestService.approveRequest(r.requestId, r.userId, 'Approved');
                                  if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request Approved')));
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // 2️⃣ REJECTED REQUESTS VIEW
  Widget _buildRejectedRequestsView() {
     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rejected Requests',
          style: TextStyle(
            fontSize: 28, 
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E2742),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: StreamBuilder<List<dynamic>>(
            stream: _requestService.getRejectedRequests(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No rejected requests'));
              }

              final requests = snapshot.data!;
              
              return ListView.builder(
                itemCount: requests.length,
                itemBuilder: (context, index) {
                   final r = requests[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    color: Colors.grey.shade100,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Icon(Icons.block, color: Colors.grey),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${r.userName} (${r.businessName})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('Reason/Note: ${r.adminNote ?? "No reason provided"}', style: const TextStyle(color: Colors.red, fontSize: 13)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                            child: const Text('REJECTED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Dashboard',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E2742),
            ),
          ),
          const SizedBox(height: 32),

          // 📊 TOP ROW: White Cards (Users, Owners, Turfs, Bookings)
          StreamBuilder(
            stream: _combineStreams(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final data = snapshot.data as Map<String, dynamic>? ?? {};
              
              return GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
                childAspectRatio: 2.0,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StatCardWhite(
                    title: 'Total Users',
                    value: (data['users'] ?? 0).toString(),
                    icon: Icons.people_outline,
                    iconColor: Colors.green,
                  ),
                  _StatCardWhite(
                    title: 'Total Owners',
                    value: (data['owners'] ?? 0).toString(),
                    icon: Icons.business_outlined,
                    iconColor: Colors.teal,
                  ),
                  _StatCardWhite(
                    title: 'Total Turfs',
                    value: (data['turfs'] ?? 0).toString(),
                    icon: Icons.location_on_outlined,
                    iconColor: Colors.blue,
                  ),
                  _StatCardWhite(
                    title: 'Total Bookings',
                    value: (data['bookings'] ?? 0).toString(),
                    icon: Icons.credit_card_outlined,
                    iconColor: Colors.green,
                  ),
                ],
              );
            }
          ),

          const SizedBox(height: 24),

          // 🎨 MIDDLE ROW: Colored Cards (Pending, Rejected, Revenue)
           StreamBuilder(
            stream: _combineStreams(), // Reusing for simplicity, could split for optimization
            builder: (context, snapshot) {
               final data = snapshot.data as Map<String, dynamic>? ?? {};
               final revenue = data['revenue'] ?? 0.0;
               final pending = data['pending'] ?? 0;
               final rejected = data['rejected'] ?? 0;

               return Row(
                children: [
                  Expanded(
                    child: _StatCardColor(
                      title: 'Pending Requests',
                      value: pending.toString(),
                      color: const Color(0xFFFFC107), // Amber
                      icon: Icons.person_add_alt_1,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _StatCardColor(
                      title: 'Rejected Requests',
                      value: rejected.toString(),
                      color: const Color(0xFFFF5252), // Red
                      icon: Icons.person_off_outlined,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _StatCardColor(
                      title: 'Total Revenue',
                      value: revenue.toStringAsFixed(0),
                      color: const Color(0xFF00CFA2), // Green
                      icon: Icons.trending_up,
                    ),
                  ),
                ],
              );
            }
           ),


          const SizedBox(height: 32),

          // 📉 BOTTOM: Chart Section
          const Text('Booking History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          Container(
            height: 400,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Booking History (Last 30 Days)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Text('Last 30 days', style: TextStyle(fontSize: 12)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_drop_down, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Chart Placeholder
                Expanded(
                  child: Container(
                    color: const Color(0xFFE8EAF6), // Light Indigo placeholder
                    child: const Center(
                      child: Text('Chart Visualization Here', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Custom Stream Combiner to fetch all stats
  Stream<Map<String, dynamic>> _combineStreams() {
      // Note: In production optimized rx_dart.combineLatest is better.
      // Here using a simpler polling or manual approach via a single generator is hard without rx_dart.
      // So I will just use a StreamGroup or nested builders? Nested is slow UI.
      // Better: Return a stream for each widget section, or mock for UI check if streams are complex.
      // Actually, I'll use RxDart logic manually or just return dummy stream that calls services.
      // For simplicity in this edit, I will return a single stream that emits data periodically or listens to the most frequent update if possible.
      // But Flutter's StreamBuilder needs a single stream.
      // Let's rely on individual streams inside the method or use a future for initial load + verify.
      // Actually, let's just use a Future for now to ensure UI renders, or separate StreamBuilders.
      // Wait, I used a single StreamBuilder above for GridView. I should split it up or use a helper.
      
      // Let's split it:
     return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
         // This is polling, not ideal but easiest for 'all-in-one' without RxDart package import
         final users = await _userService.getTotalUsersCount().first;
         final owners = await _userService.getTotalOwnersCount().first;
         // Turfs is a stream list, get length
         final turfsList = await _turfService.getAllTurfs().first;
         // Bookings
         final bookingsList = await _bookingService.getAllBookings().first;
         final revenue = bookingsList.where((b)=>b.status=='confirmed').fold(0.0, (sum, b) => sum + b.totalPrice);
         
         final pendingList = await _requestService.getPendingRequests().first;
         final rejectedList = await _requestService.getRejectedRequests().first;
         
         return {
           'users': users,
           'owners': owners,
           'turfs': turfsList.length,
           'bookings': bookingsList.length,
           'revenue': revenue,
           'pending': pendingList.length,
           'rejected': rejectedList.length, 
         };
     });
  }
}

// ⬜ WHITE STAT CARD
class _StatCardWhite extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCardWhite({required this.title, required this.value, required this.icon, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }
}

// 🎨 COLORED STAT CARD
class _StatCardColor extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCardColor({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w600)),
              Icon(icon, color: Colors.black12, size: 24),
            ],
          ),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }
}

// 🖱️ SIDEBAR ITEM HELPER
class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSubItem;

  const _SidebarItem({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.isSubItem = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFE0F2F1) : Colors.transparent, // Light Teal bg for selection
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: Icon(
          isSelected && activeIcon != null ? activeIcon : icon,
          color: isSelected ? const Color(0xFF00CFA2) : Colors.grey, // Teal icon if selected
          size: isSubItem ? 20 : 24,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00CFA2) : Colors.grey[700], // Teal text if selected
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: isSubItem ? 14 : 16,
          ),
        ),
        contentPadding: EdgeInsets.only(left: isSubItem ? 32 : 16, right: 16), // Indent sub-items
        onTap: onTap,
        dense: true,
      ),
    );
  }
}
