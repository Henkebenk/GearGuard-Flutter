import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gearguard/models/guide_model.dart';

class GuideRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<GuideModel>> getGuides() {
    print("Getting guides!!!!!!!!!!!!!!!!");
    return _firestore
        .collection('guides')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GuideModel.fromMap(doc.data(), doc.id))
            .toList());
  }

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

  Future<GuideModel?> getGuideById(String id) async {
    final doc = await _firestore.collection('guides').doc(id).get();
    if (!doc.exists) return null;
    return GuideModel.fromMap(doc.data()!, doc.id);
  }
}
