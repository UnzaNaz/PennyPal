import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'About PennyPal'),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Center(
                child: Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.magenta.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.savings_rounded, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'PennyPal',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Fresh All Along 🪙',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),
              _InfoCard(
                icon: Icons.flag_rounded,
                title: 'Our Purpose',
                body:
                    'PennyPal is a personal finance companion built for students. Many students start receiving money — allowances, scholarships, part-time earnings — without ever learning how to track it or plan ahead. PennyPal makes that easy: log income and expenses, set a monthly budget, build savings goals, and pick up practical money habits along the way.',
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.verified_user_rounded,
                title: 'What PennyPal Is Not',
                body:
                    'PennyPal is a learning and expense-tracking tool only. It is not a bank, digital wallet, payment gateway, or investment platform, and it never handles real money or initiates real transactions. Any tips or guidance in the app are educational, not professional financial advice.',
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.emoji_events_rounded,
                title: 'Built For',
                body:
                    'PennyPal was built as a submission for TechWiz7 — The World Tech Championship, under the Multi-Platform App Computing category, theme "NextGen BudgetBee."',
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
