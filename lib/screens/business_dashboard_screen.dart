import 'package:flutter/material.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';
import 'package:shiftmatch/widgets/star_rating_row.dart';
import 'package:shiftmatch/widgets/application_action_dialogs.dart';

class BusinessDashboardScreen extends StatelessWidget {
  const BusinessDashboardScreen({super.key});

  void _openStudentReviewSheet(
    BuildContext context,
    AppState state,
    JobApplication application,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _WriteStudentReviewSheet(
        studentName: application.applicantName,
        role: application.role,
        onSubmit: (rating, comment) {
          final posted = state.postStudentReview(
            application.id,
            rating: rating,
            comment: comment,
          );
          Navigator.of(sheetContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                posted
                    ? 'Review posted for ${application.applicantName}'
                    : 'Only accepted applicants can be reviewed once.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  bool _isActiveShift(JobApplication application) =>
      application.status == ApplicationStatus.accepted ||
      application.status == ApplicationStatus.scheduled ||
      application.status == ApplicationStatus.completed ||
      application.status == ApplicationStatus.reviewed ||
      application.status == ApplicationStatus.disputed;

  Future<void> _cancelShift(
    BuildContext context,
    AppState state,
    JobApplication application,
  ) async {
    final reason = await requestApplicationNote(
      context,
      title: 'Cancel shift',
      label: 'Reason for cancellation',
      submitLabel: 'Cancel shift',
    );
    if (reason != null) {
      state.cancelApplication(application.id, reason: reason);
    }
  }

  Future<void> _openDispute(
    BuildContext context,
    AppState state,
    JobApplication application,
  ) async {
    final reason = await requestApplicationNote(
      context,
      title: 'Open a dispute',
      label: 'Describe the issue',
      submitLabel: 'Submit dispute',
    );
    if (reason != null) {
      state.openApplicationDispute(application.id, reason: reason);
    }
  }

  Future<void> _resolveDispute(
    BuildContext context,
    AppState state,
    JobApplication application,
  ) async {
    final resolution = await requestApplicationNote(
      context,
      title: 'Resolve dispute',
      label: 'Resolution notes',
      submitLabel: 'Resolve',
    );
    if (resolution != null) {
      state.resolveApplicationDispute(
        application.id,
        resolution: resolution,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final apps = state.employerApplications;
    final pending =
        apps.where((app) => app.status == ApplicationStatus.pending).length;
    final activeShifts = apps.where(_isActiveShift).length;
    final shiftHistory = apps
        .where(
          (app) =>
              app.status != ApplicationStatus.pending &&
              app.status != ApplicationStatus.rejected,
        )
        .toList();
    final reviews = state.employerReviews;
    final averageRating = reviews.isEmpty
        ? 0.0
        : reviews.fold<int>(
              0,
              (total, entry) => total + entry.review.rating,
            ) /
            reviews.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Business Dashboard', style: TextStyle(fontSize: 18)),
            Text(
              state.employerName,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Open Gigs',
                  value: '${state.openEmployerGigs.length}',
                  icon: Icons.work_outline_rounded,
                  onTap: () => state.setTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  label: 'Pending',
                  value: '$pending',
                  icon: Icons.pending_actions_rounded,
                  onTap: () => state.setTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Applicants',
                  value: '${apps.length}',
                  icon: Icons.people_outline_rounded,
                  onTap: () => state.setTab(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  label: 'Active Shifts',
                  value: '$activeShifts',
                  icon: Icons.check_circle_outline_rounded,
                  onTap: () => state.setTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => state.setTab(1),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: const Text('Manage Gigs'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => state.setTab(2),
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Review Applicants'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Shift History',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (shiftHistory.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Accepted students and completed, cancelled, or disputed shifts will appear here.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...shiftHistory.map((application) {
              final review = state.studentReviewForApplication(application.id);
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.applicantName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${application.role} • ${application.applicantEmail}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (application.cancelReason != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Cancellation reason: ${application.cancelReason}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      application.status.name[0].toUpperCase() +
                          application.status.name.substring(1),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (application.status == ApplicationStatus.accepted)
                      OutlinedButton.icon(
                        onPressed: () {
                          state.markApplicationScheduled(application.id);
                        },
                        icon: const Icon(Icons.event_available_outlined),
                        label: const Text('Confirm Schedule'),
                      )
                    else if (application.status == ApplicationStatus.scheduled)
                      OutlinedButton.icon(
                        onPressed: () {
                          state.markApplicationWorkCompleted(application.id);
                        },
                        icon: const Icon(Icons.task_alt_rounded),
                        label: const Text('Mark Work Complete'),
                      ),
                    if (application.status == ApplicationStatus.completed &&
                        state.canReviewStudent(application.id))
                      OutlinedButton.icon(
                        onPressed: () => _openStudentReviewSheet(
                          context,
                          state,
                          application,
                        ),
                        icon: const Icon(Icons.rate_review_outlined),
                        label: const Text('Review Student'),
                      ),
                    if (application.status == ApplicationStatus.disputed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dispute: ${application.disputeReason ?? 'Details unavailable'}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (state.canResolveApplicationDispute(
                            application.id,
                          ))
                            OutlinedButton.icon(
                              onPressed: () => _resolveDispute(
                                context,
                                state,
                                application,
                              ),
                              icon: const Icon(Icons.done_all_rounded),
                              label: const Text('Resolve Dispute'),
                            )
                          else
                            const Text(
                              'Waiting for the other participant to respond.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    if (review case final nonNullReview?) ...[
                      Row(
                        children: [
                          StarRatingRow(
                            rating: nonNullReview.rating.toDouble(),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${nonNullReview.rating}/5 · ${nonNullReview.dateLabel}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      if (nonNullReview.comment.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          nonNullReview.comment,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                    if (state.canCancelApplication(application.id))
                      TextButton(
                        onPressed: () => _cancelShift(
                          context,
                          state,
                          application,
                        ),
                        child: const Text('Cancel shift'),
                      ),
                    if (state.canOpenApplicationDispute(application.id))
                      TextButton(
                        onPressed: () => _openDispute(
                          context,
                          state,
                          application,
                        ),
                        child: const Text('Open dispute'),
                      ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Student Reviews',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (reviews.isNotEmpty)
                Row(
                  children: [
                    StarRatingRow(rating: averageRating, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${averageRating.toStringAsFixed(1)} (${reviews.length})',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (reviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Student reviews for your gigs will appear here.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...reviews.map(
              (entry) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.review.reviewerName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        StarRatingRow(
                          rating: entry.review.rating.toDouble(),
                          size: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.gig.employerName} • ${entry.gig.role}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (entry.review.comment.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        entry.review.comment,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 112,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primary),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WriteStudentReviewSheet extends StatefulWidget {
  const _WriteStudentReviewSheet({
    required this.studentName,
    required this.role,
    required this.onSubmit,
  });

  final String studentName;
  final String role;
  final void Function(int rating, String comment) onSubmit;

  @override
  State<_WriteStudentReviewSheet> createState() =>
      _WriteStudentReviewSheetState();
}

class _WriteStudentReviewSheetState extends State<_WriteStudentReviewSheet> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review ${widget.studentName}',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.role,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) {
                  final value = index + 1;
                  return IconButton(
                    onPressed: () => setState(() => _rating = value),
                    icon: Icon(
                      value <= _rating ? Icons.star_rounded : Icons.star_border,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Feedback',
                hintText: 'Share how the student worked with your team.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => widget.onSubmit(
                  _rating,
                  _commentController.text,
                ),
                child: const Text('Post Student Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
