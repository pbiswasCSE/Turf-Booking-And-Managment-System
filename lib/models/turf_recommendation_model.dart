import 'package:turf_time/models/turf_model.dart';

/// Model representing a turf with recommendation data
class TurfRecommendationModel {
  final TurfModel turf;
  final double distanceKm;
  final double lowestDiscountedPrice;
  final double maxDiscountPercentage;
  final int availableSlots;
  final double recommendationScore;

  TurfRecommendationModel({
    required this.turf,
    required this.distanceKm,
    required this.lowestDiscountedPrice,
    required this.maxDiscountPercentage,
    required this.availableSlots,
    required this.recommendationScore,
  });

  /// Get display distance (e.g., "2.5 km")
  String get displayDistance {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  /// Check if there's a discount
  bool get hasDiscount => maxDiscountPercentage > 0;

  /// Get display discount percentage (e.g., "25%")
  String get displayDiscount => '${maxDiscountPercentage.toInt()}%';

  /// Get display discounted price (rounded)
  int get displayPrice => lowestDiscountedPrice.round();

  /// Get display base price (rounded)
  int get displayBasePrice => turf.pricePerHour.round();

  /// Copy with method for creating modified instances
  TurfRecommendationModel copyWith({
    TurfModel? turf,
    double? distanceKm,
    double? lowestDiscountedPrice,
    double? maxDiscountPercentage,
    int? availableSlots,
    double? recommendationScore,
  }) {
    return TurfRecommendationModel(
      turf: turf ?? this.turf,
      distanceKm: distanceKm ?? this.distanceKm,
      lowestDiscountedPrice: lowestDiscountedPrice ?? this.lowestDiscountedPrice,
      maxDiscountPercentage: maxDiscountPercentage ?? this.maxDiscountPercentage,
      availableSlots: availableSlots ?? this.availableSlots,
      recommendationScore: recommendationScore ?? this.recommendationScore,
    );
  }

  @override
  String toString() {
    return 'TurfRecommendation(${turf.name}, distance: ${displayDistance}, '
        'price: ₹$displayPrice, discount: $displayDiscount, score: ${recommendationScore.toStringAsFixed(2)})';
  }
}
