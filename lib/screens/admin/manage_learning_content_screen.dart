import 'package:flutter/material.dart';
import '../../models/learning_content_model.dart';
import '../../services/learning_content_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class ManageLearningContentScreen extends StatelessWidget {
  const ManageLearningContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = LearningContentService();

    return Scaffold(
      appBar: const GradientAppBar(title: 'Manage Learning Content'),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const _AddEditContentScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: AppBackground(
        child: SafeArea(
          child: StreamBuilder<List<LearningContentModel>>(
            stream: service.streamAll(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final topics = snapshot.data!;

              if (topics.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('📚', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 12),
                      Text('No learning content yet',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: GradientButton(
                          label: 'Seed Default Topics',
                          onPressed: () => service.seedDefaults(),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 90),
                itemCount: topics.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final topic = topics[index];
                  return _ContentTile(topic: topic, service: service);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ContentTile extends StatelessWidget {
  final LearningContentModel topic;
  final LearningContentService service;

  const _ContentTile({required this.topic, required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(topic.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Switch(
                value: topic.isActive,
                activeColor: AppColors.primary,
                onChanged: (val) =>
                    service.updateContent(topic.copyWith(isActive: val)),
              ),
            ],
          ),
          Text(topic.topic,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => _AddEditContentScreen(existing: topic)),
                  );
                },
                icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                label: const Text('Edit', style: TextStyle(color: AppColors.primary)),
              ),
              TextButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete this topic?'),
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
                    await service.deleteContent(topic.contentId);
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.rose),
                label: const Text('Delete', style: TextStyle(color: AppColors.rose)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddEditContentScreen extends StatefulWidget {
  final LearningContentModel? existing;

  const _AddEditContentScreen({this.existing});

  @override
  State<_AddEditContentScreen> createState() => _AddEditContentScreenState();
}

class _AddEditContentScreenState extends State<_AddEditContentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _topicController = TextEditingController();
  final _teaserController = TextEditingController();
  final _bodyController = TextEditingController();
  final _service = LearningContentService();
  bool _isSaving = false;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final t = widget.existing!;
      _titleController.text = t.title;
      _topicController.text = t.topic;
      _teaserController.text = t.teaser;
      _bodyController.text = t.body;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _topicController.dispose();
    _teaserController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      if (isEditing) {
        final updated = widget.existing!.copyWith(
          title: _titleController.text.trim(),
          topic: _topicController.text.trim(),
          teaser: _teaserController.text.trim(),
          body: _bodyController.text.trim(),
        );
        await _service.updateContent(updated);
      } else {
        final content = LearningContentModel(
          contentId: '',
          title: _titleController.text.trim(),
          topic: _topicController.text.trim(),
          teaser: _teaserController.text.trim(),
          body: _bodyController.text.trim(),
          createdAt: DateTime.now(),
        );
        await _service.addContent(content);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not save. Please try again.'),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(title: isEditing ? 'Edit Topic' : 'Add Topic'),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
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
                          controller: _titleController,
                          label: 'Title',
                          hint: 'e.g. Budgeting Basics',
                          prefixIcon: const Icon(Icons.title_rounded, color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Title is required' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _topicController,
                          label: 'Category',
                          hint: 'e.g. Budgeting',
                          prefixIcon: const Icon(Icons.label_outline_rounded, color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Category is required' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _teaserController,
                          label: 'Short Teaser',
                          hint: 'One-line summary shown in the list',
                          prefixIcon: const Icon(Icons.short_text_rounded, color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Teaser is required' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _bodyController,
                          label: 'Full Lesson',
                          hint: 'The full educational content',
                          prefixIcon: const Icon(Icons.article_outlined, color: AppColors.primary),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Lesson content is required' : null,
                        ),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: isEditing ? 'Save Changes' : 'Add Topic',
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
