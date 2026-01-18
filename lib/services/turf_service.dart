import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:turf_time/models/turf_model.dart';

class TurfService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> addTurf(TurfModel turf) async {
    try {
      final docRef = await _firestore.collection('turfs').add(turf.toJson());
      await docRef.update({'turfId': docRef.id});
      return docRef.id;
    } catch (e) {
      debugPrint('Add turf error: $e');
      throw 'Failed to add turf';
    }
  }

  Future<void> updateTurf(TurfModel turf) async {
    try {
      await _firestore.collection('turfs').doc(turf.turfId).update(turf.toJson());
    } catch (e) {
      debugPrint('Update turf error: $e');
      throw 'Failed to update turf';
    }
  }

  Future<void> deleteTurf(String turfId) async {
    try {
      await _firestore.collection('turfs').doc(turfId).delete();
    } catch (e) {
      debugPrint('Delete turf error: $e');
      throw 'Failed to delete turf';
    }
  }

  Future<TurfModel?> getTurfById(String turfId) async {
    try {
      final doc = await _firestore.collection('turfs').doc(turfId).get();
      if (doc.exists) {
        return TurfModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Get turf error: $e');
      return null;
    }
  }

  Stream<List<TurfModel>> getAllTurfs() {
    return _firestore.collection('turfs').where('isActive', isEqualTo: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => TurfModel.fromJson(doc.data())).toList(),
    );
  }

  Stream<List<TurfModel>> getTurfsByOwner(String ownerId) {
    return _firestore.collection('turfs').where('ownerId', isEqualTo: ownerId).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => TurfModel.fromJson(doc.data())).toList(),
    );
  }

  Future<List<TurfModel>> searchTurfs(String query) async {
    try {
      final snapshot = await _firestore.collection('turfs').where('isActive', isEqualTo: true).get();
      final allTurfs = snapshot.docs.map((doc) => TurfModel.fromJson(doc.data())).toList();
      return allTurfs.where((turf) =>
      turf.name.toLowerCase().contains(query.toLowerCase()) ||
          turf.location.toLowerCase().contains(query.toLowerCase())
      ).toList();
    } catch (e) {
      debugPrint('Search turfs error: $e');
      return [];
    }
  }

  Future<void> updateTurfRating(String turfId, double newRating, int totalReviews) async {
    try {
      await _firestore.collection('turfs').doc(turfId).update({
        'rating': newRating,
        'totalReviews': totalReviews,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      debugPrint('Update rating error: $e');
      throw 'Failed to update turf rating';
    }
  }
}
