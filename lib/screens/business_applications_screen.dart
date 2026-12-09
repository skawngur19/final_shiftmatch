import 'package:flutter/material.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class BusinessApplicationsScreen extends StatelessWidget {
  const BusinessApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final applications = state.employerApplications
        .where((application) => application.status == ApplicationStatus.pending)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Applicants')),
      body: applications.isEmpty
          ? const Center(child: Text('No pending applicants to review'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: applications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final application = applications[index];
                return Container(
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
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        application.role,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        application.applicantEmail,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (application.applicantProgramAndSchool.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          application.applicantProgramAndSchool,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (application.applicantPhone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          application.applicantPhone,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (application.applicantBio.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          application.applicantBio,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        application.selectedShift.fullLabel,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Applied ${application.appliedDateLabel}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<ApplicationStatus>(
                        segments: const [
                          ButtonSegment(
                            value: ApplicationStatus.pending,
                            label: Text('Pending'),
                          ),
                          ButtonSegment(
                            value: ApplicationStatus.accepted,
                            label: Text('Accept'),
                          ),
                          ButtonSegment(
                            value: ApplicationStatus.rejected,
                            label: Text('Reject'),
                          ),
                        ],
                        selected: {application.status},
                        onSelectionChanged: (selection) {
                          state.updateApplicationStatus(
                            application.id,
                            selection.first,
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
