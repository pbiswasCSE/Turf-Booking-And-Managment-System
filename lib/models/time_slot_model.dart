import 'package:cloud_firestore/cloud_firestore.dart';

class TimeSlotModel {
  final String slotId;
  final String turfId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final double price;
  final bool isBooked;
  final String? bookedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  TimeSlotModel({
    required this.slotId,
    required this.turfId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.isBooked,
    this.bookedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'slotId': slotId,
    'turfId': turfId,
    'date': Timestamp.fromDate(date),
    'startTime': Timestamp.fromDate(startTime),
    'endTime': Timestamp.fromDate(endTime),
    'price': price,
    'isBooked': isBooked,
    'bookedBy': bookedBy,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) => TimeSlotModel(
    slotId: json['slotId'] as String,
    turfId: json['turfId'] as String,
    date: (json['date'] as Timestamp).toDate(),
    startTime: (json['startTime'] as Timestamp).toDate(),
    endTime: (json['endTime'] as Timestamp).toDate(),
    price: (json['price'] as num).toDouble(),
    isBooked: json['isBooked'] as bool,
    bookedBy: json['bookedBy'] as String?,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt: (json['updatedAt'] as Timestamp).toDate(),
  );

  TimeSlotModel copyWith({
    String? slotId,
    String? turfId,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    double? price,
    bool? isBooked,
    String? bookedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TimeSlotModel(
    slotId: slotId ?? this.slotId,
    turfId: turfId ?? this.turfId,
    date: date ?? this.date,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    price: price ?? this.price,
    isBooked: isBooked ?? this.isBooked,
    bookedBy: bookedBy ?? this.bookedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
