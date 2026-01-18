import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:turf_time/models/turf_model.dart';
import 'package:turf_time/models/turf_recommendation_model.dart';
import 'package:turf_time/models/dynamic_pricing_model.dart';
import 'package:turf_time/services/turf_service.dart';
import 'package:turf_time/services/ml_pricing_service.dart';
import 'package:turf_time/services/location_service.dart';
import 'package:turf_time/utils/distance_calculator.dart';

/// Service for generating turf recommendations based on multiple factors
class TurfRecommendationService {
  final TurfService _turfService = TurfService();
  final MLPricingService _mlPricingService = MLPricingService();
  final LocationService _locationService = LocationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get recommended turfs for the user
  /// Returns a list of turfs sorted by recommendation score
  Future<List<TurfRecommendationModel>> getRecommendedTurfs({
    int limit = 10,
  }) async {
    try {
      // 1. Get user's current location
      Position? userPosition = await _locationService.getCurrentLocation();
      
      // 2. Get all active turfs
      final turfsSnapshot = await _firestore
          .collection('turfs')
          .where('isActive', isEqualTo: true)
          .get();

      if (turfsSnapshot.docs.isEmpty) {
        debugPrint('📍 No active turfs found');
        return [];
      }

      final turfs = turfsSnapshot.docs
          .map((doc) => TurfModel.fromJson(doc.data()))
          .toList();

      debugPrint('📍 Found ${turfs.length} active turfs');

      // 3. Process each turf to calculate recommendation data
      List<TurfRecommendationModel> recommendations = [];

      for (var turf in turfs) {
        try {
          // Calculate distance (if location available)
          double distanceKm = 0.0;
          if (userPosition != null && turf.address.isNotEmpty) {
            // Parse turf coordinates from address or use a default
            // For now, we'll use a placeholder - you should store lat/lon in TurfModel
            // Using Dhaka coordinates as fallback
            distanceKm = DistanceCalculator.calculateDistance(
              lat1: userPosition.latitude,
              lon1: userPosition.longitude,
              lat2: 23.8103, // Placeholder - should come from turf data
              lon2: 90.4125, // Placeholder - should come from turf data
            );
          }

          // Get lowest discounted price and max discount
          final pricingData = await _getLowestDiscountedPrice(turf);
          final lowestPrice = pricingData['lowestPrice'] as double;
          final maxDiscount = pricingData['maxDiscount'] as double;

          // Get available slot count
          final availableSlots = await _getAvailableSlotCount(turf.turfId);

          // Skip turfs with no available slots
          if (availableSlots == 0) {
            debugPrint('⏭️ Skipping ${turf.name} - no available slots');
            continue;
          }

          // Calculate recommendation score
          final score = _calculateRecommendationScore(
            distanceKm: distanceKm,
            rating: turf.rating,
            totalReviews: turf.totalReviews,
            discountPercentage: maxDiscount,
            availableSlots: availableSlots,
            hasLocation: userPosition != null,
          );

          recommendations.add(TurfRecommendationModel(
            turf: turf,
            distanceKm: distanceKm,
            lowestDiscountedPrice: lowestPrice,
            maxDiscountPercentage: maxDiscount,
            availableSlots: availableSlots,
            recommendationScore: score,
          ));

          debugPrint('✅ ${turf.name}: score=${score.toStringAsFixed(2)}, '
              'distance=${distanceKm.toStringAsFixed(1)}km, '
              'price=₹$lowestPrice, discount=$maxDiscount%');
        } catch (e) {
          debugPrint('❌ Error processing turf ${turf.name}: $e');
          // Continue with next turf
        }
      }

      // 4. Sort by recommendation score (highest first)
      recommendations.sort((a, b) => b.recommendationScore.compareTo(a.recommendationScore));

      // 5. Return top N recommendations
      final topRecommendations = recommendations.take(limit).toList();
      debugPrint('🎯 Returning ${topRecommendations.length} recommendations');

      return topRecommendations;
    } catch (e) {
      debugPrint('❌ Error getting recommendations: $e');
      return [];
    }
  }

