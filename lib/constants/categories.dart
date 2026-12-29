import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Expense categories per the SRS. Income doesn't use a fixed category
/// list — it uses a free-text "source" field instead (e.g. "Allowance",
/// "Part-time job") as specified in the requirements.
const List<String> expenseCategories = [
  'Food',
  'Transport',
  'Education',
  'Shopping',
  'Entertainment',
  'Bills',
  'Savings',
  'Miscellaneous',
];

/// Each category gets its own icon + color so the Transaction History
/// list reads at a glance instead of being a flat text list — part of
/// keeping the "colorful, creative" visual language consistent.
IconData categoryIcon(String category) {
  switch (category) {
    case 'Food':
      return Icons.restaurant_rounded;
    case 'Transport':
      return Icons.directions_bus_rounded;
    case 'Education':
      return Icons.school_rounded;
    case 'Shopping':
      return Icons.shopping_bag_rounded;
    case 'Entertainment':
      return Icons.movie_rounded;
    case 'Bills':
      return Icons.receipt_long_rounded;
    case 'Savings':
      return Icons.savings_rounded;
    case 'Miscellaneous':
      return Icons.category_rounded;
    default:
      return Icons.attach_money_rounded;
  }
}

Color categoryColor(String category) {
  switch (category) {
    case 'Food':
      return AppColors.gold;
    case 'Transport':
      return AppColors.royalBlue;
    case 'Education':
      return AppColors.primary;
    case 'Shopping':
      return AppColors.blush;
    case 'Entertainment':
      return AppColors.primaryDark;
    case 'Bills':
      return AppColors.rose;
    case 'Savings':
      return AppColors.gold;
    case 'Miscellaneous':
      return AppColors.textSecondary;
    default:
      return AppColors.primary;
  }
}
