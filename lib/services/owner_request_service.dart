import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:turf_time/models/owner_request_model.dart';
import 'package:turf_time/services/auth_service.dart';

class OwnerRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  Future<void> submitOwnerRequest(OwnerRequestModel request) async {
    try {
      final docRef = await _firestore.collection('ownerRequests').add(request.toJson());
      await docRef.update({'requestId': docRef.id});
    } catch (e) {
      debugPrint('Submit request error: $e');
      throw 'Failed to submit owner request';
    }
  }

  Stream<List<OwnerRequestModel>> getAllRequests() {
    return _firestore
        .collection('ownerRequests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => OwnerRequestModel.fromJson(doc.data())).toList());
  }

  Stream<List<OwnerRequestModel>> getPendingRequests() {
    return _firestore
        .collection('ownerRequests')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => OwnerRequestModel.fromJson(doc.data())).toList());
  }
  
  Stream<List<OwnerRequestModel>> getRejectedRequests() {
    return _firestore
        .collection('ownerRequests')
        .where('status', isEqualTo: 'rejected')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => OwnerRequestModel.fromJson(doc.data())).toList());
  }

  Future<void> approveRequest(String requestId, String userId, String adminNote) async {
    try {
      await _firestore.collection('ownerRequests').doc(requestId).update({
        'status': 'approved',
        'adminNote': adminNote,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      await _authService.updateUserRole(userId, 'owner');
    } catch (e) {
      debugPrint('Approve request error: $e');
      throw 'Failed to approve request';
    }
  }

  Future<void> rejectRequest(String requestId, String adminNote) async {
    try {
      await _firestore.collection('ownerRequests').doc(requestId).update({
        'status': 'rejected',
        'adminNote': adminNote,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      debugPrint('Reject request error: $e');
      throw 'Failed to reject request';
    }
  }

  Future<OwnerRequestModel?> getUserPendingRequest(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('ownerRequests')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();

      if (snapshot.docs.isNotEmpty) {
        return OwnerRequestModel.fromJson(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      debugPrint('Get user request error: $e');
      return null;
    }
  }
}
