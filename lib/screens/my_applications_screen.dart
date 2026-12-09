import 'package:flutter/material.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/screens/job_details_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';
import 'package:shiftmatch/utils/paginator.dart';
import 'package:shiftmatch/widgets/bottom_nav_bar.dart';
import 'package:shiftmatch/widgets/paginated_scroll_listener.dart';
import 'package:shiftmatch/widgets/status_badge.dart';
import 'package:shiftmatch/widgets/application_action_dialogs.dart';

class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  ApplicationStatus _selectedTab = ApplicationStatus.pending;
  final Paginator _paginator = Paginator(pageSize: 10);

  void _selectTab(ApplicationStatus status) {
    if (_selectedTab == status) return;
    setState(() {
      _selectedTab = status;
      _paginator.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final all = state.applicationsByStatus(_selectedTab);
    final items = _paginator.page(all);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('My Applications'),
      ),
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                _UnderlineTab(
                  label: 'Pending',
                  isActive: _selectedTab == ApplicationStatus.pending,
                  onTap: () => _selectTab(ApplicationStatus.pending),
                ),
                _UnderlineTab(
                  label: 'Active & history',
                  isActive: _selectedTab == ApplicationStatus.accepted,
                  onTap: () => _selectTab(ApplicationStatus.accepted),
                ),
                _UnderlineTab(
                  label: 'Rejected',
                  isActive: _selectedTab == ApplicationStatus.rejected,
                  onTap: () => _selectTab(ApplicationStatus.rejected),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inbox_outlined,
                            size: 46,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No ${_selectedTab.name} applications',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Browse verified gigs nearby to apply for shifts that match your free hours.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : PaginatedScrollListener(
                    hasMore: _paginator.hasMore(all.length),
                    onLoadMore: () =>
                        setState(() => _paginator.loadMore(all.length)),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final app = items[index];
                        return _ApplicationCard(
                          state: state,
                          application: app,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    JobDetailsScreen(gigId: app.gigId),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: ShiftMatchBottomNavBar(
        currentIndex: state.currentTabIndex,
        onTap: (tabIndex) {
          state.setTab(tabIndex);
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? AppColors.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? AppColors.primary : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.state,
    required this.application,
    required this.onTap,
  });

  final AppState state;
  final JobApplication application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A1A1D2E),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      application.imageAsset,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                application.employerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ApplicationStatusBadge(status: application.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          application.role,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Applied on ${application.appliedDateLabel}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (application.cancelReason != null ||
                  application.disputeReason != null) ...[
                const SizedBox(height: 8),
                Text(
                  application.cancelReason ??
                      'Dispute: ${application.disputeReason}'
                          '${application.disputeResolution == null ? '' : '\nResolution: ${application.disputeResolution}'}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
              if (state.canCancelApplication(application.id) ||
                  state.canOpenApplicationDispute(application.id) ||
                  state.canResolveApplicationDispute(application.id)) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (state.canCancelApplication(application.id))
                      TextButton(
                        onPressed: () async {
                          final reason = await requestApplicationNote(
                            context,
                            title: 'Cancel shift',
                            label: 'Reason for cancellation',
                            submitLabel: 'Cancel shift',
                          );
                          if (reason != null) {
                            state.cancelApplication(
                              application.id,
                              reason: reason,
                            );
                          }
                        },
                        child: const Text('Cancel shift'),
                      ),
                    if (state.canOpenApplicationDispute(application.id))
                      TextButton(
                        onPressed: () async {
                          final reason = await requestApplicationNote(
                            context,
                            title: 'Open a dispute',
                            label: 'Describe the issue',
                            submitLabel: 'Submit dispute',
                          );
                          if (reason != null) {
                            state.openApplicationDispute(
                              application.id,
                              reason: reason,
                            );
                          }
                        },
                        child: const Text('Open dispute'),
                      ),
                    if (state.canResolveApplicationDispute(application.id))
                      TextButton(
                        onPressed: () async {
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
                        },
                        child: const Text('Resolve dispute'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
