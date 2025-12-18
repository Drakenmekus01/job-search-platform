// File: client/worker_profile_limited.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/client_service.dart';

class WorkerProfileLimited extends StatefulWidget {
  final String workerId;
  final String clientId;

  const WorkerProfileLimited({
    super.key,
    required this.workerId,
    required this.clientId,
  });

  @override
  State<WorkerProfileLimited> createState() => _WorkerProfileLimitedState();
}

class _WorkerProfileLimitedState extends State<WorkerProfileLimited> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ClientService _service = ClientService();

  bool _loading = true;
  bool _isSubscribed = false;
  Map<String, dynamic> _userData = {};
  Map<String, dynamic> _workerData = {};

  @override
  void initState() {
    super.initState();
    _initProfile();
  }

  Future<void> _initProfile() async {
    setState(() => _loading = true);

    try {
      // Check subscription status
      final query = await _firestore
          .collection('subscriptions')
          .where('client_id', isEqualTo: widget.clientId)
          .where('worker_id', isEqualTo: widget.workerId)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      _isSubscribed = query.docs.isNotEmpty;

      // Load worker portfolio (services, projects, skills)
      final workerDoc = await _firestore
          .collection('workers')
          .doc(widget.workerId)
          .get();
      if (workerDoc.exists) {
        _workerData = workerDoc.data() ?? {};
      }

      // If subscribed, load full user profile
      if (_isSubscribed) {
        final userDoc = await _firestore
            .collection('users')
            .doc(widget.workerId)
            .get();
        if (userDoc.exists) {
          _userData = userDoc.data() ?? {};
        }
      }

      setState(() => _loading = false);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
    }
  }

  Future<void> _subscribeWorker() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Subscribe & Pay"),
        content: const Text("Pay ₱100 to subscribe to this worker?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Pay ₱100"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _service.subscribeToWorker(
        clientId: widget.clientId,
        workerId: widget.workerId,
        paid: true,
      );

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription successful! Reloading...')),
      );

      await _initProfile();
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Subscription failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);
    final skills = List<String>.from(_workerData['skills'] ?? []);
    final services = List<Map<String, dynamic>>.from(
      _workerData['services'] ?? [],
    );
    final projects = List<Map<String, dynamic>>.from(
      _workerData['projects'] ?? [],
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.person_outline, size: 24),
            SizedBox(width: 8),
            Text('Profile'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 48, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),

          // If NOT subscribed, show warning
          if (!_isSubscribed) ...[
            Card(
              color: Colors.orange.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Full profile and contact details are locked.\nSubscribe for ₱100 to unlock full access.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.brown.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // If subscribed, show user details
          if (_isSubscribed) ...[
            _buildInfoCard(
              icon: Icons.email,
              label: 'Email',
              value: _userData['email'] ?? 'No email',
            ),
            _buildInfoCard(
              icon: Icons.phone,
              label: 'Phone',
              value: _userData['phone'] ?? 'No phone',
            ),
            _buildInfoCard(
              icon: Icons.location_on,
              label: 'Address',
              value: _userData['address'] ?? 'No address',
            ),
            _buildInfoCard(
              icon: Icons.info_outline,
              label: 'About',
              value: _userData['bio'] ?? 'No description available.',
            ),
            const SizedBox(height: 16),
          ],

          // Services
          _buildSectionCard(
            icon: Icons.handyman_outlined,
            title: 'Services',
            children: services.isEmpty
                ? [const Text('No services listed.')]
                : services
                      .map(
                        (s) => ListTile(
                          leading: const Icon(Icons.work_outline),
                          title: Text(s['title'] ?? 'Untitled'),
                          subtitle: Text(s['desc'] ?? ''),
                          trailing: Text('₱${s['price'] ?? 0}'),
                        ),
                      )
                      .toList(),
          ),
          const SizedBox(height: 12),

          // Projects
          _buildSectionCard(
            icon: Icons.folder_open_outlined,
            title: 'Projects',
            children: projects.isEmpty
                ? [const Text('No projects listed.')]
                : projects
                      .map(
                        (p) => ListTile(
                          leading: const Icon(Icons.folder),
                          title: Text(p['title'] ?? 'Untitled Project'),
                          subtitle: Text(p['desc'] ?? ''),
                        ),
                      )
                      .toList(),
          ),
          const SizedBox(height: 12),

          // Skills
          _buildSectionCard(
            icon: Icons.star_outline,
            title: 'Skills',
            children: skills.isEmpty
                ? [const Text('No skills listed.')]
                : [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills
                          .map((s) => Chip(label: Text(s)))
                          .toList(),
                    ),
                  ],
          ),
          const SizedBox(height: 24),

          // Subscribe button if not subscribed
          if (!_isSubscribed)
            Center(
              child: ElevatedButton.icon(
                onPressed: _subscribeWorker,
                icon: const Icon(Icons.lock_open),
                label: const Text('Subscribe for ₱100'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
