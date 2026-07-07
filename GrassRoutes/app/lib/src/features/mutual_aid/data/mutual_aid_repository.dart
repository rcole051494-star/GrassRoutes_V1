import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/mutual_aid_request.dart';

final mutualAidRepositoryProvider = Provider<MutualAidRepository>((ref) {
  return MutualAidRepository(FirebaseFirestore.instance);
});

final mutualAidRequestsProvider = StreamProvider<List<MutualAidRequest>>((ref) {
  final repo = ref.watch(mutualAidRepositoryProvider);
  return repo.watchRequests();
});

class MutualAidRepository {
  final FirebaseFirestore _firestore;

  MutualAidRepository(this._firestore);

  Stream<List<MutualAidRequest>> watchRequests() {
    return _firestore
        .collection('mutual_aid_requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MutualAidRequest.fromFirestore(doc))
            .toList());
  }

  Future<void> createRequest(MutualAidRequest request) async {
    await _firestore
        .collection('mutual_aid_requests')
        .doc(request.id)
        .set(request.toFirestore());
  }
}
