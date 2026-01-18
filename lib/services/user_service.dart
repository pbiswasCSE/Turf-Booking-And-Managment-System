import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:turf_time/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of all users for count
  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'user') // Assuming 'user' role
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList());
  }

  // Stream of all owners for count
  Stream<List<UserModel>> getAllOwners() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'owner') // Assuming 'owner' role
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList());
  }

  Stream<int> getTotalUsersCount() {
    return _firestore.collection('users').where('role', isEqualTo: 'user').snapshots().map((s) => s.size);
  }
  
  Stream<int> getTotalOwnersCount() {
     return _firestore.collection('users').where('role', isEqualTo: 'owner').snapshots().map((s) => s.size);
  }
}
