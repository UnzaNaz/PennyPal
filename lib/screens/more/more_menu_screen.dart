import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../chatbot/chatbot_screen.dart';
import 'about_screen.dart';
import 'feedback_screen.dart';
import 'contact_support_screen.dart';
import 'profile_screen.dart';
import '../reports/reports_screen.dart';

/// More tab content (no own Scaffold — lives inside DashboardScreen's
/// bottom-nav body). Only "AI Chatbot" is wired up so far; the rest are
/// placeholders for upcoming phases (Reports, Profile, About, Feedback,
/// Contact Support), matching the original roadmap's "More" tab plan.
class MoreMenuScreen extends StatelessWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('More', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          _MenuTile(
            icon: Icons.auto_awesome_rounded,
            iconGradient: AppGradients.gold,
            title: 'AI Money Assistant',
            subtitle: 'Ask questions about budgeting and saving',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatbotScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.bar_chart_rounded,
            iconGradient: AppGradients.primary,
            title: 'Reports',
            subtitle: 'Detailed spending charts and trends',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.person_outline_rounded,
            iconGradient: AppGradients.primary,
            title: 'Profile',
            subtitle: 'Manage your account details',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.info_outline_rounded,
            iconGradient: AppGradients.gold,
            title: 'About',
            subtitle: 'Learn more about PennyPal',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.star_border_rounded,
            iconGradient: AppGradients.gold,
            title: 'Feedback',
            subtitle: 'Tell us what you think',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeedbackScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _MenuTile(
            icon: Icons.support_agent_rounded,
            iconGradient: AppGradients.primary,
            title: 'Contact Support',
            subtitle: 'Get help with an issue',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactSupportScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Gradient iconGradient;
  final String title;
  final String subtitle;
  final bool comingSoon;
  final VoidCallback? onTap;

  const _MenuTile({
    required this.icon,
    required this.iconGradient,
    required this.title,
    required this.subtitle,
    this.comingSoon = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: comingSoon ? 0.55 : 1,
      child: InkWell(
        onTap: comingSoon ? null : onTap,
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
                  gradient: iconGradient,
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
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (comingSoon)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Text('Soon',
                      style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                )
              else
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
