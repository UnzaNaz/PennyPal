import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/support_query_model.dart';
import '../../services/support_query_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class ManageSupportQueriesScreen extends StatelessWidget {
  const ManageSupportQueriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupportQueryService();

    return Scaffold(
      appBar: const GradientAppBar(title: 'Support Queries'),
      body: AppBackground(
        child: SafeArea(
          child: StreamBuilder<List<SupportQueryModel>>(
            stream: service.streamAll(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final queries = snapshot.data!;
              if (queries.isEmpty) {
                return const Center(child: Text('No support queries yet.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: queries.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final query = queries[index];
                  return _QueryTile(query: query, service: service);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QueryTile extends StatelessWidget {
  final SupportQueryModel query;
  final SupportQueryService service;

  const _QueryTile({required this.query, required this.service});

  @override
  Widget build(BuildContext context) {
    final isResolved = query.status == 'resolved';

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _QueryDetailSheet(query: query, service: service),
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
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                // color: isResolved ? AppColors.primaryLight : AppColors.goldSoft,
                color: isResolved ? AppColors.blushSoft : AppColors.goldSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isResolved ? Icons.check_circle_outline_rounded : Icons.hourglass_empty_rounded,
                color: isResolved ? AppColors.primary : AppColors.gold,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(query.subject, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    query.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                // color: isResolved ? AppColors.primaryLight : AppColors.goldSoft,
                color: isResolved ? AppColors.blushSoft : AppColors.goldSoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                isResolved ? 'Resolved' : 'Open',
                style: TextStyle(
                    fontSize: 10, color: isResolved ? AppColors.primary : AppColors.gold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueryDetailSheet extends StatefulWidget {
  final SupportQueryModel query;
  final SupportQueryService service;

  const _QueryDetailSheet({required this.query, required this.service});

  @override
  State<_QueryDetailSheet> createState() => _QueryDetailSheetState();
}

class _QueryDetailSheetState extends State<_QueryDetailSheet> {
  final _responseController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.query.adminResponse != null) {
      _responseController.text = widget.query.adminResponse!;
    }
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _handleResolve() async {
    if (_responseController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    await widget.service.respondAndResolve(
      widget.query.queryId,
      _responseController.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isResolved = widget.query.status == 'resolved';

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.query.subject,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, yyyy · h:mm a').format(widget.query.submittedAt),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(widget.query.message),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _responseController,
              label: 'Your Response',
              hint: 'Write a reply to the student...',
              prefixIcon: const Icon(Icons.reply_rounded, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: isResolved ? 'Update Response' : 'Mark Resolved & Reply',
              isLoading: _isSaving,
              onPressed: _handleResolve,
            ),
          ],
        ),
      ),
    );
  }
}
