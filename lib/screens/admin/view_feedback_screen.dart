import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/feedback_model.dart';
import '../../services/feedback_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class ViewFeedbackScreen extends StatelessWidget {
  const ViewFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FeedbackService();

    return Scaffold(
      appBar: const GradientAppBar(title: 'Student Feedback'),
      body: AppBackground(
        child: SafeArea(
          child: StreamBuilder<List<FeedbackModel>>(
            stream: service.streamAll(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final feedbackList = snapshot.data!;
              if (feedbackList.isEmpty) {
                return const Center(child: Text('No feedback submitted yet.'));
              }

              final avgRating = feedbackList.isEmpty
                  ? 0.0
                  : feedbackList.map((f) => f.rating).reduce((a, b) => a + b) /
                      feedbackList.length;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        gradient: AppGradients.gold,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.white, size: 28),
                          const SizedBox(width: 10),
                          Text(
                            '${avgRating.toStringAsFixed(1)} average · ${feedbackList.length} response${feedbackList.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                      itemCount: feedbackList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final fb = feedbackList[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(fb.name,
                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (i) => Icon(
                                        i < fb.rating ? Icons.star_rounded : Icons.star_border_rounded,
                                        color: AppColors.gold,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(fb.email,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              if (fb.comment.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(fb.comment),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                DateFormat('MMM d, yyyy').format(fb.submittedAt),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
