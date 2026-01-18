import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;
  final String userId;
  final String turfId;
  final String ownerId;
  final String slotId;
  final String turfName;
  final String userName;
  final String userEmail;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final double totalPrice;
  final String status;
  final String paymentId;
  final String paymentStatus;
  final String qrCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // ML Dynamic Pricing fields (optional)
  final double? originalPrice;
  final int? discountApplied;
  final double? bookingProbability;

  BookingModel({
    required this.bookingId,
    required this.userId,
    required this.turfId,
    required this.ownerId,
    required this.slotId,
    required this.turfName,
    required this.userName,
    required this.userEmail,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.status,
    required this.paymentId,
    required this.paymentStatus,
    required this.qrCode,
    required this.createdAt,
    required this.updatedAt,
    this.originalPrice,
    this.discountApplied,
    this.bookingProbability,
  });

  Map<String, dynamic> toJson() => {
    'bookingId': bookingId,
    'userId': userId,
    'turfId': turfId,
    'ownerId': ownerId,
    'slotId': slotId,
    'turfName': turfName,
    'userName': userName,
    'userEmail': userEmail,
    'date': Timestamp.fromDate(date),
    'startTime': Timestamp.fromDate(startTime),
    'endTime': Timestamp.fromDate(endTime),
    'totalPrice': totalPrice,
    'status': status,
    'paymentId': paymentId,
    'paymentStatus': paymentStatus,
    'qrCode': qrCode,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    if (originalPrice != null) 'originalPrice': originalPrice,
    if (discountApplied != null) 'discountApplied': discountApplied,
    if (bookingProbability != null) 'bookingProbability': bookingProbability,
  };

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
    bookingId: json['bookingId'] as String,
    userId: json['userId'] as String,
    turfId: json['turfId'] as String,
    ownerId: json['ownerId'] as String,
    slotId: json['slotId'] as String,
    turfName: json['turfName'] as String,
    userName: json['userName'] as String,
    userEmail: json['userEmail'] as String,
    date: (json['date'] as Timestamp).toDate(),
    startTime: (json['startTime'] as Timestamp).toDate(),
    endTime: (json['endTime'] as Timestamp).toDate(),
    totalPrice: (json['totalPrice'] as num).toDouble(),
    status: json['status'] as String,
    paymentId: json['paymentId'] as String,
    paymentStatus: json['paymentStatus'] as String,
    qrCode: json['qrCode'] as String,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    originalPrice: json['originalPrice'] != null ? (json['originalPrice'] as num).toDouble() : null,
    discountApplied: json['discountApplied'] as int?,
    bookingProbability: json['bookingProbability'] != null ? (json['bookingProbability'] as num).toDouble() : null,
  );

  BookingModel copyWith({
    String? bookingId,
    String? userId,
    String? turfId,
    String? ownerId,
    String? slotId,
    String? turfName,
    String? userName,
    String? userEmail,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    double? totalPrice,
    String? status,
    String? paymentId,
    String? paymentStatus,
    String? qrCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? originalPrice,
    int? discountApplied,
    double? bookingProbability,
  }) => BookingModel(
    bookingId: bookingId ?? this.bookingId,
    userId: userId ?? this.userId,
    turfId: turfId ?? this.turfId,
    ownerId: ownerId ?? this.ownerId,
    slotId: slotId ?? this.slotId,
    turfName: turfName ?? this.turfName,
    userName: userName ?? this.userName,
    userEmail: userEmail ?? this.userEmail,
    date: date ?? this.date,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    totalPrice: totalPrice ?? this.totalPrice,
    status: status ?? this.status,
    paymentId: paymentId ?? this.paymentId,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    qrCode: qrCode ?? this.qrCode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    originalPrice: originalPrice ?? this.originalPrice,
    discountApplied: discountApplied ?? this.discountApplied,
    bookingProbability: bookingProbability ?? this.bookingProbability,
  );
}
