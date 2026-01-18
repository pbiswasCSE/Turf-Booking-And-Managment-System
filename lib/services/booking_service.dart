import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:turf_time/models/booking_model.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui' as ui;
import 'dart:convert';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> generateQRCode(Map<String, dynamic> data) async {
    try {
      final qrPainter = QrPainter(
        data: jsonEncode(data),
        version: QrVersions.auto,
        color: const ui.Color(0xFF000000),
        emptyColor: const ui.Color(0xFFFFFFFF),
      );

      final pictureRecorder = ui.PictureRecorder();
      final canvas = ui.Canvas(pictureRecorder);
      qrPainter.paint(canvas, const ui.Size(300, 300));
      final picture = pictureRecorder.endRecording();
      final image = await picture.toImage(300, 300);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      return base64Encode(bytes);
    } catch (e) {
      debugPrint('QR generation error: $e');
      return '';
    }
  }

  // ⚡ BATCH BOOKING (Legacy-Safe)
  Future<void> createBatchBookings(List<BookingModel> bookings) async {
    try {
      // 1. Perform a query-based check for conflicts
      // We check if any "confirmed" booking exists for these slotIds.
      for (final booking in bookings) {
        final querySnapshot = await _firestore
            .collection('bookings')
            .where('slotId', isEqualTo: booking.slotId)
            .where('status', isEqualTo: 'confirmed')
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          throw 'Slot ${booking.slotId.split('_').last} is already booked!';
        }
      }

      // 2. Batch Write (using Batch, not Transaction, to avoid read-requirement issues if any)
      // Transactions require reading the *exact* document you write to if you want locking.
      // Since we can't easily lock a phantom document without custom IDs (which failed),
      // we use a WriteBatch for atomicity of the *creates*.
      final batch = _firestore.batch();
      
      for (final booking in bookings) {
        final docRef = _firestore.collection('bookings').doc(); // Auto-ID
        
        // Ensure the model has the generated ID
        final bookingWithId = booking.copyWith(
          bookingId: docRef.id,
          status: 'confirmed',
        );
        
        batch.set(docRef, bookingWithId.toJson());
      }

      await batch.commit();

    } catch (e) {
      debugPrint('Batch booking error: $e');
      if (e.toString().contains('already booked')) {
        rethrow;
      }
      // Re-throw full error for debugging if needed, or user friendly
      throw 'Booking failed: $e';
    }
  }

  // Legacy/Single support (wraps batch)
  Future<String> createBooking(BookingModel booking) async {
    final qrData = {
      'turfName': booking.turfName,
      'userName': booking.userName,
      'date': booking.date.toIso8601String(),
      'startTime': booking.startTime.toIso8601String(),
      'endTime': booking.endTime.toIso8601String(),
    };
    final qrCode = await generateQRCode(qrData); // Generate outside trans
    final readyBooking = booking.copyWith(qrCode: qrCode);
    
    await createBatchBookings([readyBooking]);
    return 'Success'; // ID not returned from batch, but flow succeeds
  }







  Stream<List<BookingModel>> getBookingForTurfByDate(String turfId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection('bookings')
        .where('turfId', isEqualTo: turfId)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('startTime', isLessThan: Timestamp.fromDate(endOfDay))
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList());
  }

  Stream<List<BookingModel>> getUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList());
  }

  Stream<List<BookingModel>> getOwnerBookings(String ownerId) {
    return _firestore
        .collection('bookings')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList());
  }

  Stream<List<BookingModel>> getAllBookings() {
    return _firestore
        .collection('bookings')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList());
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      debugPrint('Update booking error: $e');
      throw 'Failed to update booking status';
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await updateBookingStatus(bookingId, 'cancelled');
    } catch (e) {
      debugPrint('Cancel booking error: $e');
      throw 'Failed to cancel booking';
    }
  }

  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        return BookingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Get booking error: $e');
      return null;
    }
  }
}
