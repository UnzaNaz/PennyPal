import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/categories.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/rs_prefix.dart';
import '../../widgets/app_background.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionType type;
  final TransactionModel? existing; // null = adding new, non-null = editing

  const AddEditTransactionScreen({
    super.key,
    required this.type,
    this.existing,
  });

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _sourceController = TextEditingController(); // income only

  String? _selectedCategory; // expense only
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get isIncome => widget.type == TransactionType.income;
  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final tx = widget.existing!;
      _amountController.text = tx.amount.toStringAsFixed(2);
      _descriptionController.text = tx.description;
      _selectedDate = tx.date;
      if (isIncome) {
        _sourceController.text = tx.category;
      } else {
        _selectedCategory = tx.category;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (!isIncome && _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a category'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<TransactionProvider>();
    final amount = double.tryParse(_amountController.text) ?? 0;
    final categoryOrSource = isIncome
        ? _sourceController.text.trim()
        : _selectedCategory!;

    bool success;
    if (isEditing) {
      final updated = widget.existing!.copyWith(
        amount: amount,
        category: categoryOrSource,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
      );
      success = await provider.updateTransaction(updated);
    } else {
      final newTx = TransactionModel(
        transactionId: '', // Firestore assigns this on add
        userId: widget.existing?.userId ?? _currentUserId(),
        type: widget.type,
        amount: amount,
        category: categoryOrSource,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        createdAt: DateTime.now(),
      );
      success = await provider.addTransaction(newTx);
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Something went wrong'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _currentUserId() {
    // Always called from an already-authenticated context (pushed only
    // from Dashboard/Transaction History, both behind the auth gate).
    return FirebaseAuth.instance.currentUser!.uid;
  }

  @override
  Widget build(BuildContext context) {

    // final accentGradient = isIncome ? AppGradients.primary : AppGradients.gold;

    // new line added here
        final accentGradient = isIncome ? AppGradients.primary : AppGradients.rose;
    // till here
    
    final accentColor = isIncome ? AppColors.primary : AppColors.rose;

    return Scaffold(
      appBar: GradientAppBar(
        title: isEditing
            ? (isIncome ? 'Edit Income' : 'Edit Expense')
            : (isIncome ? 'Add Income' : 'Add Expense'),
      ),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      gradient: accentGradient,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      isIncome
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDark.withOpacity(0.06),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: _amountController,
                          label: 'Amount (PKR)',
                          hint: '0.00',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const RsPrefix(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Amount is required';
                            final parsed = double.tryParse(v);
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        if (isIncome)
                          CustomTextField(
                            controller: _sourceController,
                            label: 'Source',
                            hint: 'e.g. Allowance, Part-time job',
                            prefixIcon: const Icon(Icons.work_outline_rounded,
                                color: AppColors.primary),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Source is required'
                                : null,
                          )
                        else
                          _CategoryPicker(
                            selected: _selectedCategory,
                            onChanged: (val) =>
                                setState(() => _selectedCategory = val),
                          ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          hint: 'Optional note',
                          prefixIcon: const Icon(Icons.notes_rounded,
                              color: AppColors.primary),
                        ),
                        const SizedBox(height: 16),
                        _DatePickerField(
                          date: _selectedDate,
                          onTap: _pickDate,
                        ),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: isEditing ? 'Save Changes' : 'Add Transaction',
                          isLoading: _isSaving,
                          onPressed: _handleSave,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;

  const _CategoryPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500, color: Colors.black87)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: expenseCategories.map((cat) {
            final isSelected = selected == cat;
            final color = categoryColor(cat);
            return GestureDetector(
              onTap: () => onChanged(cat),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.15) : AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.shade300,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(categoryIcon(cat), size: 16, color: color),
                    const SizedBox(width: 6),
                    Text(cat,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? color : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        )),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Date',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500, color: Colors.black87)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.blushSoft.withOpacity(0.6),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 10),
                Text(DateFormat('MMM d, yyyy').format(date)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
