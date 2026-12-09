import 'package:flutter/material.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/screens/employer_reviews_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';
import 'package:shiftmatch/widgets/status_badge.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({
    super.key,
    required this.gigId,
  });

  final String gigId;

  void _openApplySheet(BuildContext context, Gig gig) {
    if (gig.availableShifts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No open shifts for ${gig.employerName} right now.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final state = AppStateScope.of(context);
    final existingApp = state.applicationForGig(gig.id);
    final initialShiftId = existingApp?.selectedShift.id ??
        gig.availableShifts
            .firstWhere(
              (s) =>
                  state.findConflictForShift(s) == null &&
                  state.findApplicationOverlap(s, excludeGigId: gig.id) == null,
              orElse: () => gig.availableShifts.first,
            )
            .id;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _ApplyShiftSheet(
          gig: gig,
          initialShiftId: initialShiftId,
          isUpdatingExisting: existingApp != null,
          onConfirm: (selectedShift) {
            state.applyToGig(gig, selectedShift);
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  existingApp != null
                      ? 'Updated shift for ${gig.employerName} (${selectedShift.compactLabel})'
                      : 'Applied to ${gig.employerName} for ${selectedShift.compactLabel}',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final gig = state.gigById(gigId);
    if (gig == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: const Center(child: Text('Gig not found.')),
      );
    }

    final bookmarked = state.isBookmarked(gig.id);
    final existingApplication = state.applicationForGig(gig.id);
    final isFilled = state.isGigFilled(gig.id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Job Details'),
        actions: [
          IconButton(
            onPressed: () {
              state.toggleBookmark(gig.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    bookmarked
                        ? 'Removed ${gig.employerName} from saved gigs'
                        : 'Saved ${gig.employerName} to bookmarks',
                  ),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: Icon(
              bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: bookmarked ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          gig.imageAsset,
                          width: double.infinity,
                          height: 192,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (gig.isVerified)
                        const Positioned(
                          top: 12,
                          right: 12,
                          child: VerifiedChip(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    gig.employerName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EmployerReviewsScreen(gigId: gig.id),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.starGold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            gig.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${gig.reviewCount} reviews)',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${state.distanceLabelFor(gig)} \u2022 ${gig.address}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    gig.role,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    gig.rateLabel,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (gig.isFlexibleHours)
                        const MetaTagChip(
                          icon: Icons.access_time_rounded,
                          label: 'Flexible Hours',
                        ),
                      MetaTagChip(
                        icon: Icons.work_outline_rounded,
                        label: gig.employmentType,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'About the Job',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    gig.about,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Requirements',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...gig.requirements.map(
                    (req) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              req,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (existingApplication != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.primaryLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_available_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Selected Shift',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  existingApplication.selectedShift.fullLabel,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ApplicationStatusBadge(
                            status: existingApplication.status,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: SafeArea(
              top: false,
              child: ElevatedButton(
                onPressed:
                    isFilled ? null : () => _openApplySheet(context, gig),
                child: Text(
                  isFilled
                      ? 'Position Filled'
                      : existingApplication == null
                          ? 'Apply Now'
                          : 'Update Shift / Re-apply',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyShiftSheet extends StatefulWidget {
  const _ApplyShiftSheet({
    required this.gig,
    required this.initialShiftId,
    required this.isUpdatingExisting,
    required this.onConfirm,
  });

  final Gig gig;
  final String initialShiftId;
  final bool isUpdatingExisting;
  final ValueChanged<ShiftSlot> onConfirm;

  @override
  State<_ApplyShiftSheet> createState() => _ApplyShiftSheetState();
}

class _ApplyShiftSheetState extends State<_ApplyShiftSheet> {
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialShiftId;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final selectedShift = widget.gig.availableShifts.firstWhere(
      (s) => s.id == _selectedId,
      orElse: () => widget.gig.availableShifts.first,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.isUpdatingExisting
                ? 'Choose a Shift for ${widget.gig.employerName}'
                : 'Select Shift & Apply',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ShiftMatch automatically checks your weekly class schedule.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ...widget.gig.availableShifts.map((shift) {
            final isSelected = shift.id == selectedShift.id;
            final classConflict = state.findConflictForShift(shift);
            final appOverlap = classConflict == null
                ? state.findApplicationOverlap(
                    shift,
                    excludeGigId: widget.gig.id,
                  )
                : null;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _selectedId = shift.id),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.primarySoft : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shift.fullLabel,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              classConflict != null
                                  ? 'Overlaps ${classConflict.dayFull} Class (${classConflict.timeRange})'
                                  : appOverlap != null
                                      ? 'Overlaps your ${appOverlap.employerName} shift (${appOverlap.selectedShift.timeRange})'
                                      : 'Fits your free schedule',
                              style: TextStyle(
                                color: (classConflict != null ||
                                        appOverlap != null)
                                    ? AppColors.danger
                                    : AppColors.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => widget.onConfirm(selectedShift),
            child: Text(
              widget.isUpdatingExisting
                  ? 'Save Selected Shift'
                  : 'Submit Application',
            ),
          ),
        ],
      ),
    );
  }
}
