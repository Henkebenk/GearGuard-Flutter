import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/forum_post_model.dart';
import 'package:gearguard/models/maintenance_model.dart';

/// Repository that handles all Firestore operations related to maintenance records
class MaintenanceRepository {
  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Adds a new maintenance record to Firestore
  Future<void> addMaintenance(MaintenanceModel maintenance) async {
    await _firestore
        .collection('users')
        .doc(maintenance.userId)
        .collection('maintenances')
        .doc(maintenance.id)
        .set(maintenance.toMap());
  }

  // Returns a stream of maintenance records for a specific user
  Stream<List<MaintenanceModel>> getUserMaintenanceStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('maintenances')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MaintenanceModel.fromMap(doc.data()))
            .toList());
  }

  // Returns a stream of forum posts filtered by category
  Stream<List<ForumPostModel>> getPostsByCategory(String category) {
    return _firestore
        .collection('forumPosts')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ForumPostModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
