import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/savings_goal_provider.dart';
import '../../models/transaction_model.dart';
import '../../constants/categories.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_background.dart';
import '../transactions/add_edit_transaction_screen.dart';
import '../transactions/transaction_history_screen.dart';
import '../budget/budget_screen.dart';
import '../learning/learning_hub_screen.dart';
import '../more/more_menu_screen.dart';
import '../notifications/notifications_screen.dart';
import '../../providers/notification_provider.dart';

/// Root shell after login: bottom nav + Dashboard as the first tab.
/// Budget/Goals, Learning, and More are still placeholders — next phases.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Start the real-time transaction listener once, right after login.
    // Safe to call even if already initialized for this user.
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<TransactionProvider>().init(uid);
        context.read<BudgetProvider>().init(uid);
        context.read<SavingsGoalProvider>().init(uid);
        context.read<NotificationProvider>().init(uid);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _DashboardHome(onSeeAllTransactions: () => setState(() => _selectedIndex = 1)),
      const TransactionHistoryScreen(),
      const BudgetScreen(),
      const LearningHubScreen(),
      const MoreMenuScreen(),
    ];

    return Scaffold(
      body: AppBackground(child: SafeArea(child: tabs[_selectedIndex])),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined), label: 'Transactions'),
          BottomNavigationBarItem(
              icon: Icon(Icons.flag_outlined), label: 'Goals'),
          BottomNavigationBarItem(
              icon: Icon(Icons.school_outlined), label: 'Learn'),
          BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  final VoidCallback onSeeAllTransactions;

  const _DashboardHome({required this.onSeeAllTransactions});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final tx = context.watch<TransactionProvider>();
    final name = auth.userProfile?.fullName.split(' ').first ?? 'there';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, $name 👋',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('Here\'s your money summary',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              Row(
                children: [
                  Consumer<NotificationProvider>(
                    builder: (context, notifProvider, _) {
                      final unread = notifProvider.unreadCount;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.blushSoft,
                            child: IconButton(
                              icon: const Icon(Icons.notifications_outlined,
                                  color: AppColors.primary, size: 18),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const NotificationsScreen()),
                                );
                              },
                              tooltip: 'Notifications',
                            ),
                          ),
                          if (unread > 0)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.rose,
                                  shape: BoxShape.circle,
                                ),
                                constraints:
                                    const BoxConstraints(minWidth: 16, minHeight: 16),
                                child: Text(
                                  unread > 9 ? '9+' : '$unread',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.blushSoft,
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: AppColors.primary, size: 18),
                      onPressed: () {
                        context.read<TransactionProvider>().clear();
                        context.read<BudgetProvider>().clear();
                        context.read<SavingsGoalProvider>().clear();
                        context.read<NotificationProvider>().clear();
                        context.read<AppAuthProvider>().logout();
                      },
                      tooltip: 'Logout',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Balance summary card — now driven by real data
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: AppColors.magenta.withOpacity(0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Available Balance',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        gradient: AppGradients.gold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.monetization_on_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                tx.isLoading
                    ? const SizedBox(
                        height: 32,
                        width: 32,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        formatCurrency(tx.balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Income',
                        value: formatCurrency(tx.totalIncome),
                        icon: Icons.arrow_upward_rounded,
                      ),
                    ),
                    Container(width: 1, height: 32, color: Colors.white24),
                    Expanded(
                      child: _MiniStat(
                        label: 'Expenses',
                        value: formatCurrency(tx.totalExpense),
                        icon: Icons.arrow_downward_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_circle_outline,
                  label: 'Add Income',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditTransactionScreen(
                          type: TransactionType.income),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.remove_circle_outline,
                  label: 'Add Expense',
                  color: AppColors.rose,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditTransactionScreen(
                          type: TransactionType.expense),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Transactions',
                  style: Theme.of(context).textTheme.titleLarge),
              if (tx.transactions.isNotEmpty)
                TextButton(
                  onPressed: onSeeAllTransactions,
                  child: const Text('See All'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (tx.transactions.isEmpty && !tx.isLoading)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Text(
                'No transactions yet. Tap "Add Income" or "Add Expense" above to get started.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...tx.transactions.take(3).map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _MiniTransactionRow(transaction: t),
                )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _MiniTransactionRow extends StatelessWidget {
  final TransactionModel transaction;

  const _MiniTransactionRow({required this.transaction});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.rose)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await context.read<TransactionProvider>().deleteTransaction(transaction.transactionId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditTransactionScreen(
              type: transaction.type,
              existing: transaction,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                gradient: isIncome ? AppGradients.gold : null,
                color: isIncome
                    ? null
                    : categoryColor(transaction.category).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isIncome ? Icons.savings_rounded : categoryIcon(transaction.category),
                color: isIncome ? Colors.white : categoryColor(transaction.category),
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                transaction.description.isEmpty
                    ? transaction.category
                    : transaction.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              formatSignedCurrency(transaction.amount, isPositive: isIncome),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isIncome ? AppColors.primary : AppColors.rose,
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: () => _confirmDelete(context),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.delete_outline_rounded,
                    size: 16, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MiniStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
