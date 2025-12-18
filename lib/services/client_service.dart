// File: services/client_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ClientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetch all workers or filter by a specific skill
  Future<List<Map<String, dynamic>>> fetchWorkers({String? skill}) async {
    Query query = _firestore
        .collection('users')
        .where('role', isEqualTo: 'worker');

    if (skill != null && skill.isNotEmpty) {
      query = query.where('public_profile.services.$skill', isEqualTo: true);
    }

    final snapshot = await query.get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['uid'] = doc.id; // Attach UID for easy reference
      return data;
    }).toList();
  }

  /// Real-time stream of workers (for StreamBuilder)
  Stream<List<Map<String, dynamic>>> workersStream({String? skill}) {
    Query query = _firestore
        .collection('users')
        .where('role', isEqualTo: 'worker');

    if (skill != null && skill.isNotEmpty) {
      query = query.where('public_profile.services.$skill', isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['uid'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Check if the client has an active subscription with a worker
  Future<bool> hasSubscribed(String clientId, String workerId) async {
    final snapshot = await _firestore
        .collection('subscriptions')
        .where('client_id', isEqualTo: clientId)
        .where('worker_id', isEqualTo: workerId)
        .where('status', isEqualTo: 'active')
        .get();

    return snapshot.docs.isNotEmpty;
  }

  /// Subscribe a client to a worker
  Future<void> subscribeToWorker({
    required String clientId,
    required String workerId,
    bool paid = false,
  }) async {
    final alreadySubscribed = await hasSubscribed(clientId, workerId);
    if (alreadySubscribed) return;

    await _firestore.collection('subscriptions').add({
      'client_id': clientId,
      'worker_id': workerId,
      'status': 'active',
      'paid': paid,
      'created_at': FieldValue.serverTimestamp(),
      'expires_at': null,
    });
  }

  /// Fetch only public profile of a worker
  Future<Map<String, dynamic>> fetchWorkerPublicProfile(String workerId) async {
    final doc = await _firestore.collection('users').doc(workerId).get();
    if (!doc.exists) return {};
    return doc.data()?['public_profile'] as Map<String, dynamic>? ?? {};
  }

  /// Fetch private profile of a worker if client is subscribed
  Future<Map<String, dynamic>> fetchWorkerPrivateProfile({
    required String clientId,
    required String workerId,
  }) async {
    final isSubscribed = await hasSubscribed(clientId, workerId);
    if (!isSubscribed) return {};

    final doc = await _firestore.collection('users').doc(workerId).get();
    if (!doc.exists) return {};
    return doc.data()?['private_profile'] as Map<String, dynamic>? ?? {};
  }
}
