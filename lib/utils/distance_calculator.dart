import 'dart:math' show cos, sqrt, asin;

/// Utility class for calculating distances between geographic coordinates
class DistanceCalculator {
  /// Calculate distance between two points using Haversine formula
  /// Returns distance in kilometers
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    // Haversine formula
    const double earthRadiusKm = 6371.0;

    // Convert degrees to radians
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final lat1Rad = _toRadians(lat1);
    final lat2Rad = _toRadians(lat2);

    // Haversine formula
    final a = _haversin(dLat) + cos(lat1Rad) * cos(lat2Rad) * _haversin(dLon);
    final c = 2 * asin(sqrt(a));

    return earthRadiusKm * c;
  }

  /// Convert degrees to radians
  static double _toRadians(double degrees) {
    return degrees * (3.14159265359 / 180.0);
  }

  /// Haversine function: sin²(θ/2)
  static double _haversin(double angle) {
    final sinHalf = (1 - cos(angle)) / 2;
    return sinHalf;
  }

  /// Normalize distance to a score between 0 and 1
  /// Closer distances get higher scores
  /// maxDistance: maximum distance to consider (default 50 km)
  static double normalizeDistance(double distanceKm, {double maxDistance = 50.0}) {
    if (distanceKm >= maxDistance) return 0.0;
    if (distanceKm <= 0) return 1.0;
    
    // Inverse linear normalization: closer = higher score
    return 1.0 - (distanceKm / maxDistance);
  }

  /// Calculate distance score with exponential decay
  /// This gives more weight to very close locations
  static double calculateDistanceScore(double distanceKm) {
    // Exponential decay: score drops faster for farther distances
    // At 0 km: score = 1.0
    // At 5 km: score ≈ 0.6
    // At 10 km: score ≈ 0.37
    // At 20 km: score ≈ 0.14
    const double decayRate = 0.1;
    return 1.0 / (1.0 + decayRate * distanceKm);
  }
}
