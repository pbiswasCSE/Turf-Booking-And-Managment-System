import 'package:cloud_firestore/cloud_firestore.dart';

class TurfModel {
  final String turfId;
  final String ownerId;
  final String name;
  final String description;
  final String location;
  final String address;
  final List<String> images;
  final double pricePerHour;
  final List<String> facilities;
  final double rating;
  final int totalReviews;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String openTime;   // "06:00"
  final String closeTime;  // "23:00"


  TurfModel({
    required this.turfId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.location,
    required this.address,
    required this.images,
    required this.pricePerHour,
    required this.facilities,
    required this.rating,
    required this.totalReviews,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.openTime,
    required this.closeTime,
  });

  Map<String, dynamic> toJson() => {
    'turfId': turfId,
    'ownerId': ownerId,
    'name': name,
    'description': description,
    'location': location,
    'address': address,
    'images': images,
    'pricePerHour': pricePerHour,
    'facilities': facilities,
    'rating': rating,
    'totalReviews': totalReviews,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'openTime': openTime,
    'closeTime': closeTime,
  };

  factory TurfModel.fromJson(Map<String, dynamic> json) => TurfModel(
    turfId: json['turfId'] as String,
    ownerId: json['ownerId'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    location: json['location'] as String,
    address: json['address'] as String,
    images: List<String>.from(json['images'] as List),
    pricePerHour: (json['pricePerHour'] as num).toDouble(),
    facilities: List<String>.from(json['facilities'] as List),
    rating: (json['rating'] as num).toDouble(),
    totalReviews: json['totalReviews'] as int,
    isActive: json['isActive'] as bool,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    openTime: json['openTime'] as String? ?? '06:00',
    closeTime: json['closeTime'] as String? ?? '23:00',
  );

  TurfModel copyWith({
    String? turfId,
    String? ownerId,
    String? name,
    String? description,
    String? location,
    String? address,
    List<String>? images,
    double? pricePerHour,
    List<String>? facilities,
    double? rating,
    int? totalReviews,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? openTime,
    String? closeTime,
  }) => TurfModel(
    turfId: turfId ?? this.turfId,
    ownerId: ownerId ?? this.ownerId,
    name: name ?? this.name,
    description: description ?? this.description,
    location: location ?? this.location,
    address: address ?? this.address,
    images: images ?? this.images,
    pricePerHour: pricePerHour ?? this.pricePerHour,
    facilities: facilities ?? this.facilities,
    rating: rating ?? this.rating,
    totalReviews: totalReviews ?? this.totalReviews,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    openTime: openTime ?? this.openTime,
    closeTime: closeTime ?? this.closeTime,
  );
}
