import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/support_query_model.dart';
import '../../services/support_query_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen({super.key});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _service = SupportQueryService();
  bool _isSaving = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final query = SupportQueryModel(
        queryId: '',
        userId: FirebaseAuth.instance.currentUser?.uid ?? '',
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
        submittedAt: DateTime.now(),
      );
      await _service.submitQuery(query);
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showConfirmationDialog();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not send your message. Please try again.'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: const BoxDecoration(
                gradient: AppGradients.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 16),
            const Text('Message sent!',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: 6),
            const Text(
              'We\'ve received your query and will get back to you soon.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Done',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Contact Support'),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text('Need help?', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text('Send us a message and we\'ll get back to you.',
                      style: Theme.of(context).textTheme.bodyMedium),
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
                      children: [
                        CustomTextField(
                          controller: _subjectController,
                          label: 'Subject',
                          hint: 'e.g. Can\'t add a transaction',
                          prefixIcon: const Icon(Icons.subject_rounded,
                              color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Subject is required' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _messageController,
                          label: 'Message',
                          hint: 'Describe your issue or question...',
                          prefixIcon: const Icon(Icons.message_outlined,
                              color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Message is required' : null,
                        ),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: 'Send Message',
                          isLoading: _isSaving,
                          onPressed: _handleSubmit,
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
