// File: worker/subscribers.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscribersPage extends StatefulWidget {
  const SubscribersPage({super.key});

  @override
  State<SubscribersPage> createState() => _SubscribersPageState();
}

class _SubscribersPageState extends State<SubscribersPage> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _searchQuery = "";

  Stream<QuerySnapshot<Map<String, dynamic>>> _subscribersStream() {
    final uid = _auth.currentUser?.uid;
    print("🔍 Worker UID: $uid"); // Debug
    return _firestore
        .collection('subscriptions')
        .where('worker_id', isEqualTo: uid)
        .where('status', isEqualTo: 'active')
        .snapshots();
  }

  Future<Map<String, dynamic>?> _getClientData(String clientId) async {
    final doc = await _firestore.collection('users').doc(clientId).get();
    if (!doc.exists) {
      print("⚠️ Client $clientId not found in /users");
      return null;
    }
    return doc.data();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Subscribers")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: "Search subscriber",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _subscribersStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No subscribers found"));
                  }

                  final subscriptions = snapshot.data!.docs;
                  print("✅ Found ${subscriptions.length} subscriptions");

                  return ListView.builder(
                    itemCount: subscriptions.length,
                    itemBuilder: (context, index) {
                      final sub = subscriptions[index].data();
                      final clientId = sub['client_id'];
                      final createdAt = sub['created_at'] as Timestamp?;

                      return FutureBuilder<Map<String, dynamic>?>(
                        future: _getClientData(clientId),
                        builder: (context, clientSnapshot) {
                          if (clientSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const ListTile(
                              title: Text("Loading client..."),
                            );
                          }

                          final client = clientSnapshot.data;
                          if (client == null) {
                            return const ListTile(
                              title: Text("Unknown client"),
                            );
                          }

                          final fullName =
                              "${client['lastName'] ?? ''}, ${client['firstName'] ?? ''} ${client['middleName'] ?? ''}"
                                  .trim();

                          if (_searchQuery.isNotEmpty &&
                              !fullName.toLowerCase().contains(
                                _searchQuery.toLowerCase(),
                              )) {
                            return const SizedBox.shrink();
                          }

                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.person_outline),
                              title: Text(fullName),
                              subtitle: Text(
                                "Subscribed on: ${createdAt != null ? createdAt.toDate().toLocal().toString().split(' ')[0] : 'N/A'}",
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