  /// Calculate weighted recommendation score
  /// Weights: 40% distance, 30% rating, 20% discount, 10% availability
  double _calculateRecommendationScore({
    required double distanceKm,
    required double rating,
    required int totalReviews,
    required double discountPercentage,
    required int availableSlots,
    required bool hasLocation,
  }) {
    // Distance score (40% weight)
    double distanceScore = 0.0;
    if (hasLocation) {
      distanceScore = DistanceCalculator.calculateDistanceScore(distanceKm);
    } else {
      // If no location, give neutral score
      distanceScore = 0.5;
    }

    // Rating score (30% weight)
    // Normalize rating to 0-1 and apply review count weight
    double ratingScore = rating / 5.0;
    // Apply review count multiplier (more reviews = more confidence)
    // Reviews: 0-10 = 0.5x, 10-50 = 0.75x, 50+ = 1.0x
    double reviewMultiplier = totalReviews >= 50 
        ? 1.0 
        : totalReviews >= 10 
            ? 0.75 
            : 0.5;
    ratingScore *= reviewMultiplier;

    // Discount score (20% weight)
    // Normalize discount percentage to 0-1 (assuming max 50% discount)
    double discountScore = (discountPercentage / 50.0).clamp(0.0, 1.0);

    // Availability score (10% weight)
    // Normalize available slots (assuming 10+ slots is excellent)
    double availabilityScore = (availableSlots / 10.0).clamp(0.0, 1.0);

    // Calculate weighted final score (0-100)
    final finalScore = (
      (distanceScore * 40.0) +
      (ratingScore * 30.0) +
      (discountScore * 20.0) +
      (availabilityScore * 10.0)
    );

    return finalScore;
  }

  /// Get the lowest discounted price and maximum discount for a turf
  /// Returns map with 'lowestPrice' and 'maxDiscount'
  Future<Map<String, double>> _getLowestDiscountedPrice(TurfModel turf) async {
    try {
      // Get available slots for today and tomorrow
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      double lowestPrice = turf.pricePerHour;
      double maxDiscount = 0.0;

      // Check slots for today and tomorrow
      for (var date in [today, tomorrow]) {
        // Generate time slots based on turf hours
        final slots = _generateTimeSlots(turf, date);

        for (var slotTime in slots) {
          // Check if slot is already booked
          final isBooked = await _isSlotBooked(turf.turfId, slotTime);
          if (isBooked) continue;

          // Get ML pricing for this slot
          final pricing = await _mlPricingService.getPricingForSlot(
            turfId: turf.turfId,
            date: date,
            hourOfDay: slotTime.hour,
            basePrice: turf.pricePerHour,
          );

          if (pricing != null) {
            // Update lowest price
            if (pricing.dynamicPrice < lowestPrice) {
              lowestPrice = pricing.dynamicPrice;
            }
            // Update max discount
            if (pricing.discountPercentage > maxDiscount) {
              maxDiscount = pricing.discountPercentage.toDouble();
            }
          }
        }
      }

      return {
        'lowestPrice': lowestPrice,
        'maxDiscount': maxDiscount,
      };
    } catch (e) {
      debugPrint('❌ Error getting lowest price for ${turf.name}: $e');
      return {
        'lowestPrice': turf.pricePerHour,
        'maxDiscount': 0.0,
      };
    }
  }

  /// Generate time slots for a turf on a given date
  List<DateTime> _generateTimeSlots(TurfModel turf, DateTime date) {
    List<DateTime> slots = [];
    
    // Parse open and close times
    final openParts = turf.openTime.split(':');
    final closeParts = turf.closeTime.split(':');
    
    final openHour = int.parse(openParts[0]);
    final closeHour = int.parse(closeParts[0]);

    // Generate hourly slots
    for (int hour = openHour; hour < closeHour; hour++) {
      slots.add(DateTime(date.year, date.month, date.day, hour));
    }

    return slots;
  }

  /// Check if a slot is already booked
  Future<bool> _isSlotBooked(String turfId, DateTime slotTime) async {
    try {
      final endTime = slotTime.add(const Duration(hours: 1));
      
      final snapshot = await _firestore
          .collection('bookings')
          .where('turfId', isEqualTo: turfId)
          .where('startTime', isEqualTo: Timestamp.fromDate(slotTime))
          .where('status', isEqualTo: 'confirmed')
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('❌ Error checking slot booking: $e');
      return false; // Assume available if error
    }
  }

  /// Get count of available slots for a turf (today + tomorrow)
  Future<int> _getAvailableSlotCount(String turfId) async {
    try {
      // Get turf details
      final turfDoc = await _firestore.collection('turfs').doc(turfId).get();
      if (!turfDoc.exists) return 0;

      final turf = TurfModel.fromJson(turfDoc.data()!);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      int availableCount = 0;

      // Check slots for today and tomorrow
      for (var date in [today, tomorrow]) {
        final slots = _generateTimeSlots(turf, date);

        for (var slotTime in slots) {
          // Skip past slots for today
          if (date == today && slotTime.isBefore(now)) continue;

          final isBooked = await _isSlotBooked(turfId, slotTime);
          if (!isBooked) {
            availableCount++;
          }
        }
      }

      return availableCount;
    } catch (e) {
      debugPrint('❌ Error counting available slots: $e');
      return 0;
    }
  }
}
