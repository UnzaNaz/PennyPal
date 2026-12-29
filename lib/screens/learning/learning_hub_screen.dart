import 'package:flutter/material.dart';
import '../../models/learning_content_model.dart';
import '../../services/learning_content_service.dart';
import '../../theme/app_theme.dart';
import 'learning_topic_detail_screen.dart';

/// Learning tab content. Now reads from Firestore's LearningContent
/// collection (managed by Admin) instead of the static list from Phase 5.
class LearningHubScreen extends StatelessWidget {
  const LearningHubScreen({super.key});

  static const _palette = [
    AppColors.primary,
    AppColors.gold,
    AppColors.royalBlue,
    AppColors.rose,
    AppColors.primaryDark,
  ];

  @override
  Widget build(BuildContext context) {
    final service = LearningContentService();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Learning Hub', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Quick, practical money lessons for students',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: StreamBuilder<List<LearningContentModel>>(
              stream: service.streamAll(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final topics =
                    snapshot.data!.where((t) => t.isActive).toList();
                if (topics.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📚', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 12),
                        Text('No learning content yet',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Check back soon for money tips and lessons.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: topics.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    final color = _palette[index % _palette.length];
                    return _TopicCard(topic: topic, color: color);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final LearningContentModel topic;
  final Color color;

  const _TopicCard({required this.topic, required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LearningTopicDetailScreen(
              title: topic.title,
              teaser: topic.teaser,
              body: topic.body,
              icon: Icons.lightbulb_rounded,
              color: color,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.lightbulb_rounded, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(topic.title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(
                    topic.teaser,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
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
