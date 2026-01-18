import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:turf_time/models/time_slot_model.dart';

class SlotService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createTimeSlot(TimeSlotModel slot) async {
    try {
      final docRef = await _firestore.collection('timeSlots').add(slot.toJson());
      await docRef.update({'slotId': docRef.id});
    } catch (e) {
      debugPrint('Create slot error: $e');
      throw 'Failed to create time slot';
    }
  }

  Future<List<TimeSlotModel>> getAvailableSlots(String turfId, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await _firestore
          .collection('timeSlots')
          .where('turfId', isEqualTo: turfId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      return snapshot.docs.map((doc) => TimeSlotModel.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint('Get slots error: $e');
      return [];
    }
  }

  Future<void> updateSlotStatus(String slotId, bool isBooked, String? bookedBy) async {
    try {
      await _firestore.collection('timeSlots').doc(slotId).update({
        'isBooked': isBooked,
        'bookedBy': bookedBy,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      debugPrint('Update slot error: $e');
      throw 'Failed to update slot status';
    }
  }

  Future<void> deleteSlot(String slotId) async {
    try {
      await _firestore.collection('timeSlots').doc(slotId).delete();
    } catch (e) {
      debugPrint('Delete slot error: $e');
      throw 'Failed to delete slot';
    }
  }

  Future<void> createSlotsForTurf(String turfId, DateTime date, double pricePerHour) async {
    try {
      final slots = <TimeSlotModel>[];
      for (int hour = 6; hour < 23; hour++) {
        final startTime = DateTime(date.year, date.month, date.day, hour);
        final endTime = DateTime(date.year, date.month, date.day, hour + 1);

        slots.add(TimeSlotModel(
          slotId: '',
          turfId: turfId,
          date: date,
          startTime: startTime,
          endTime: endTime,
          price: pricePerHour,
          isBooked: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ));
      }

      for (final slot in slots) {
        await createTimeSlot(slot);
      }
    } catch (e) {
      debugPrint('Create slots error: $e');
      throw 'Failed to create slots for turf';
    }
  }
}
