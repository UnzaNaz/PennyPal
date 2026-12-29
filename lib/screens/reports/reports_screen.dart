import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../constants/categories.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

enum _Period { thisMonth, allTime }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Period _period = _Period.thisMonth;

  List<TransactionModel> _filterByPeriod(List<TransactionModel> all) {
    if (_period == _Period.allTime) return all;
    final now = DateTime.now();
    return all
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = context.watch<TransactionProvider>().transactions;
    final transactions = _filterByPeriod(allTransactions);

    final totalIncome = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final netSavings = totalIncome - totalExpense;

    // Group expenses by category for the pie chart.
    final Map<String, double> byCategory = {};
    for (final t in transactions.where((t) => t.type == TransactionType.expense)) {
      byCategory[t.category] = (byCategory[t.category] ?? 0) + t.amount;
    }

    // Last 6 months trend, from all transactions regardless of period toggle.
    final monthlyTrend = _buildMonthlyTrend(allTransactions);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Reports'),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  _PeriodChip(
                    label: 'This Month',
                    selected: _period == _Period.thisMonth,
                    onTap: () => setState(() => _period = _Period.thisMonth),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: 'All Time',
                    selected: _period == _Period.allTime,
                    onTap: () => setState(() => _period = _Period.allTime),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary stats
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Income',
                      value: formatCurrency(totalIncome),
                      icon: Icons.arrow_upward_rounded,
                      gradient: AppGradients.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Expenses',
                      value: formatCurrency(totalExpense),
                      icon: Icons.arrow_downward_rounded,
                      gradient: AppGradients.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Net Savings', style: TextStyle(color: AppColors.textSecondary)),
                    Text(
                      formatCurrency(netSavings),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: netSavings >= 0 ? AppColors.primary : AppColors.rose,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('Spending by Category', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (byCategory.isEmpty)
                _EmptyChartCard(message: 'No expenses logged for this period yet.')
              else
                _CategoryPieChart(byCategory: byCategory, total: totalExpense),

              const SizedBox(height: 24),
              Text('Income vs Expense — Last 6 Months',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _MonthlyTrendChart(trend: monthlyTrend),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  List<_MonthPoint> _buildMonthlyTrend(List<TransactionModel> all) {
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final date = DateTime(now.year, now.month - (5 - i));
      return date;
    });

    return months.map((month) {
      final income = all
          .where((t) =>
              t.type == TransactionType.income &&
              t.date.year == month.year &&
              t.date.month == month.month)
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = all
          .where((t) =>
              t.type == TransactionType.expense &&
              t.date.year == month.year &&
              t.date.month == month.month)
          .fold(0.0, (sum, t) => sum + t.amount);
      return _MonthPoint(month: month, income: income, expense: expense);
    }).toList();
  }
}

class _MonthPoint {
  final DateTime month;
  final double income;
  final double expense;

  _MonthPoint({required this.month, required this.income, required this.expense});
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.primary : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? Colors.transparent : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Gradient gradient;

  const _SummaryCard({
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
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  final Map<String, double> byCategory;
  final double total;

  const _CategoryPieChart({required this.byCategory, required this.total});

  @override
  Widget build(BuildContext context) {
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 42,
                sections: entries.map((e) {
                  final percent = total > 0 ? (e.value / total * 100) : 0;
                  return PieChartSectionData(
                    value: e.value,
                    color: categoryColor(e.key),
                    title: '${percent.toStringAsFixed(0)}%',
                    radius: 46,
                    titleStyle: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                        color: categoryColor(e.key), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.key, style: const TextStyle(fontSize: 13))),
                  Text(formatCurrency(e.value),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MonthlyTrendChart extends StatelessWidget {
  final List<_MonthPoint> trend;

  const _MonthlyTrendChart({required this.trend});

  @override
  Widget build(BuildContext context) {
    final maxVal = trend
        .expand((m) => [m.income, m.expense])
        .fold(0.0, (max, v) => v > max ? v : max);
    final chartMax = maxVal <= 0 ? 100.0 : maxVal * 1.2;

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.md),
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
        children: [
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: chartMax,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= trend.length) return const SizedBox.shrink();
                        final label = _monthLabel(trend[index].month);
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(label,
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: trend.asMap().entries.map((entry) {
                  final i = entry.key;
                  final point = entry.value;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: point.income,
                        color: AppColors.primary,
                        width: 8,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      BarChartRodData(
                        toY: point.expense,
                        color: AppColors.rose,
                        width: 8,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.primary, label: 'Income'),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.rose, label: 'Expense'),
            ],
          ),
        ],
      ),
    );
  }

  String _monthLabel(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[date.month - 1];
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 10, width: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _EmptyChartCard extends StatelessWidget {
  final String message;

  const _EmptyChartCard({required this.message});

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
      child: Center(
        child: Text(message, style: const TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}
