import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:turf_time/models/review_model.dart';
import 'package:turf_time/services/turf_service.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TurfService _turfService = TurfService();

  Future<void> addReview(ReviewModel review) async {
    try {
      final docRef = await _firestore.collection('reviews').add(review.toJson());
      await docRef.update({'reviewId': docRef.id});

      final reviews = await getReviewsByTurf(review.turfId);
      final totalRating = reviews.fold<double>(0, (sum, r) => sum + r.rating);
      final averageRating = totalRating / reviews.length;

      await _turfService.updateTurfRating(review.turfId, averageRating, reviews.length);
    } catch (e) {
      debugPrint('Add review error: $e');
      throw 'Failed to add review';
    }
  }

  Future<List<ReviewModel>> getReviewsByTurf(String turfId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('turfId', isEqualTo: turfId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => ReviewModel.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint('Get reviews error: $e');
      return [];
    }
  }

  Stream<List<ReviewModel>> getReviewsByTurfStream(String turfId) {
    return _firestore
        .collection('reviews')
        .where('turfId', isEqualTo: turfId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ReviewModel.fromJson(doc.data())).toList());
  }

  Future<void> deleteReview(String reviewId, String turfId) async {
    try {
      await _firestore.collection('reviews').doc(reviewId).delete();

      final reviews = await getReviewsByTurf(turfId);
      if (reviews.isEmpty) {
        await _turfService.updateTurfRating(turfId, 0.0, 0);
      } else {
        final totalRating = reviews.fold<double>(0, (sum, r) => sum + r.rating);
        final averageRating = totalRating / reviews.length;
        await _turfService.updateTurfRating(turfId, averageRating, reviews.length);
      }
    } catch (e) {
      debugPrint('Delete review error: $e');
      throw 'Failed to delete review';
    }
  }

  Future<bool> hasUserReviewedBooking(String userId, String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('userId', isEqualTo: userId)
          .where('bookingId', isEqualTo: bookingId)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Check review error: $e');
      return false;
    }
  }
}
