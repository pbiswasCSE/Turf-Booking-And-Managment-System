import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String transactionId;
  final String bookingId;
  final String userId;
  final String ownerId;
  final String turfId;
  final double amount;
  final String paymentMethod;
  final String status;
  final String paymentGatewayId;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel({
    required this.transactionId,
    required this.bookingId,
    required this.userId,
    required this.ownerId,
    required this.turfId,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.paymentGatewayId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'transactionId': transactionId,
    'bookingId': bookingId,
    'userId': userId,
    'ownerId': ownerId,
    'turfId': turfId,
    'amount': amount,
    'paymentMethod': paymentMethod,
    'status': status,
    'paymentGatewayId': paymentGatewayId,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) => TransactionModel(
    transactionId: json['transactionId'] as String,
    bookingId: json['bookingId'] as String,
    userId: json['userId'] as String,
    ownerId: json['ownerId'] as String,
    turfId: json['turfId'] as String,
    amount: (json['amount'] as num).toDouble(),
    paymentMethod: json['paymentMethod'] as String,
    status: json['status'] as String,
    paymentGatewayId: json['paymentGatewayId'] as String,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
  );

  TransactionModel copyWith({
    String? transactionId,
    String? bookingId,
    String? userId,
    String? ownerId,
    String? turfId,
    double? amount,
    String? paymentMethod,
    String? status,
    String? paymentGatewayId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TransactionModel(
    transactionId: transactionId ?? this.transactionId,
    bookingId: bookingId ?? this.bookingId,
    userId: userId ?? this.userId,
    ownerId: ownerId ?? this.ownerId,
    turfId: turfId ?? this.turfId,
    amount: amount ?? this.amount,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    status: status ?? this.status,
    paymentGatewayId: paymentGatewayId ?? this.paymentGatewayId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
