import 'package:flutter/material.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class FlexibleHoursChip extends StatelessWidget {
  const FlexibleHoursChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Flexible Hours',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class VerifiedChip extends StatelessWidget {
  const VerifiedChip({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 10,
        vertical: compact ? 4 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle,
            size: 13,
            color: AppColors.success,
          ),
          SizedBox(width: 4),
          Text(
            'Verified',
            style: TextStyle(
              color: AppColors.success,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class MetaTagChip extends StatelessWidget {
  const MetaTagChip({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ApplicationStatusBadge extends StatelessWidget {
  const ApplicationStatusBadge({
    super.key,
    required this.status,
  });

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    switch (status) {
      case ApplicationStatus.pending:
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        label = 'Pending';
      case ApplicationStatus.accepted:
        bg = AppColors.successBg;
        fg = AppColors.success;
        label = 'Accepted';
      case ApplicationStatus.scheduled:
        bg = AppColors.primarySoft;
        fg = AppColors.primary;
        label = 'Scheduled';
      case ApplicationStatus.completed:
        bg = AppColors.successBg;
        fg = AppColors.success;
        label = 'Completed';
      case ApplicationStatus.reviewed:
        bg = AppColors.successBg;
        fg = AppColors.success;
        label = 'Reviewed';
      case ApplicationStatus.cancelled:
        bg = AppColors.dangerBg;
        fg = AppColors.danger;
        label = 'Cancelled';
      case ApplicationStatus.disputed:
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        label = 'Disputed';
      case ApplicationStatus.rejected:
        bg = AppColors.dangerBg;
        fg = AppColors.danger;
        label = 'Rejected';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
