import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/categories.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_formatter.dart';
import 'add_edit_transaction_screen.dart';

enum _TypeFilter { all, income, expense }

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _TypeFilter _typeFilter = _TypeFilter.all;
  String? _categoryFilter; // null = all categories
  DateTime? _dateFilter; // null = all dates

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateFilter() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dateFilter = picked);
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> all) {
    return all.where((t) {
      final matchesSearch = _searchQuery.isEmpty ||
          t.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.category.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesType = _typeFilter == _TypeFilter.all ||
          (_typeFilter == _TypeFilter.income &&
              t.type == TransactionType.income) ||
          (_typeFilter == _TypeFilter.expense &&
              t.type == TransactionType.expense);

      final matchesCategory =
          _categoryFilter == null || t.category == _categoryFilter;

      final matchesDate = _dateFilter == null ||
          (t.date.year == _dateFilter!.year &&
              t.date.month == _dateFilter!.month &&
              t.date.day == _dateFilter!.day);

      return matchesSearch && matchesType && matchesCategory && matchesDate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final filtered = _applyFilters(provider.transactions);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Transactions', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),

          // Search bar
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search by description or category',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),

          // Type filter chips + category filter + date filter
          Row(
            children: [
              _FilterChip(
                label: 'All',
                selected: _typeFilter == _TypeFilter.all,
                onTap: () => setState(() => _typeFilter = _TypeFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Income',
                selected: _typeFilter == _TypeFilter.income,
                onTap: () => setState(() => _typeFilter = _TypeFilter.income),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Expense',
                selected: _typeFilter == _TypeFilter.expense,
                onTap: () => setState(() => _typeFilter = _TypeFilter.expense),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.calendar_today_rounded,
                    color: _dateFilter != null
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 20),
                tooltip: 'Filter by date',
                onPressed: _pickDateFilter,
              ),
              PopupMenuButton<String?>(
                icon: Icon(Icons.filter_list_rounded,
                    color: _categoryFilter != null
                        ? AppColors.primary
                        : AppColors.textSecondary),
                onSelected: (val) => setState(() => _categoryFilter = val),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: null, child: Text('All categories')),
                  ...expenseCategories.map(
                      (c) => PopupMenuItem(value: c, child: Text(c))),
                ],
              ),
            ],
          ),

          // Active date filter chip (shown only when a date is picked)
          if (_dateFilter != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.blushSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.event_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('MMM d, yyyy').format(_dateFilter!),
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() => _dateFilter = null),
                      child: const Icon(Icons.close_rounded,
                          size: 14, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // List
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? _EmptyState(hasAny: provider.transactions.isNotEmpty)
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final tx = filtered[index];
                          return _TransactionTile(
                            transaction: tx,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditTransactionScreen(
                                    type: tx.type,
                                    existing: tx,
                                  ),
                                ),
                              );
                            },
                            onDelete: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete transaction?'),
                                  content: const Text(
                                      'This cannot be undone.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Delete',
                                          style:
                                              TextStyle(color: AppColors.rose)),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                await context
                                    .read<TransactionProvider>()
                                    .deleteTransaction(tx.transactionId);
                              }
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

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
          border: Border.all(
            color: selected ? Colors.transparent : Colors.grey.shade300,
          ),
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

class _TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TransactionTile({
    required this.transaction,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final amountText = formatSignedCurrency(transaction.amount, isPositive: isIncome);

    return Dismissible(
      key: ValueKey(transaction.transactionId),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false; // deletion handled via provider; list updates via stream
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.roseSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.rose),
      ),
      child: InkWell(
        onTap: onTap,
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
              // Colorful icon badge — gold "coin" gradient for income
              // (ties into the app's coin motif), category color+icon
              // for expenses.
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  gradient: isIncome ? AppGradients.gold : null,
                  color: isIncome
                      ? null
                      : categoryColor(transaction.category).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIncome
                      ? Icons.savings_rounded
                      : categoryIcon(transaction.category),
                  color: isIncome ? Colors.white : categoryColor(transaction.category),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description.isEmpty
                          ? transaction.category
                          : transaction.description,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${transaction.category} · ${DateFormat('MMM d').format(transaction.date)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                amountText,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isIncome ? AppColors.primary : AppColors.rose,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasAny;

  const _EmptyState({required this.hasAny});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            hasAny ? 'No transactions match your filters' : 'No transactions yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            hasAny
                ? 'Try a different search or filter'
                : 'Add your first income or expense from the Dashboard',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
