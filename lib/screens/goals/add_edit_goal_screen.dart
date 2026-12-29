import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/savings_goal_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/rs_prefix.dart';
import '../../widgets/app_background.dart';

class AddEditGoalScreen extends StatefulWidget {
  final SavingsGoalModel? existing;

  const AddEditGoalScreen({super.key, this.existing});

  @override
  State<AddEditGoalScreen> createState() => _AddEditGoalScreenState();
}

class _AddEditGoalScreenState extends State<AddEditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _currentController = TextEditingController();
  final _contributionController = TextEditingController();
  DateTime _targetDate = DateTime.now().add(const Duration(days: 90));
  bool _isSaving = false;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final g = widget.existing!;
      _nameController.text = g.goalName;
      _targetController.text = g.targetAmount.toStringAsFixed(0);
      _currentController.text = g.currentAmount.toStringAsFixed(0);
      _contributionController.text = g.monthlyContribution.toStringAsFixed(0);
      _targetDate = g.targetDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    _contributionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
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
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<SavingsGoalProvider>();

    final target = double.tryParse(_targetController.text) ?? 0;
    final current = double.tryParse(_currentController.text) ?? 0;
    final contribution = double.tryParse(_contributionController.text) ?? 0;

    bool success;
    if (isEditing) {
      final updated = widget.existing!.copyWith(
        goalName: _nameController.text.trim(),
        targetAmount: target,
        currentAmount: current,
        targetDate: _targetDate,
        monthlyContribution: contribution,
        status: current >= target ? GoalStatus.completed : GoalStatus.active,
      );
      success = await provider.updateGoal(updated);
    } else {
      success = await provider.addGoal(
        goalName: _nameController.text.trim(),
        targetAmount: target,
        currentAmount: current,
        targetDate: _targetDate,
        monthlyContribution: contribution,
      );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(title: isEditing ? 'Edit Goal' : 'New Savings Goal'),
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
                      gradient: AppGradients.gold,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.emoji_events_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 16),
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
                          controller: _nameController,
                          label: 'Goal Name',
                          hint: 'e.g. New Laptop, Trip Fund',
                          prefixIcon: const Icon(Icons.flag_rounded,
                              color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Name is required' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _targetController,
                          label: 'Target Amount (PKR)',
                          hint: 'e.g. 50000',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const RsPrefix(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Target is required';
                            final parsed = double.tryParse(v);
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _currentController,
                          label: 'Current Savings (PKR)',
                          hint: 'e.g. 0',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const RsPrefix(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Enter 0 if none yet';
                            if (double.tryParse(v) == null) return 'Enter a valid amount';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _contributionController,
                          label: 'Monthly Contribution (PKR)',
                          hint: 'e.g. 5000',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const RsPrefix(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Enter 0 if unsure';
                            if (double.tryParse(v) == null) return 'Enter a valid amount';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _DatePickerField(date: _targetDate, onTap: _pickDate),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: isEditing ? 'Save Changes' : 'Create Goal',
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

class _DatePickerField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Target Date',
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
                const Icon(Icons.event_rounded, color: AppColors.primary, size: 18),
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
