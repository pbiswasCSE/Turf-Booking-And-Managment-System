/// Dynamic pricing model for ML-powered price calculations
class DynamicPricingModel {
  final double bookingProbability;
  final double dynamicPrice;
  final double basePrice;
  final int discountPercentage;
  final String pricingTier;

  DynamicPricingModel({
    required this.bookingProbability,
    required this.dynamicPrice,
    required this.basePrice,
    required this.discountPercentage,
    required this.pricingTier,
  });

  /// Create from API JSON response
  factory DynamicPricingModel.fromJson(Map<String, dynamic> json) {
    return DynamicPricingModel(
      bookingProbability: (json['booking_probability'] as num).toDouble(),
      dynamicPrice: (json['dynamic_price'] as num).toDouble(),
      basePrice: (json['base_price'] as num).toDouble(),
      discountPercentage: json['discount_percentage'] as int,
      pricingTier: json['pricing_tier'] as String,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'booking_probability': bookingProbability,
    'dynamic_price': dynamicPrice,
    'base_price': basePrice,
    'discount_percentage': discountPercentage,
    'pricing_tier': pricingTier,
  };

  /// Check if discount is applied
  bool get hasDiscount => discountPercentage > 0;

  /// Check if this is low demand pricing
  bool get isLowDemand => pricingTier == 'low_demand';

  /// Check if this is high demand pricing
  bool get isHighDemand => pricingTier == 'high_demand';

  /// Get display price (rounded to nearest integer)
  int get displayPrice => dynamicPrice.round();

  /// Get display base price (rounded to nearest integer)
  int get displayBasePrice => basePrice.round();

  @override
  String toString() {
    return 'DynamicPricing(probability: ${bookingProbability.toStringAsFixed(2)}, '
        'price: $displayPrice, discount: $discountPercentage%, tier: $pricingTier)';
  }
}
