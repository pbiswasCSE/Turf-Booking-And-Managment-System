import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:turf_time/models/dynamic_pricing_model.dart';

/// Service for ML-powered dynamic pricing
class MLPricingService {
  // API base URL - use 10.0.2.2 for Android emulator to access host machine
  // For web, use localhost. For physical devices, use your machine's IP address
  static String get _baseUrl {
    // Use 10.0.2.2 for Android emulator, localhost for web
    if (kIsWeb) {
      return 'http://localhost:8000';
    } else {
      // For Android emulator - 10.0.2.2 maps to host machine's localhost
      return 'http://10.0.2.2:8000';
    }
  }
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Predict booking demand for a specific slot
  Future<double?> predictDemand({
    required int dayOfWeek,
    required int hourOfDay,
    required bool isWeekend,
    required double basePrice,
    required double averageBookingRatio,
    required int previousBookingCount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/predict-demand'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'day_of_week': dayOfWeek,
          'hour_of_day': hourOfDay,
          'is_weekend': isWeekend ? 1 : 0,
          'base_price': basePrice,
          'average_booking_ratio': averageBookingRatio,
          'previous_booking_count': previousBookingCount,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['booking_probability'] as num).toDouble();
      } else {
        debugPrint('❌ Predict demand failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Predict demand error: $e');
      return null;
    }
  }

  /// Calculate dynamic price for a specific slot
  Future<DynamicPricingModel?> calculateDynamicPrice({
    required int dayOfWeek,
    required int hourOfDay,
    required bool isWeekend,
    required double basePrice,
    required double averageBookingRatio,
    required int previousBookingCount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/calculate-price'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'day_of_week': dayOfWeek,
          'hour_of_day': hourOfDay,
          'is_weekend': isWeekend ? 1 : 0,
          'base_price': basePrice,
          'average_booking_ratio': averageBookingRatio,
          'previous_booking_count': previousBookingCount,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DynamicPricingModel.fromJson(data);
      } else {
        debugPrint('❌ Calculate price failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Calculate price error: $e');
      return null;
    }
  }

  /// Get historical booking ratio for a turf (last 30 days)
  Future<double> getHistoricalBookingRatio(String turfId) async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      // Get all bookings for this turf in last 30 days
      final snapshot = await _firestore
          .collection('bookings')
          .where('turfId', isEqualTo: turfId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
          .where('status', isEqualTo: 'confirmed')
          .get();

      if (snapshot.docs.isEmpty) {
        // No historical data, return default
        return 0.3; // Default 30% booking rate
      }

      // Calculate ratio based on number of bookings
      // Assuming average turf has ~17 hours/day * 30 days = 510 possible slots
      final totalPossibleSlots = 510;
      final bookedSlots = snapshot.docs.length;
      final ratio = bookedSlots / totalPossibleSlots;

      return ratio.clamp(0.0, 1.0);
    } catch (e) {
      debugPrint('❌ Error getting historical ratio: $e');
      return 0.3; // Default fallback
    }
  }

  /// Get previous booking count for a specific slot
  Future<int> getPreviousBookingCount({
    required String turfId,
    required DateTime date,
    required int hourOfDay,
  }) async {
    try {
      // Look back 60 days for this same time slot
      final sixtyDaysAgo = DateTime.now().subtract(const Duration(days: 60));
      
      // Get bookings for same hour of day
      final snapshot = await _firestore
          .collection('bookings')
          .where('turfId', isEqualTo: turfId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(sixtyDaysAgo))
          .where('status', isEqualTo: 'confirmed')
          .get();

      // Filter by hour (since we can't query on hour directly)
      int count = 0;
      for (var doc in snapshot.docs) {
        final startTime = (doc.data()['startTime'] as Timestamp).toDate();
        if (startTime.hour == hourOfDay) {
          count++;
        }
      }

      return count.clamp(0, 10); // Cap at 10
    } catch (e) {
      debugPrint('❌ Error getting previous booking count: $e');
      return 0; // Default fallback
    }
  }

  /// Get dynamic pricing for a slot (convenience method)
  Future<DynamicPricingModel?> getPricingForSlot({
    required String turfId,
    required DateTime date,
    required int hourOfDay,
    required double basePrice,
  }) async {
    try {
      // Calculate features
      final dayOfWeek = date.weekday; // 1=Monday, 7=Sunday
      final isWeekend = dayOfWeek >= 6;
      
      // Get historical data
      final averageBookingRatio = await getHistoricalBookingRatio(turfId);
      final previousBookingCount = await getPreviousBookingCount(
        turfId: turfId,
        date: date,
        hourOfDay: hourOfDay,
      );

      // Calculate dynamic price
      return await calculateDynamicPrice(
        dayOfWeek: dayOfWeek,
        hourOfDay: hourOfDay,
        isWeekend: isWeekend,
        basePrice: basePrice,
        averageBookingRatio: averageBookingRatio,
        previousBookingCount: previousBookingCount,
      );
    } catch (e) {
      debugPrint('❌ Error getting pricing for slot: $e');
      return null;
    }
  }

  /// Check if ML API is available
  Future<bool> checkAPIHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
      ).timeout(const Duration(seconds: 3));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ API health check failed: $e');
      return false;
    }
  }
}
