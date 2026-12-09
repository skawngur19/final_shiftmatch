import 'package:flutter/material.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class BusinessGigsScreen extends StatelessWidget {
  const BusinessGigsScreen({super.key});

  void _showAddGigSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _PostGigSheet(
          onPost: (role, hourlyRate, address, description, workersNeeded) {
            final state = AppStateScope.of(context);
            final now = DateTime.now().microsecondsSinceEpoch;
            state.addEmployerGig(
              Gig(
                id: 'gig-$now',
                employerName: state.employerName,
                role: role,
                hourlyRate: hourlyRate,
                workersNeeded: workersNeeded,
                distanceKm: 1,
                latitude: 10.7202,
                longitude: 122.5621,
                address: address,
                rating: 0,
                reviewCount: 0,
                isFlexibleHours: true,
                employmentType: 'Part-time',
                isVerified: true,
                imageAsset: 'assets/images/cafe_horizon.jpg',
                about: description.isEmpty
                    ? 'New shift opportunity at ${state.employerName}.'
                    : description,
                requirements: const [
                  'Reliable and available for scheduled shifts',
                ],
                availableShifts: [
                  ShiftSlot(
                    id: 'slot-$now',
                    dayShort: 'Sat',
                    dayFull: 'Saturday',
                    startHour: 9,
                    endHour: 13,
                  ),
                ],
                ratingBreakdown: const RatingBreakdown(
                  payPunctuality: 0,
                  respectForHours: 0,
                  workEnvironment: 0,
                ),
                reviews: const [],
              ),
            );
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gig posted')),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final gigs = state.employerGigs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Gigs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGigSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post Gig'),
      ),
      body: gigs.isEmpty
          ? const Center(child: Text('No gig listings yet'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: gigs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final gig = gigs[index];
                final applicantCount = state.employerApplications
                    .where((app) => app.gigId == gig.id)
                    .length;
                final acceptedCount = state.acceptedApplicantCount(gig.id);
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gig.role,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${gig.rateLabel}  \u2022  '
                              '$acceptedCount/${gig.workersNeeded} hired  '
                              '\u2022  $applicantCount applicants',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (state.isGigFilled(gig.id))
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  'Filled',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove gig',
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Remove gig?'),
                              content: Text(
                                'Remove ${gig.role} and its applications?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            state.removeEmployerGig(gig.id);
                          }
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _PostGigSheet extends StatefulWidget {
  const _PostGigSheet({required this.onPost});

  final void Function(
    String role,
    int hourlyRate,
    String address,
    String description,
    int workersNeeded,
  ) onPost;

  @override
  State<_PostGigSheet> createState() => _PostGigSheetState();
}

class _PostGigSheetState extends State<_PostGigSheet> {
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _rateController =
      TextEditingController(text: '120');
  final TextEditingController _workersNeededController =
      TextEditingController(text: '1');
  final TextEditingController _addressController =
      TextEditingController(text: 'Iloilo City');
  final TextEditingController _descriptionController = TextEditingController();
  String? _workersNeededError;

  @override
  void dispose() {
    _roleController.dispose();
    _rateController.dispose();
    _workersNeededController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Post a Gig',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _roleController,
              decoration: const InputDecoration(labelText: 'Role'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Hourly rate (PHP)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _workersNeededController,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_workersNeededError != null) {
                  setState(() => _workersNeededError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Number of workers needed',
                errorText: _workersNeededError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'Job Description',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                final role = _roleController.text.trim();
                if (role.isEmpty) return;
                final workersNeeded =
                    int.tryParse(_workersNeededController.text);
                if (workersNeeded == null || workersNeeded < 1) {
                  setState(
                    () => _workersNeededError = 'Enter at least 1 worker',
                  );
                  return;
                }
                widget.onPost(
                  role,
                  int.tryParse(_rateController.text) ?? 120,
                  _addressController.text.trim().isEmpty
                      ? 'Iloilo City'
                      : _addressController.text.trim(),
                  _descriptionController.text.trim(),
                  workersNeeded,
                );
              },
              child: const Text('Post Gig'),
            ),
          ],
        ),
      ),
    );
  }
}
