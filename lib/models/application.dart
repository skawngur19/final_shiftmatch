import 'package:shiftmatch/models/gig.dart';

enum ApplicationStatus {
  pending,
  accepted,
  scheduled,
  completed,
  reviewed,
  cancelled,
  disputed,
  rejected,
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.gigId,
    required this.employerName,
    required this.role,
    required this.imageAsset,
    required this.appliedDateLabel,
    required this.status,
    required this.selectedShift,
    required this.applicantEmail,
    required this.applicantName,
    this.applicantProgramAndSchool = '',
    this.applicantPhone = '',
    this.applicantBio = '',
    this.cancelReason,
    this.cancelledByEmail,
    this.cancelledAt,
    this.disputeReason,
    this.disputedByEmail,
    this.disputeResolution,
    this.disputeOpenedAt,
    this.disputeResolvedAt,
    this.scheduledAt,
    this.completedAt,
  });

  final String id;
  final String gigId;
  final String employerName;
  final String role;
  final String imageAsset;
  final String appliedDateLabel;
  final ApplicationStatus status;
  final ShiftSlot selectedShift;
  final String applicantEmail;
  final String applicantName;
  final String applicantProgramAndSchool;
  final String applicantPhone;
  final String applicantBio;
  final String? cancelReason;
  final String? cancelledByEmail;
  final DateTime? cancelledAt;
  final String? disputeReason;
  final String? disputedByEmail;
  final String? disputeResolution;
  final DateTime? disputeOpenedAt;
  final DateTime? disputeResolvedAt;
  final DateTime? scheduledAt;
  final DateTime? completedAt;

  bool get hasWorked =>
      status == ApplicationStatus.completed ||
      status == ApplicationStatus.reviewed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'gigId': gigId,
        'employerName': employerName,
        'role': role,
        'imageAsset': imageAsset,
        'appliedDateLabel': appliedDateLabel,
        'status': status.name,
        'selectedShift': selectedShift.toJson(),
        'applicantEmail': applicantEmail,
        'applicantName': applicantName,
        'applicantProgramAndSchool': applicantProgramAndSchool,
        'applicantPhone': applicantPhone,
        'applicantBio': applicantBio,
        'cancelReason': cancelReason,
        'cancelledByEmail': cancelledByEmail,
        'cancelledAt': cancelledAt?.toIso8601String(),
        'disputeReason': disputeReason,
        'disputedByEmail': disputedByEmail,
        'disputeResolution': disputeResolution,
        'disputeOpenedAt': disputeOpenedAt?.toIso8601String(),
        'disputeResolvedAt': disputeResolvedAt?.toIso8601String(),
        'scheduledAt': scheduledAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String key) {
      final value = json[key] as String?;
      return value == null ? null : DateTime.parse(value);
    }

    return JobApplication(
      id: json['id'] as String,
      gigId: json['gigId'] as String,
      employerName: json['employerName'] as String,
      role: json['role'] as String,
      imageAsset: json['imageAsset'] as String,
      appliedDateLabel: json['appliedDateLabel'] as String,
      status: ApplicationStatus.values.byName(json['status'] as String),
      selectedShift: ShiftSlot.fromJson(
        json['selectedShift'] as Map<String, dynamic>,
      ),
      applicantEmail: json['applicantEmail'] as String,
      applicantName: json['applicantName'] as String,
      applicantProgramAndSchool:
          json['applicantProgramAndSchool'] as String? ?? '',
      applicantPhone: json['applicantPhone'] as String? ?? '',
      applicantBio: json['applicantBio'] as String? ?? '',
      cancelReason: json['cancelReason'] as String?,
      cancelledByEmail: json['cancelledByEmail'] as String?,
      cancelledAt: parseDate('cancelledAt'),
      disputeReason: json['disputeReason'] as String?,
      disputedByEmail: json['disputedByEmail'] as String?,
      disputeResolution: json['disputeResolution'] as String?,
      disputeOpenedAt: parseDate('disputeOpenedAt'),
      disputeResolvedAt: parseDate('disputeResolvedAt'),
      scheduledAt: parseDate('scheduledAt'),
      completedAt: parseDate('completedAt'),
    );
  }

  JobApplication copyWith({
    ApplicationStatus? status,
    ShiftSlot? selectedShift,
    String? appliedDateLabel,
    String? applicantName,
    String? applicantEmail,
    String? applicantProgramAndSchool,
    String? applicantPhone,
    String? applicantBio,
    String? employerName,
    String? cancelReason,
    String? cancelledByEmail,
    DateTime? cancelledAt,
    String? disputeReason,
    String? disputedByEmail,
    String? disputeResolution,
    DateTime? disputeOpenedAt,
    DateTime? disputeResolvedAt,
    DateTime? scheduledAt,
    DateTime? completedAt,
  }) {
    return JobApplication(
      id: id,
      gigId: gigId,
      employerName: employerName ?? this.employerName,
      role: role,
      imageAsset: imageAsset,
      appliedDateLabel: appliedDateLabel ?? this.appliedDateLabel,
      status: status ?? this.status,
      selectedShift: selectedShift ?? this.selectedShift,
      applicantEmail: applicantEmail ?? this.applicantEmail,
      applicantName: applicantName ?? this.applicantName,
      applicantProgramAndSchool:
          applicantProgramAndSchool ?? this.applicantProgramAndSchool,
      applicantPhone: applicantPhone ?? this.applicantPhone,
      applicantBio: applicantBio ?? this.applicantBio,
      cancelReason: cancelReason ?? this.cancelReason,
      cancelledByEmail: cancelledByEmail ?? this.cancelledByEmail,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      disputeReason: disputeReason ?? this.disputeReason,
      disputedByEmail: disputedByEmail ?? this.disputedByEmail,
      disputeResolution: disputeResolution ?? this.disputeResolution,
      disputeOpenedAt: disputeOpenedAt ?? this.disputeOpenedAt,
      disputeResolvedAt: disputeResolvedAt ?? this.disputeResolvedAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class StudentReview {
  const StudentReview({
    required this.id,
    required this.applicationId,
    required this.gigId,
    required this.studentEmail,
    required this.studentName,
    required this.role,
    required this.businessEmail,
    required this.businessName,
    required this.dateLabel,
    required this.rating,
    required this.comment,
  });

  final String id;
  final String applicationId;
  final String gigId;
  final String studentEmail;
  final String studentName;
  final String role;
  final String businessEmail;
  final String businessName;
  final String dateLabel;
  final int rating;
  final String comment;

  Map<String, dynamic> toJson() => {
        'id': id,
        'applicationId': applicationId,
        'gigId': gigId,
        'studentEmail': studentEmail,
        'studentName': studentName,
        'role': role,
        'businessEmail': businessEmail,
        'businessName': businessName,
        'dateLabel': dateLabel,
        'rating': rating,
        'comment': comment,
      };

  factory StudentReview.fromJson(Map<String, dynamic> json) {
    return StudentReview(
      id: json['id'] as String,
      applicationId: json['applicationId'] as String,
      gigId: json['gigId'] as String,
      studentEmail: json['studentEmail'] as String,
      studentName: json['studentName'] as String,
      role: json['role'] as String,
      businessEmail: json['businessEmail'] as String,
      businessName: json['businessName'] as String,
      dateLabel: json['dateLabel'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
    );
  }
}
