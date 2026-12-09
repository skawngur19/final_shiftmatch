import 'package:shiftmatch/models/gig.dart';

enum ScheduleSlotType {
  classSlot,
  free,
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.dayShort,
    required this.dayFull,
    required this.startHour,
    required this.endHour,
    required this.type,
  });

  final String dayShort;
  final String dayFull;
  final int startHour;
  final int endHour;
  final ScheduleSlotType type;

  Map<String, dynamic> toJson() => {
        'dayShort': dayShort,
        'dayFull': dayFull,
        'startHour': startHour,
        'endHour': endHour,
        'type': type.name,
      };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) {
    return ScheduleEntry(
      dayShort: json['dayShort'] as String,
      dayFull: json['dayFull'] as String,
      startHour: json['startHour'] as int,
      endHour: json['endHour'] as int,
      type: ScheduleSlotType.values.byName(json['type'] as String),
    );
  }

  String get typeLabel => type == ScheduleSlotType.classSlot ? 'Class' : 'Free';

  String get timeRange =>
      '${formatClockHour(startHour)} \u2013 ${formatClockHour(endHour)}';

  String get displayText => '$timeRange ($typeLabel)';

  ScheduleEntry copyWith({
    int? startHour,
    int? endHour,
    ScheduleSlotType? type,
  }) {
    return ScheduleEntry(
      dayShort: dayShort,
      dayFull: dayFull,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      type: type ?? this.type,
    );
  }
}

class ScheduleConflict {
  const ScheduleConflict({
    required this.applicationId,
    required this.gigId,
    required this.gigName,
    required this.role,
    required this.dayFull,
    required this.classTimeRange,
    required this.shiftTimeRange,
    required this.conflictingShift,
  });

  final String applicationId;
  final String gigId;
  final String gigName;
  final String role;
  final String dayFull;
  final String classTimeRange;
  final String shiftTimeRange;
  final ShiftSlot conflictingShift;
}
