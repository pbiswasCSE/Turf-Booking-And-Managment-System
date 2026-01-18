import 'package:cloud_firestore/cloud_firestore.dart';

class OwnerRequestModel {
  final String requestId;
  final String userId;
  final String userName;
  final String userEmail;
  final String phone;
  final String businessName;
  final String businessAddress;
  final String description;
  final String status;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime updatedAt;

  OwnerRequestModel({
    required this.requestId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.phone,
    required this.businessName,
    required this.businessAddress,
    required this.description,
    required this.status,
    this.adminNote,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'userId': userId,
    'userName': userName,
    'userEmail': userEmail,
    'phone': phone,
    'businessName': businessName,
    'businessAddress': businessAddress,
    'description': description,
    'status': status,
    'adminNote': adminNote,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory OwnerRequestModel.fromJson(Map<String, dynamic> json) => OwnerRequestModel(
    requestId: json['requestId'] as String,
    userId: json['userId'] as String,
    userName: json['userName'] as String,
    userEmail: json['userEmail'] as String,
    phone: json['phone'] as String,
    businessName: json['businessName'] as String,
    businessAddress: json['businessAddress'] as String,
    description: json['description'] as String,
    status: json['status'] as String,
    adminNote: json['adminNote'] as String?,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
  );

  OwnerRequestModel copyWith({
    String? requestId,
    String? userId,
    String? userName,
    String? userEmail,
    String? phone,
    String? businessName,
    String? businessAddress,
    String? description,
    String? status,
    String? adminNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => OwnerRequestModel(
    requestId: requestId ?? this.requestId,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    userEmail: userEmail ?? this.userEmail,
    phone: phone ?? this.phone,
    businessName: businessName ?? this.businessName,
    businessAddress: businessAddress ?? this.businessAddress,
    description: description ?? this.description,
    status: status ?? this.status,
    adminNote: adminNote ?? this.adminNote,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
