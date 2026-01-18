import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:turf_time/models/turf_model.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/turf_service.dart';
import 'package:turf_time/screens/owner/add_turf_screen.dart';

class MyTurfsScreen extends StatelessWidget {
  const MyTurfsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    if (user == null) {
      return const Center(child: Text('User not logged in'));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Turfs')),
      body: StreamBuilder<List<TurfModel>>(
        stream: TurfService().getTurfsByOwner(user.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No turfs added yet'));
          }

          final turfs = snapshot.data!;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300, // Maximum width for each card
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8, // Adjusted slightly for better card look
            ),
            itemCount: turfs.length,
            itemBuilder: (context, index) {
              final turf = turfs[index];

              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    /// 🔹 IMAGE + OPEN/CLOSED BADGE
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: turf.images.isNotEmpty
                              ? Image.network(
                            turf.images.first,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                              : Container(
                            height: 140,
                            color: Colors.grey.shade300,
                            child: const Center(
                              child: Icon(Icons.image, size: 40),
                            ),
                          ),
                        ),

                        /// 🟢🔴 STATUS BADGE
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => _confirmStatusChange(context, turf),
                            child: _statusBadge(turf.isActive),
                          ),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            turf.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            turf.location,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '৳${turf.pricePerHour}/hour',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    /// 🔹 ACTION BUTTONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            icon:
                            const Icon(Icons.edit, color: Colors.blue),
                            label: const Text('Edit'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddTurfScreen(turf: turf),
                                ),
                              );
                            },
                          ),
                          TextButton.icon(
                            icon:
                            const Icon(Icons.delete, color: Colors.red),
                            label: const Text('Delete'),
                            onPressed: () {
                              _confirmDelete(context, turf.turfId);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🟢🔴 OPEN / CLOSED BADGE WIDGET
  Widget _statusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'OPEN' : 'CLOSED',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  /// 🟢🔴 STATUS CHANGE CONFIRMATION
  void _confirmStatusChange(BuildContext context, TurfModel turf) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Status'),
        content: Text(
          'Are you sure you want to change the status to ${turf.isActive ? '"CLOSED"' : '"OPEN"'}?',
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: turf.isActive ? Colors.red : Colors.green,
            ),
            child: const Text('Change'),
            onPressed: () async {
              final updatedTurf = turf.copyWith(isActive: !turf.isActive);
              await TurfService().updateTurf(updatedTurf);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  /// 🔴 DELETE CONFIRMATION
  void _confirmDelete(BuildContext context, String turfId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Turf'),
        content: const Text(
          'Are you sure you want to delete this turf?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
            onPressed: () async {
              await TurfService().deleteTurf(turfId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
