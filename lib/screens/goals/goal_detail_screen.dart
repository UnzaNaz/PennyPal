import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/savings_goal_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/rs_prefix.dart';
import '../../widgets/app_background.dart';
import 'add_edit_goal_screen.dart';

class GoalDetailScreen extends StatelessWidget {
  final String goalId;

  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SavingsGoalProvider>();
    final goal = provider.goals.where((g) => g.goalId == goalId).isNotEmpty
        ? provider.goals.firstWhere((g) => g.goalId == goalId)
        : null;

    if (goal == null) {
      // Goal was deleted while this screen was open — bounce back.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.canPop(context)) Navigator.pop(context);
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    final isCompleted = goal.status == GoalStatus.completed;
    final months = goal.estimatedMonthsRemaining;

    return Scaffold(
      appBar: GradientAppBar(
        title: goal.goalName,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddEditGoalScreen(existing: goal)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete this goal?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete',
                          style: TextStyle(color: AppColors.rose)),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await context.read<SavingsGoalProvider>().deleteGoal(goalId);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (isCompleted) _CompletedBanner(),
              if (isCompleted) const SizedBox(height: 16),

              // Progress card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: isCompleted ? AppGradients.gold : AppGradients.primary,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.magenta.withOpacity(0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${goal.progressPercent.toStringAsFixed(0)}% saved',
                        style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(
                      formatCurrency(goal.currentAmount),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold),
                    ),
                    Text('of ${formatCurrency(goal.targetAmount)} goal',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: goal.progressPercent / 100,
                        minHeight: 10,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Milestone badges
              _MilestoneRow(percent: goal.progressPercent),
              const SizedBox(height: 20),

              // Stats
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _StatRow(
                      label: 'Remaining',
                      value: formatCurrency(goal.remainingAmount),
                    ),
                    const Divider(height: 20),
                    _StatRow(
                      label: 'Target Date',
                      value: DateFormat('MMM d, yyyy').format(goal.targetDate),
                    ),
                    const Divider(height: 20),
                    _StatRow(
                      label: 'Monthly Contribution',
                      value: formatCurrency(goal.monthlyContribution),
                    ),
                    const Divider(height: 20),
                    _StatRow(
                      label: 'Estimated Completion',
                      value: isCompleted
                          ? 'Goal reached! 🎉'
                          : months == null
                              ? 'Add a monthly contribution to estimate'
                              : months == 0
                                  ? 'Any day now!'
                                  : '~$months month${months > 1 ? 's' : ''} to go',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (!isCompleted)
                GradientButton(
                  label: 'Add Contribution',
                  onPressed: () => _showContributionDialog(context, goal),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContributionDialog(BuildContext context, SavingsGoalModel goal) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: const Text('Add Contribution'),
        content: CustomTextField(
          controller: controller,
          label: 'Amount (PKR)',
          hint: 'e.g. 2000',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const RsPrefix(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount == null || amount <= 0) return;
              Navigator.pop(dialogContext);
              await context
                  .read<SavingsGoalProvider>()
                  .addContribution(goal.goalId, amount);
            },
            child: const Text('Add',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _CompletedBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Row(
        children: [
          Text('🏆', style: TextStyle(fontSize: 20)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Goal completed — nice work!',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  final double percent;

  const _MilestoneRow({required this.percent});

  @override
  Widget build(BuildContext context) {
    const milestones = [25, 50, 75, 100];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: milestones.map((m) {
        final reached = percent >= m;
        return Column(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                gradient: reached ? AppGradients.gold : null,
                color: reached ? null : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                    color: reached ? Colors.transparent : Colors.grey.shade300),
              ),
              child: Icon(
                reached ? Icons.star_rounded : Icons.star_border_rounded,
                color: reached ? Colors.white : Colors.grey.shade400,
                size: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text('$m%',
                style: TextStyle(
                    fontSize: 11,
                    color: reached ? AppColors.gold : AppColors.textSecondary,
                    fontWeight: reached ? FontWeight.w600 : FontWeight.normal)),
          ],
        );
      }).toList(),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
