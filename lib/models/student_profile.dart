class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.firstName,
    required this.programAndSchool,
    required this.email,
    required this.phone,
    required this.bio,
    required this.hiredGigsCount,
    required this.avgRating,
  });

  final String fullName;
  final String firstName;
  final String programAndSchool;
  final String email;
  final String phone;
  final String bio;
  final int hiredGigsCount;
  final double avgRating;

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'firstName': firstName,
        'programAndSchool': programAndSchool,
        'email': email,
        'phone': phone,
        'bio': bio,
        'hiredGigsCount': hiredGigsCount,
        'avgRating': avgRating,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      fullName: json['fullName'] as String,
      firstName: json['firstName'] as String,
      programAndSchool: json['programAndSchool'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      bio: json['bio'] as String,
      hiredGigsCount: json['hiredGigsCount'] as int,
      avgRating: (json['avgRating'] as num).toDouble(),
    );
  }

  StudentProfile copyWith({
    String? fullName,
    String? firstName,
    String? programAndSchool,
    String? email,
    String? phone,
    String? bio,
    int? hiredGigsCount,
    double? avgRating,
  }) {
    return StudentProfile(
      fullName: fullName ?? this.fullName,
      firstName: firstName ?? this.firstName,
      programAndSchool: programAndSchool ?? this.programAndSchool,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      hiredGigsCount: hiredGigsCount ?? this.hiredGigsCount,
      avgRating: avgRating ?? this.avgRating,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timeAgo': timeAgo,
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      timeAgo: json['timeAgo'] as String,
      isRead: json['isRead'] as bool,
    );
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
    );
  }
}
