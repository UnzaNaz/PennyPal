import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';
import 'manage_students_screen.dart';
import 'manage_learning_content_screen.dart';
import 'manage_support_queries_screen.dart';
import 'view_feedback_screen.dart';
import 'admin_analytics_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<int> _countDocs(String collection, {String? whereField, dynamic whereValue}) async {
    Query query = FirebaseFirestore.instance.collection(collection);
    if (whereField != null) {
      query = query.where(whereField, isEqualTo: whereValue);
    }
    final snapshot = await query.get();
    return snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Admin Dashboard',
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () => context.read<AppAuthProvider>().logout(),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text('Welcome, Admin 👋',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text('Manage PennyPal\'s students and content',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FutureBuilder<int>(
                      future: _countDocs('Users', whereField: 'role', whereValue: 'student'),
                      builder: (context, snap) => _StatCard(
                        label: 'Total Students',
                        value: snap.data?.toString() ?? '—',
                        icon: Icons.people_alt_rounded,
                        gradient: AppGradients.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FutureBuilder<int>(
                      future: _countDocs('Transactions'),
                      builder: (context, snap) => _StatCard(
                        label: 'Transactions Logged',
                        value: snap.data?.toString() ?? '—',
                        icon: Icons.receipt_long_rounded,
                        gradient: AppGradients.gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Manage', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.people_outline_rounded,
                gradient: AppGradients.primary,
                title: 'Manage Students',
                subtitle: 'View, enable, or disable student accounts',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ManageStudentsScreen())),
              ),
              const SizedBox(height: 10),
              _AdminTile(
                icon: Icons.menu_book_rounded,
                gradient: AppGradients.gold,
                title: 'Manage Learning Content',
                subtitle: 'Add, edit, or remove learning topics',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ManageLearningContentScreen())),
              ),
              const SizedBox(height: 10),
              _AdminTile(
                icon: Icons.support_agent_rounded,
                gradient: AppGradients.primary,
                title: 'Manage Support Queries',
                subtitle: 'View and respond to student queries',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ManageSupportQueriesScreen())),
              ),
              const SizedBox(height: 10),
              _AdminTile(
                icon: Icons.star_border_rounded,
                gradient: AppGradients.gold,
                title: 'View Feedback',
                subtitle: 'See what students are saying',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ViewFeedbackScreen())),
              ),
              const SizedBox(height: 10),
              _AdminTile(
                icon: Icons.insights_rounded,
                gradient: AppGradients.gold,
                title: 'Analytics',
                subtitle: 'App-wide usage and trends',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Gradient gradient;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final Gradient gradient;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminTile({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
