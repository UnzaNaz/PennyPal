import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/app_background.dart';

class ManageStudentsScreen extends StatelessWidget {
  const ManageStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Single equality filter only — no orderBy, no composite index risk.
    final stream = FirebaseFirestore.instance
        .collection('Users')
        .where('role', isEqualTo: 'student')
        .snapshots();

    return Scaffold(
      appBar: const GradientAppBar(title: 'Manage Students'),
      body: AppBackground(
        child: SafeArea(
          child: StreamBuilder<QuerySnapshot>(
            stream: stream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final students = snapshot.data!.docs
                  .map((doc) =>
                      UserModel.fromMap(doc.data() as Map<String, dynamic>))
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

              if (students.isEmpty) {
                return const Center(child: Text('No students registered yet.'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: students.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final student = students[index];
                  return _StudentTile(student: student);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final UserModel student;

  const _StudentTile({required this.student});

  Future<void> _toggleDisabled(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(student.isDisabled ? 'Enable this account?' : 'Disable this account?'),
        content: Text(student.isDisabled
            ? '${student.fullName} will be able to log in again.'
            : '${student.fullName} will not be able to log in until re-enabled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              student.isDisabled ? 'Enable' : 'Disable',
              style: TextStyle(color: student.isDisabled ? AppColors.primary : AppColors.rose),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(student.userId)
          .update({'isDisabled': !student.isDisabled});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: student.isDisabled ? AppColors.rose.withOpacity(0.4) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            // backgroundColor: student.isDisabled ? AppColors.roseSoft : AppColors.primaryLight,
            backgroundColor: student.isDisabled ? AppColors.roseSoft : AppColors.blushSoft,
            child: Icon(
              Icons.person_rounded,
              color: student.isDisabled ? AppColors.rose : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(student.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (student.isDisabled) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.roseSoft,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text('Disabled',
                            style: TextStyle(fontSize: 10, color: AppColors.rose)),
                      ),
                    ],
                  ],
                ),
                Text(student.email,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text(student.mobileNumber,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text('Joined ${DateFormat('MMM d, yyyy').format(student.createdAt)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: !student.isDisabled,
            activeColor: AppColors.primary,
            onChanged: (_) => _toggleDisabled(context),
          ),
        ],
      ),
    );
  }
}
