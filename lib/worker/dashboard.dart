// File: lib/worker/dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme_manager.dart';
import '../services/worker_service.dart';
import 'widgets/stat_card.dart';
import 'widgets/welcome_section.dart';
import 'widgets/top_bar.dart';

class WorkerDashboard extends StatefulWidget {
  const WorkerDashboard({Key? key}) : super(key: key);

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {
  int profileViews = 0;
  int subscribers = 0;
  int activeServices = 0;
  String workerName = "Worker";
  String workerEmail = "";
  String? workerId;

  @override
  void initState() {
    super.initState();
    _loadWorkerData();
  }

  Future<void> _loadWorkerData() async {
    final data = await WorkerService.fetchWorkerDashboardData();
    setState(() {
      profileViews = data['profileViews'] ?? 0;
      activeServices = data['activeServices'] ?? 0;
      workerName = data['name'] ?? "Worker";
      workerEmail = data['email'] ?? "";
      workerId = data['uid'];
    });

    _listenToSubscribers();
  }

  void _listenToSubscribers() {
    if (workerId == null) return;

    FirebaseFirestore.instance
        .collection('subscriptions')
        .where('worker_id', isEqualTo: workerId)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .listen((snapshot) {
          setState(() {
            subscribers = snapshot.docs.length;
          });
        });
  }

  void _logout() async {
    await WorkerService.logout(context); // sign out from Firebase
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacementNamed('/landing'); // redirect to landing page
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
                  Text(workerName, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(workerEmail, style: theme.textTheme.bodyMedium),
                  const Spacer(),
                  Text("Worker Dashboard", style: theme.textTheme.bodySmall),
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              children: [
                TopBar(title: "Worker Dashboard"),
                const SizedBox(height: 20),

                // Stats Section
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(
                      label: "Profile Visits",
                      value: profileViews.toString(),
                      icon: Icons.remove_red_eye,
                    ),
                    StatCard(
                      label: "Subscribers",
                      value: subscribers.toString(),
                      icon: Icons.people,
                    ),
                    StatCard(
                      label: "Active Services",
                      value: activeServices.toString(),
                      icon: Icons.home_repair_service,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Welcome + Profile
                WelcomeSection(
                  name: workerName,
                  onProfilePressed: () {
                    Navigator.pushNamed(context, '/worker/profile');
                  },
                ),

                const SizedBox(height: 20),

                // Quick Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/worker/manage-services');
                      },
                      icon: const Icon(Icons.settings),
                      label: const Text("Manage Portfolio"),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/worker/subscribers');
                      },
                      icon: const Icon(Icons.people_alt),
                      label: const Text("Subscribers"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
