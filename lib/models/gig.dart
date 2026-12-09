String formatClockHour(int hour) {
  final normalized = hour % 24;
  if (normalized == 0) return '12:00 AM';
  if (normalized == 12) return '12:00 PM';
  if (normalized < 12) return '$normalized:00 AM';
  return '${normalized - 12}:00 PM';
}

bool hoursOverlap(int aStart, int aEnd, int bStart, int bEnd) =>
    aStart < bEnd && aEnd > bStart;

class ShiftSlot {
  const ShiftSlot({
    required this.id,
    required this.dayShort,
    required this.dayFull,
    required this.startHour,
    required this.endHour,
  });

  final String id;
  final String dayShort;
  final String dayFull;
  final int startHour;
  final int endHour;

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayShort': dayShort,
        'dayFull': dayFull,
        'startHour': startHour,
        'endHour': endHour,
      };

  factory ShiftSlot.fromJson(Map<String, dynamic> json) {
    return ShiftSlot(
      id: json['id'] as String,
      dayShort: json['dayShort'] as String,
      dayFull: json['dayFull'] as String,
      startHour: json['startHour'] as int,
      endHour: json['endHour'] as int,
    );
  }

  String get timeRange =>
      '${formatClockHour(startHour)} \u2013 ${formatClockHour(endHour)}';

  String get fullLabel => '$dayFull, $timeRange';

  String get compactLabel => '$dayShort \u2022 $timeRange';
}

class RatingBreakdown {
  const RatingBreakdown({
    required this.payPunctuality,
    required this.respectForHours,
    required this.workEnvironment,
  });

  final double payPunctuality;
  final double respectForHours;
  final double workEnvironment;
}

class EmployerReview {
  const EmployerReview({
    required this.id,
    required this.reviewerName,
    this.avatarAsset,
    required this.dateLabel,
    required this.rating,
    required this.comment,
    required this.reviewerEmail,
  });

  final String id;
  final String reviewerName;
  final String? avatarAsset;
  final String dateLabel;
  final int rating;
  final String comment;
  final String reviewerEmail;

  Map<String, dynamic> toJson() => {
        'id': id,
        'reviewerName': reviewerName,
        'avatarAsset': avatarAsset,
        'dateLabel': dateLabel,
        'rating': rating,
        'comment': comment,
        'reviewerEmail': reviewerEmail,
      };

  factory EmployerReview.fromJson(Map<String, dynamic> json) {
    return EmployerReview(
      id: json['id'] as String,
      reviewerName: json['reviewerName'] as String,
      avatarAsset: json['avatarAsset'] as String?,
      dateLabel: json['dateLabel'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      reviewerEmail: json['reviewerEmail'] as String,
    );
  }
}

class Gig {
  const Gig({
    required this.id,
    required this.employerName,
    this.ownerEmail,
    required this.role,
    required this.hourlyRate,
    this.workersNeeded = 1,
    required this.distanceKm,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.isFlexibleHours,
    required this.employmentType,
    required this.isVerified,
    required this.imageAsset,
    required this.about,
    required this.requirements,
    required this.availableShifts,
    required this.ratingBreakdown,
    required this.reviews,
  });

  final String id;
  final String employerName;
  final String? ownerEmail;
  final String role;
  final int hourlyRate;
  final int workersNeeded;

  /// Fallback distance from campus in km, used when device location is unavailable.
  final double distanceKm;
  final double latitude;
  final double longitude;
  final String address;
  final double rating;
  final int reviewCount;
  final bool isFlexibleHours;
  final String employmentType;
  final bool isVerified;
  final String imageAsset;
  final String about;
  final List<String> requirements;
  final List<ShiftSlot> availableShifts;
  final RatingBreakdown ratingBreakdown;
  final List<EmployerReview> reviews;

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerName': employerName,
        'ownerEmail': ownerEmail,
        'role': role,
        'hourlyRate': hourlyRate,
        'workersNeeded': workersNeeded,
        'distanceKm': distanceKm,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'rating': rating,
        'reviewCount': reviewCount,
        'isFlexibleHours': isFlexibleHours,
        'employmentType': employmentType,
        'isVerified': isVerified,
        'imageAsset': imageAsset,
        'about': about,
        'requirements': requirements,
        'availableShifts':
            availableShifts.map((shift) => shift.toJson()).toList(),
        'ratingBreakdown': {
          'payPunctuality': ratingBreakdown.payPunctuality,
          'respectForHours': ratingBreakdown.respectForHours,
          'workEnvironment': ratingBreakdown.workEnvironment,
        },
        'reviews': reviews.map((review) => review.toJson()).toList(),
      };

  factory Gig.fromJson(Map<String, dynamic> json) {
    final breakdown = json['ratingBreakdown'] as Map<String, dynamic>;
    return Gig(
      id: json['id'] as String,
      employerName: json['employerName'] as String,
      ownerEmail: json['ownerEmail'] as String?,
      role: json['role'] as String,
      hourlyRate: json['hourlyRate'] as int,
      workersNeeded: json['workersNeeded'] as int,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      isFlexibleHours: json['isFlexibleHours'] as bool,
      employmentType: json['employmentType'] as String,
      isVerified: json['isVerified'] as bool,
      imageAsset: json['imageAsset'] as String,
      about: json['about'] as String,
      requirements: (json['requirements'] as List<dynamic>).cast<String>(),
      availableShifts: (json['availableShifts'] as List<dynamic>)
          .map((item) => ShiftSlot.fromJson(item as Map<String, dynamic>))
          .toList(),
      ratingBreakdown: RatingBreakdown(
        payPunctuality: (breakdown['payPunctuality'] as num).toDouble(),
        respectForHours: (breakdown['respectForHours'] as num).toDouble(),
        workEnvironment: (breakdown['workEnvironment'] as num).toDouble(),
      ),
      reviews: (json['reviews'] as List<dynamic>)
          .map((item) => EmployerReview.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  String get rateLabel => '\u20B1$hourlyRate/hour';

  Gig copyWith({
    String? employerName,
    String? ownerEmail,
    int? workersNeeded,
    double? rating,
    int? reviewCount,
    List<EmployerReview>? reviews,
  }) {
    return Gig(
      id: id,
      employerName: employerName ?? this.employerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      role: role,
      hourlyRate: hourlyRate,
      workersNeeded: workersNeeded ?? this.workersNeeded,
      distanceKm: distanceKm,
      latitude: latitude,
      longitude: longitude,
      address: address,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFlexibleHours: isFlexibleHours,
      employmentType: employmentType,
      isVerified: isVerified,
      imageAsset: imageAsset,
      about: about,
      requirements: requirements,
      availableShifts: availableShifts,
      ratingBreakdown: ratingBreakdown,
      reviews: reviews ?? this.reviews,
    );
  }
}
