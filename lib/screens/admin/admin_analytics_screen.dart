import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  Future<_AnalyticsData> _loadAnalytics() async {
    final txSnapshot = await FirebaseFirestore.instance.collection('Transactions').get();
    final feedbackSnapshot = await FirebaseFirestore.instance.collection('Feedback').get();
    final querySnapshot = await FirebaseFirestore.instance.collection('SupportQueries').get();

    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - (5 - i)));
    final Map<String, int> monthlyCounts = {for (final m in months) _key(m): 0};

    for (final doc in txSnapshot.docs) {
      final data = doc.data();
      final ts = data['date'];
      if (ts is Timestamp) {
        final date = ts.toDate();
        final key = _key(DateTime(date.year, date.month));
        if (monthlyCounts.containsKey(key)) {
          monthlyCounts[key] = monthlyCounts[key]! + 1;
        }
      }
    }

    double avgRating = 0;
    if (feedbackSnapshot.docs.isNotEmpty) {
      final total = feedbackSnapshot.docs
          .map((d) => (d.data()['rating'] as num?)?.toDouble() ?? 0)
          .fold(0.0, (a, b) => a + b);
      avgRating = total / feedbackSnapshot.docs.length;
    }

    final openQueries =
        querySnapshot.docs.where((d) => (d.data()['status'] ?? 'open') == 'open').length;
    final resolvedQueries = querySnapshot.docs.length - openQueries;

    return _AnalyticsData(
      monthlyTransactionCounts: months.map((m) => monthlyCounts[_key(m)] ?? 0).toList(),
      months: months,
      avgFeedbackRating: avgRating,
      openQueries: openQueries,
      resolvedQueries: resolvedQueries,
    );
  }

  static String _key(DateTime d) => '${d.year}-${d.month}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Analytics'),
      body: AppBackground(
        child: SafeArea(
          child: FutureBuilder<_AnalyticsData>(
            future: _loadAnalytics(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data!;
              final maxCount = data.monthlyTransactionCounts
                  .fold(0, (max, v) => v > max ? v : max);
              final chartMax = maxCount <= 0 ? 5.0 : maxCount * 1.3;

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Avg. Feedback Rating',
                          value: data.avgFeedbackRating.toStringAsFixed(1),
                          icon: Icons.star_rounded,
                          gradient: AppGradients.gold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Open Queries',
                          value: data.openQueries.toString(),
                          icon: Icons.hourglass_empty_rounded,
                          gradient: AppGradients.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Transactions Logged — Last 6 Months',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Container(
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
                    child: SizedBox(
                      height: 200,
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
                                  if (index < 0 || index >= data.months.length) {
                                    return const SizedBox.shrink();
                                  }
                                  const monthNames = [
                                    'Jan','Feb','Mar','Apr','May','Jun',
                                    'Jul','Aug','Sep','Oct','Nov','Dec'
                                  ];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      monthNames[data.months[index].month - 1],
                                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: data.monthlyTransactionCounts.asMap().entries.map((e) {
                            return BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.toDouble(),
                                  gradient: const LinearGradient(
                                    colors: [AppColors.magenta, AppColors.primaryDark],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  width: 18,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Resolved Support Queries', style: TextStyle(color: AppColors.textSecondary)),
                        Text('${data.resolvedQueries}',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ],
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

class _AnalyticsData {
  final List<int> monthlyTransactionCounts;
  final List<DateTime> months;
  final double avgFeedbackRating;
  final int openQueries;
  final int resolvedQueries;

  _AnalyticsData({
    required this.monthlyTransactionCounts,
    required this.months,
    required this.avgFeedbackRating,
    required this.openQueries,
    required this.resolvedQueries,
  });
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
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}
