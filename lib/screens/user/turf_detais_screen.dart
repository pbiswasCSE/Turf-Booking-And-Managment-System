import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_time/models/turf_model.dart';

class TurfDetailsScreen extends StatelessWidget {
  final TurfModel turf;
  const TurfDetailsScreen({super.key, required this.turf});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 🔥 IMAGE HEADER
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: turf.images.isNotEmpty
                  ? Image.network(
                turf.images.first,
                fit: BoxFit.cover,
              )
                  : Container(color: Colors.grey),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAME
                  Text(
                    turf.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // LOCATION
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16),
                      const SizedBox(width: 4),
                      Text(turf.location),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // INFO ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoItem('₹ ${turf.pricePerHour}', 'Per Hour'),
                      _infoItem(turf.openTime, 'Open'),
                      _infoItem(turf.closeTime, 'Close'),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // DESCRIPTION
                  const Text(
                    'About',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(turf.description),

                  const SizedBox(height: 20),

                  // FACILITIES
                  const Text(
                    'Facilities',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: turf.facilities
                        .map(
                          (f) => Chip(label: Text(f)),
                    )
                        .toList(),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),

      // 🔵 RESERVE BUTTON
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          onPressed: () {
            context.push('/book-turf', extra: turf);
          },
          child: const Text(
            'Reserve Now',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(subtitle, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
