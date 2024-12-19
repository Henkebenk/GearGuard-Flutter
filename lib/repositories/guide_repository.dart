import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/guide_model.dart';

/// Repository that handles all Firestore operations related to maintenance guides
class GuideRepository {
  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Returns a stream of all guides, sorted by creation date
  Stream<List<GuideModel>> getGuides() {
    return _firestore
        .collection('guides')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GuideModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Returns a stream of guides filtered by category
  Stream<List<GuideModel>> getGuidesByCategory(String category) {
    return _firestore
        .collection('guides')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GuideModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Returns a single guide by its ID, null if none is found
  Future<GuideModel?> getGuideById(String id) async {
    final doc = await _firestore.collection('guides').doc(id).get();
    if (!doc.exists) return null;
    return GuideModel.fromMap(doc.data()!, doc.id);
  }
}
