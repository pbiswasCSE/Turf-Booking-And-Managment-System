import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:turf_time/models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createTransaction(TransactionModel transaction) async {
    try {
      final docRef = await _firestore.collection('transactions').add(transaction.toJson());
      await docRef.update({'transactionId': docRef.id});
    } catch (e) {
      debugPrint('Create transaction error: $e');
      throw 'Failed to create transaction';
    }
  }

  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => TransactionModel.fromJson(doc.data())).toList());
  }

  Stream<List<TransactionModel>> getOwnerTransactions(String ownerId) {
    return _firestore
        .collection('transactions')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => TransactionModel.fromJson(doc.data())).toList());
  }

  Stream<List<TransactionModel>> getAllTransactions() {
    return _firestore
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => TransactionModel.fromJson(doc.data())).toList());
  }

  Future<Map<String, double>> getMonthlyStats(String? ownerId) async {
    try {
      final now = DateTime.now();
      final monthsData = <String, double>{};

      for (int i = 5; i >= 0; i--) {
        final monthDate = DateTime(now.year, now.month - i, 1);
        final nextMonth = DateTime(now.year, now.month - i + 1, 1);

        Query query = _firestore
            .collection('transactions')
            .where('status', isEqualTo: 'completed')
            .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(monthDate))
            .where('createdAt', isLessThan: Timestamp.fromDate(nextMonth));

        if (ownerId != null) {
          query = query.where('ownerId', isEqualTo: ownerId);
        }

        final snapshot = await query.get();
        final total = snapshot.docs.fold<double>(
          0,
              (sum, doc) => sum + (TransactionModel.fromJson(doc.data() as Map<String, dynamic>).amount),
        );

        final monthKey = '${monthDate.month}/${monthDate.year}';
        monthsData[monthKey] = total;
      }

      return monthsData;
    } catch (e) {
      debugPrint('Get monthly stats error: $e');
      return {};
    }
  }

  Future<double> getTotalRevenue(String? ownerId) async {
    try {
      Query query = _firestore
          .collection('transactions')
          .where('status', isEqualTo: 'completed');

      if (ownerId != null) {
        query = query.where('ownerId', isEqualTo: ownerId);
      }

      final snapshot = await query.get();
      return snapshot.docs.fold<double>(
        0,
            (sum, doc) => sum + (TransactionModel.fromJson(doc.data() as Map<String, dynamic>).amount),
      );
    } catch (e) {
      debugPrint('Get total revenue error: $e');
      return 0.0;
    }
  }
}
