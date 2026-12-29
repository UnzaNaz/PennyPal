import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/budget_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/rs_prefix.dart';
import '../../widgets/app_background.dart';

class SetBudgetScreen extends StatefulWidget {
  const SetBudgetScreen({super.key});

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  double _alertThreshold = 80;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = context.read<BudgetProvider>().currentBudget;
    if (existing != null) {
      _amountController.text = existing.limitAmount.toStringAsFixed(0);
      _alertThreshold = existing.alertThreshold;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<BudgetProvider>();
    final amount = double.tryParse(_amountController.text) ?? 0;
    final success = await provider.saveBudget(
      limitAmount: amount,
      alertThreshold: _alertThreshold,
    );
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
    final isEditing = context.watch<BudgetProvider>().currentBudget != null;
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: GradientAppBar(title: isEditing ? 'Edit Budget' : 'Set Budget'),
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
                      gradient: AppGradients.primary,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.magenta.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.flag_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 16),
                  Text('Budget for $monthLabel',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Set how much you plan to spend this month.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(
                          controller: _amountController,
                          label: 'Monthly Budget (PKR)',
                          hint: 'e.g. 20000',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const RsPrefix(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Enter a budget amount';
                            final parsed = double.tryParse(v);
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        Text('Alert me when I reach',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                value: _alertThreshold,
                                min: 50,
                                max: 100,
                                divisions: 10,
                                activeColor: AppColors.primary,
                                label: '${_alertThreshold.round()}%',
                                onChanged: (v) => setState(() => _alertThreshold = v),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.blushSoft,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                '${_alertThreshold.round()}%',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        GradientButton(
                          label: isEditing ? 'Save Changes' : 'Set Budget',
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

