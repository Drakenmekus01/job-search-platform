// File: client/search_function.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class ClientSearch {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔍 Enhanced search for workers with partial & fuzzy matching
  Future<List<Map<String, dynamic>>> searchWorkers(String queryInput) async {
    final keywords = queryInput
        .split(RegExp(r'[, ]+'))
        .map((s) => s.toLowerCase().trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (keywords.isEmpty) return fetchAllWorkers();

    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'worker')
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final data = doc.data();

      // --- Prepare searchable text ---
      final skills = (data['skills'] ?? [])
          .map((s) => s.toString().toLowerCase())
          .toList();

      final projects = (data['projects'] ?? [])
          .map((p) => '${p['title'] ?? ''} ${p['desc'] ?? ''}'.toLowerCase())
          .toList();

      final services = (data['services'] ?? [])
          .map((s) => '${s['title'] ?? ''} ${s['desc'] ?? ''}'.toLowerCase())
          .toList();

      final allText = [...skills, ...projects, ...services];

      bool matchFound = false;

      for (final keyword in keywords) {
        // Partial match
        if (allText.any((t) => t.contains(keyword))) {
          matchFound = true;
          break;
        }

        // Fuzzy match (simple Levenshtein ratio >= 0.7)
        if (allText.any((t) => similarity(t, keyword) >= 0.7)) {
          matchFound = true;
          break;
        }
      }

      if (matchFound) {
        final workerData = Map<String, dynamic>.from(data);
        workerData['uid'] = doc.id;
        results.add(workerData);
      }
    }

    return results;
  }

  /// 📋 Fetch all workers
  Future<List<Map<String, dynamic>>> fetchAllWorkers() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'worker')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['uid'] = doc.id;
      return data;
    }).toList();
  }

  /// 🔹 Simple similarity ratio (0.0 - 1.0) using Levenshtein distance
  double similarity(String s1, String s2) {
    final distance = levenshtein(s1, s2);
    final maxLen = max(s1.length, s2.length);
    if (maxLen == 0) return 1.0;
    return 1 - (distance / maxLen);
  }

  /// 🔹 Levenshtein distance
  int levenshtein(String s1, String s2) {
    final len1 = s1.length;
    final len2 = s2.length;
    List<List<int>> dp = List.generate(
      len1 + 1,
      (_) => List.filled(len2 + 1, 0),
    );

    for (int i = 0; i <= len1; i++) dp[i][0] = i;
    for (int j = 0; j <= len2; j++) dp[0][j] = j;

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] =
              1 +
              [
                dp[i - 1][j], // deletion
                dp[i][j - 1], // insertion
                dp[i - 1][j - 1], // substitution
              ].reduce(min);
        }
      }
    }
    return dp[len1][len2];
  }
}
