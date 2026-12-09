import 'package:flutter/material.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const _days = [
    ('Mon', 'Monday'),
    ('Tue', 'Tuesday'),
    ('Wed', 'Wednesday'),
    ('Thu', 'Thursday'),
    ('Fri', 'Friday'),
    ('Sat', 'Saturday'),
    ('Sun', 'Sunday'),
  ];

  void _openEditDaySheet(
    BuildContext context,
    ScheduleEntry entry, {
    bool isNew = false,
  }) {
    final state = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _EditScheduleEntrySheet(
          entry: entry,
          isNew: isNew,
          onSave: (startHour, endHour, type) {
            if (isNew) {
              state.addScheduleEntry(
                ScheduleEntry(
                  dayShort: entry.dayShort,
                  dayFull: entry.dayFull,
                  startHour: startHour,
                  endHour: endHour,
                  type: type,
                ),
              );
            } else {
              state.updateScheduleEntry(
                dayShort: entry.dayShort,
                startHour: startHour,
                endHour: endHour,
                type: type,
              );
            }
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${isNew ? 'Added' : 'Updated'} ${entry.dayFull} schedule',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );
  }

  void _openAddDayPicker(BuildContext context) {
    final state = AppStateScope.of(context);
    final configuredDays =
        state.schedule.map((entry) => entry.dayShort).toSet();
    final availableDays =
        _days.where((day) => !configuredDays.contains(day.$1)).toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose a Day to Add',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final day in availableDays)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(day.$2),
                  trailing: const Icon(Icons.add_rounded),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openEditDaySheet(
                      context,
                      ScheduleEntry(
                        dayShort: day.$1,
                        dayFull: day.$2,
                        startHour: 8,
                        endHour: 12,
                        type: ScheduleSlotType.classSlot,
                      ),
                      isNew: true,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _openQuickEditPicker(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
              const SizedBox(height: 14),
              const Text(
                'Select a Day to Edit',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...state.schedule.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    entry.dayFull,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    entry.displayText,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openEditDaySheet(context, entry);
                  },
                ),
              ),
              if (state.schedule.length < _days.length)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.add_rounded),
                  title: const Text('Add another day'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openAddDayPicker(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _openAlternativeShiftsSheet(
    BuildContext context,
    ScheduleConflict conflict,
  ) {
    final state = AppStateScope.of(context);
    final alternatives = state.getConflictFreeAlternativeShifts(conflict.gigId);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _AlternativeShiftsSheet(
          conflict: conflict,
          alternatives: alternatives,
          onSelectShift: (shift) {
            state.switchApplicationShift(conflict.applicationId, shift);
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Switched ${conflict.gigName} shift to ${shift.fullLabel}',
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
    final entries = state.schedule;
    final conflicts = state.conflicts;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => state.setTab(0),
        ),
        title: const Text('Schedule & Conflict Alert'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Weekly Schedule',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: entries.isEmpty
                      ? () => _openAddDayPicker(context)
                      : () => _openQuickEditPicker(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    entries.isEmpty ? 'Add Schedule' : 'Edit',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No schedule added yet',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add your class and free-time blocks to check shifts for conflicts.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A1A1D2E),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: List.generate(entries.length, (index) {
                    final entry = entries[index];
                    final isLast = index == entries.length - 1;
                    return Column(
                      children: [
                        InkWell(
                          onTap: () => _openEditDaySheet(context, entry),
                          borderRadius: BorderRadius.vertical(
                            top: index == 0
                                ? const Radius.circular(16)
                                : Radius.zero,
                            bottom: isLast
                                ? const Radius.circular(16)
                                : Radius.zero,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 46,
                                  child: Text(
                                    entry.dayShort,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.displayText,
                                    style: TextStyle(
                                      color: entry.type ==
                                              ScheduleSlotType.classSlot
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!isLast) const Divider(height: 1),
                      ],
                    );
                  }),
                ),
              ),
            const SizedBox(height: 18),
            if (entries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Add a schedule to see whether your shifts overlap with classes.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              )
            else if (conflicts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFB7E9CE)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All Clear \u2014 No Schedule Conflicts',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'All of your active gig shifts fit cleanly inside your free schedule blocks.',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...conflicts.map(
                (conflict) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.dangerBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.priority_high_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Schedule Conflict Detected',
                                  style: TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'This shift overlaps with your class schedule on ${conflict.dayFull}, ${conflict.classTimeRange}.',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: OutlinedButton(
                          onPressed: () =>
                              _openAlternativeShiftsSheet(context, conflict),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.border),
                            minimumSize: const Size(210, 42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'View Alternative Shifts',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditScheduleEntrySheet extends StatefulWidget {
  const _EditScheduleEntrySheet({
    required this.entry,
    required this.isNew,
    required this.onSave,
  });

  final ScheduleEntry entry;
  final bool isNew;
  final void Function(int startHour, int endHour, ScheduleSlotType type) onSave;

  @override
  State<_EditScheduleEntrySheet> createState() =>
      _EditScheduleEntrySheetState();
}

class _EditScheduleEntrySheetState extends State<_EditScheduleEntrySheet> {
  late int _startHour;
  late int _endHour;
  late ScheduleSlotType _type;

  @override
  void initState() {
    super.initState();
    _startHour = widget.entry.startHour;
    _endHour = widget.entry.endHour;
    _type = widget.entry.type;
  }

  @override
  Widget build(BuildContext context) {
    final hours = List<int>.generate(15, (i) => i + 7); // 7 AM to 9 PM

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
            '${widget.isNew ? 'Add' : 'Edit'} ${widget.entry.dayFull} Schedule',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TypeChoiceCard(
                  label: 'Class',
                  icon: Icons.school_outlined,
                  selected: _type == ScheduleSlotType.classSlot,
                  onTap: () =>
                      setState(() => _type = ScheduleSlotType.classSlot),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TypeChoiceCard(
                  label: 'Free',
                  icon: Icons.event_available_outlined,
                  selected: _type == ScheduleSlotType.free,
                  onTap: () => setState(() => _type = ScheduleSlotType.free),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _startHour,
                  decoration: const InputDecoration(labelText: 'Start'),
                  items: hours
                      .where((h) => h < 21)
                      .map(
                        (h) => DropdownMenuItem<int>(
                          value: h,
                          child: Text(formatClockHour(h)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _startHour = value;
                      if (_endHour <= _startHour) {
                        _endHour = _startHour + 1;
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey<int>(_endHour),
                  initialValue: _endHour,
                  decoration: const InputDecoration(labelText: 'End'),
                  items: hours
                      .where((h) => h > _startHour)
                      .map(
                        (h) => DropdownMenuItem<int>(
                          value: h,
                          child: Text(formatClockHour(h)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _endHour = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => widget.onSave(_startHour, _endHour, _type),
            child: Text(widget.isNew ? 'Add Schedule' : 'Save Schedule'),
          ),
        ],
      ),
    );
  }
}

class _TypeChoiceCard extends StatelessWidget {
  const _TypeChoiceCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.inputFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlternativeShiftsSheet extends StatelessWidget {
  const _AlternativeShiftsSheet({
    required this.conflict,
    required this.alternatives,
    required this.onSelectShift,
  });

  final ScheduleConflict conflict;
  final List<ShiftSlot> alternatives;
  final ValueChanged<ShiftSlot> onSelectShift;

  @override
  Widget build(BuildContext context) {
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
            'Alternative Shifts \u2022 ${conflict.gigName}',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a conflict-free ${conflict.role} shift:',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          if (alternatives.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No conflict-free slots available. Try adjusting your weekly schedule.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...alternatives.map(
              (shift) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.successBg,
                      child: Icon(
                        Icons.check_rounded,
                        color: AppColors.success,
                      ),
                    ),
                    title: Text(
                      shift.fullLabel,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: const Text(
                      'No overlap with classes',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () => onSelectShift(shift),
                      child: const Text('Switch'),
                    ),
                    onTap: () => onSelectShift(shift),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
