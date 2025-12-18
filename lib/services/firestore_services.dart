// File: services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔍 Search workers by a single skill
  Future<List<Map<String, dynamic>>> searchWorkers(String skill) async {
    final snapshot = await _db
        .collection('workers')
        .where('skills', arrayContains: skill.toLowerCase())
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// 🔍 Search workers by multiple skills (comma-separated)
  Future<List<Map<String, dynamic>>> searchWorkersMultipleSkills(
    List<String> skills,
  ) async {
    final snapshot = await _db.collection('workers').get();
    final allWorkers = snapshot.docs.map((doc) => doc.data()).toList();

    // Filter locally: include workers with at least one matching skill
    final filtered = allWorkers.where((worker) {
      final workerSkills =
          (worker['skills'] as List<dynamic>?)
              ?.map((s) => s.toString().toLowerCase())
              .toList() ??
          [];
      return skills.any((skill) => workerSkills.contains(skill));
    }).toList();

    return filtered;
  }

  /// 📋 Fetch all workers (default list for client dashboard)
  Future<List<Map<String, dynamic>>> fetchAllWorkers() async {
    final snapshot = await _db.collection('workers').get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// 👤 Get a worker's profile by UID
  Future<Map<String, dynamic>?> getWorkerProfile(String uid) async {
    final doc = await _db.collection('workers').doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  /// 🤝 Get clients subscribed to a specific worker
  Future<List<Map<String, dynamic>>> getSubscribedClients(
    String workerId,
  ) async {
    final snapshot = await _db
        .collection('subscriptions')
        .where('workerId', isEqualTo: workerId)
        .get();

    // Fetch each subscribed client's data from 'clients' collection
    List<Map<String, dynamic>> clients = [];
    for (var doc in snapshot.docs) {
      final clientId = doc['clientId'];
      final clientDoc = await _db.collection('clients').doc(clientId).get();
      if (clientDoc.exists) clients.add(clientDoc.data()!);
    }

    return clients;
  }

  /// ➕ Add a new worker (optional)
  Future<void> addWorker(Map<String, dynamic> workerData) async {
    await _db.collection('workers').add(workerData);
  }

  /// ❌ Delete a worker by document ID
  Future<void> deleteWorker(String workerId) async {
    await _db.collection('workers').doc(workerId).delete();
  }
}
