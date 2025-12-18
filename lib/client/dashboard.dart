// File: client/landing_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../theme_manager.dart';
import 'widgets/search_bar.dart';
import 'widgets/worker_card.dart';
import '../services/client_service.dart';
import 'search_function.dart';
import 'worker_profile_limited.dart';
import 'worker_profile_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  final ClientService _service = ClientService();
  final ClientSearch _searchService = ClientSearch();

  String _clientId = '';
  String _clientEmail = '';
  String _clientFullName = '';

  List<Map<String, dynamic>> _workers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _clientId = FirebaseAuth.instance.currentUser?.uid ?? '';
    _clientEmail = FirebaseAuth.instance.currentUser?.email ?? '';
    _loadClientInfo();
    _loadAllWorkers();
  }

  String _capitalize(String s) {
    if (s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  Future<void> _loadClientInfo() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_clientId)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        final lastName = _capitalize(data['lastName'] ?? '');
        final firstName = _capitalize(data['firstName'] ?? '');
        final middleName = _capitalize(data['middleName'] ?? '');
        setState(() {
          _clientFullName = '$lastName, $firstName $middleName'.trim();
        });
      }
    } catch (e) {
      debugPrint('Error loading client info: $e');
    }
  }

  Future<void> _loadAllWorkers() async {
    setState(() => _loading = true);
    try {
      final results = await _searchService.fetchAllWorkers();
      if (mounted) setState(() => _workers = results);
    } catch (e) {
      debugPrint('Error loading workers: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _isClientSubscribed(String workerId) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('subscriptions')
          .where('client_id', isEqualTo: _clientId)
          .where('worker_id', isEqualTo: workerId)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking subscription: $e');
      return false;
    }
  }

  Future<void> _handleWorkerTap(Map<String, dynamic> worker) async {
    final workerId = worker['uid'];
    if (workerId == null) return;

    final isSubscribed = await _isClientSubscribed(workerId);
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isSubscribed
            ? WorkerProfileView(workerId: workerId, clientId: _clientId)
            : WorkerProfileLimited(workerId: workerId, clientId: _clientId),
      ),
    );
  }

  void _onSearchResults(List<Map<String, dynamic>> results) {
    setState(() => _workers = results);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/landing');
  }

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    final theme = Theme.of(context);
    final isDark = themeManager.isDarkMode;

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome!', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(_clientEmail, style: theme.textTheme.bodyMedium),
                  const Spacer(),
                  Text(
                    _clientFullName.isNotEmpty
                        ? _clientFullName
                        : 'Start exploring workers',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              title: Text(isDark ? "Light Mode" : "Dark Mode"),
              onTap: () => themeManager.toggleTheme(!isDark),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Find Your Worker'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                // Hero Section - Centered
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Discover Skilled Workers Near You',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Search for freelancers, developers, or any skilled professional and hire instantly.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Search Bar
                WorkerSearchBar(onResults: _onSearchResults),
                const SizedBox(height: 32),

                // Workers List
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Available Workers',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _workers.isEmpty
                      ? const Center(child: Text('No workers found.'))
                      : ListView.builder(
                          itemCount: _workers.length,
                          itemBuilder: (context, index) {
                            final worker = _workers[index];
                            final workerId = worker['uid'];
                            return FutureBuilder<bool>(
                              future: _isClientSubscribed(workerId),
                              builder: (context, snapshot) {
                                final isSubscribed = snapshot.data ?? false;
                                return GestureDetector(
                                  onTap: () => _handleWorkerTap(worker),
                                  child: WorkerCard(
                                    worker: worker,
                                    clientId: _clientId,
                                    service: _service,
                                    isSubscribed: isSubscribed,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
