import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String reviewId;
  final String turfId;
  final String userId;
  final String bookingId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReviewModel({
    required this.reviewId,
    required this.turfId,
    required this.userId,
    required this.bookingId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'reviewId': reviewId,
    'turfId': turfId,
    'userId': userId,
    'bookingId': bookingId,
    'userName': userName,
    'rating': rating,
    'comment': comment,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    reviewId: json['reviewId'] as String,
    turfId: json['turfId'] as String,
    userId: json['userId'] as String,
    bookingId: json['bookingId'] as String,
    userName: json['userName'] as String,
    rating: (json['rating'] as num).toDouble(),
    comment: json['comment'] as String,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
  );

  ReviewModel copyWith({
    String? reviewId,
    String? turfId,
    String? userId,
    String? bookingId,
    String? userName,
    double? rating,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ReviewModel(
    reviewId: reviewId ?? this.reviewId,
    turfId: turfId ?? this.turfId,
    userId: userId ?? this.userId,
    bookingId: bookingId ?? this.bookingId,
    userName: userName ?? this.userName,
    rating: rating ?? this.rating,
    comment: comment ?? this.comment,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
