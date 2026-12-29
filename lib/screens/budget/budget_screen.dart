import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/savings_goal_provider.dart';
import '../../providers/notification_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_formatter.dart';
import 'set_budget_screen.dart';
import '../goals/add_edit_goal_screen.dart';
import '../goals/goal_detail_screen.dart';
import '../goals/goal_history_screen.dart';

/// Budget tab content (no own Scaffold — lives inside DashboardScreen's
/// bottom-nav body, same pattern as TransactionHistoryScreen).
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  double _spentThisMonth(List<TransactionModel> transactions) {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = context.watch<BudgetProvider>();
    final txProvider = context.watch<TransactionProvider>();
    final budget = budgetProvider.currentBudget;
    final spent = _spentThisMonth(txProvider.transactions);
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    // Check if this budget just crossed a threshold, and fire a
    // persisted notification if so — guarded by the Firestore flags on
    // the budget itself, so this never double-sends even though build()
    // can run multiple times.
    if (budget != null && budget.limitAmount > 0) {
      final percent = spent / budget.limitAmount * 100;
      final isOver = spent > budget.limitAmount;
      final isNearLimit = !isOver && percent >= budget.alertThreshold;

      if (isOver && !budget.exceededNotified) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().add(
                title: 'Budget exceeded',
                message:
                    'You\'ve gone over your $monthLabel budget of ${formatCurrency(budget.limitAmount)}.',
                type: 'budget_exceeded',
              );
          context.read<BudgetProvider>().markNotified(budget, exceeded: true);
        });
      } else if (isNearLimit && !budget.thresholdNotified) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().add(
                title: 'Approaching budget limit',
                message:
                    'You\'ve used ${percent.toStringAsFixed(0)}% of your $monthLabel budget.',
                type: 'budget_threshold',
              );
          context.read<BudgetProvider>().markNotified(budget, threshold: true);
        });
      }
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Budget & Goals', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(monthLabel, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                if (budgetProvider.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (budget == null)
                  _NoBudgetCard(onSet: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SetBudgetScreen()),
                    );
                  })
                else
                  _BudgetProgressCard(
                    limit: budget.limitAmount,
                    spent: spent,
                    alertThreshold: budget.alertThreshold,
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SetBudgetScreen()),
                      );
                    },
                    onDelete: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete this budget?'),
                          content: const Text(
                              'You can set a new one anytime for this month.'),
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
                      if (confirmed == true) {
                        await context.read<BudgetProvider>().deleteCurrentBudget();
                      }
                    },
                  ),
                const SizedBox(height: 24),
                const _SavingsGoalsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoBudgetCard extends StatelessWidget {
  final VoidCallback onSet;

  const _NoBudgetCard({required this.onSet});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          const Text('🎯', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 10),
          Text('No budget set for this month',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Set a spending limit to track how you\'re doing all month.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: onSet,
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            label: const Text('Set Budget',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _BudgetProgressCard extends StatelessWidget {
  final double limit;
  final double spent;
  final double alertThreshold;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetProgressCard({
    required this.limit,
    required this.spent,
    required this.alertThreshold,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final percent = limit > 0 ? (spent / limit * 100) : 0.0;
    final isOver = spent > limit;
    final isNearLimit = !isOver && percent >= alertThreshold;
    final remaining = limit - spent;

    final barColor = isOver
        ? AppColors.rose
        : isNearLimit
            ? AppColors.gold
            : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isOver)
          _AlertBanner(
            icon: Icons.error_outline_rounded,
            color: AppColors.rose,
            text: 'You\'ve gone over your budget for this month.',
          )
        else if (isNearLimit)
          _AlertBanner(
            icon: Icons.warning_amber_rounded,
            color: AppColors.gold,
            text:
                'You\'ve used ${percent.toStringAsFixed(0)}% of your budget — getting close to the limit.',
          ),
        if (isOver || isNearLimit) const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Monthly Budget',
                      style: Theme.of(context).textTheme.titleLarge),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: AppColors.primary, size: 20),
                        onPressed: onEdit,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.rose, size: 20),
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: percent.clamp(0, 100) / 100,
                  minHeight: 12,
                  backgroundColor: AppColors.background,
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${formatCurrency(spent)} spent',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('of ${formatCurrency(limit)}',
                      style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isOver
                    ? '${formatCurrency(remaining.abs())} over budget'
                    : '${formatCurrency(remaining)} remaining',
                style: TextStyle(
                  color: isOver ? AppColors.rose : AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _AlertBanner(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalsSection extends StatelessWidget {
  const _SavingsGoalsSection();

  @override
  Widget build(BuildContext context) {
    final goalsProvider = context.watch<SavingsGoalProvider>();
    final activeGoals = goalsProvider.activeGoals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Savings Goals', style: Theme.of(context).textTheme.titleLarge),
            Row(
              children: [
                if (goalsProvider.completedGoals.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.history_rounded,
                        color: AppColors.textSecondary, size: 20),
                    tooltip: 'Goal History',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GoalHistoryScreen()),
                      );
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppColors.primary, size: 22),
                  tooltip: 'Add Goal',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddEditGoalScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (goalsProvider.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (activeGoals.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Text('🏆', style: TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text('No savings goals yet',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Set a goal like "New Laptop" or "Trip Fund" and track your progress.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...activeGoals.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GoalMiniCard(goal: g),
              )),
      ],
    );
  }
}

class _GoalMiniCard extends StatelessWidget {
  final SavingsGoalModel goal;

  const _GoalMiniCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => GoalDetailScreen(goalId: goal.goalId)),
        );
      },
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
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
                Text(goal.goalName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${goal.progressPercent.toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: goal.progressPercent / 100,
                minHeight: 8,
                backgroundColor: AppColors.background,
                valueColor: const AlwaysStoppedAnimation(AppColors.gold),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${formatCurrency(goal.currentAmount)} of ${formatCurrency(goal.targetAmount)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
