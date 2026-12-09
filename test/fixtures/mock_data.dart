import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/models/student_profile.dart';

class MockData {
  MockData._();

  static const StudentProfile initialProfile = StudentProfile(
    fullName: 'Christian Paul',
    firstName: 'Christian',
    programAndSchool: 'BSIT Student \u2022 WVSU',
    email: 'christian.paul@wvsu.edu.ph',
    phone: '+63 917 482 1034',
    bio:
        '3rd-year BS Information Technology student looking for flexible part-time shifts around morning classes.',
    hiredGigsCount: 2,
    avgRating: 0,
  );

  static const List<ScheduleEntry> initialSchedule = [
    ScheduleEntry(
      dayShort: 'Mon',
      dayFull: 'Monday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Tue',
      dayFull: 'Tuesday',
      startHour: 13,
      endHour: 17,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Wed',
      dayFull: 'Wednesday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Thu',
      dayFull: 'Thursday',
      startHour: 13,
      endHour: 17,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Fri',
      dayFull: 'Friday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Sat',
      dayFull: 'Saturday',
      startHour: 10,
      endHour: 16,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Sun',
      dayFull: 'Sunday',
      startHour: 10,
      endHour: 16,
      type: ScheduleSlotType.free,
    ),
  ];

  static const List<Gig> initialGigs = [
    Gig(
      id: 'cafe-horizon',
      employerName: 'Cafe Horizon',
      ownerEmail: 'business@cafehorizon.ph',
      role: 'Barista / Crew',
      hourlyRate: 120,
      distanceKm: 1.2,
      latitude: 10.6965,
      longitude: 122.5645,
      address: '123 Mabini St., Iloilo City',
      rating: 0,
      reviewCount: 0,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/cafe_horizon.jpg',
      about:
          'Assist in daily operations, prepare beverages, serve customers, and maintain a clean workspace.',
      requirements: [
        'At least 18 years old',
        'With or without experience',
        'Willing to work on weekends (optional)',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'ch-wed',
          dayShort: 'Wed',
          dayFull: 'Wednesday',
          startHour: 9,
          endHour: 13,
        ),
        ShiftSlot(
          id: 'ch-tue',
          dayShort: 'Tue',
          dayFull: 'Tuesday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'ch-thu',
          dayShort: 'Thu',
          dayFull: 'Thursday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'ch-sat',
          dayShort: 'Sat',
          dayFull: 'Saturday',
          startHour: 10,
          endHour: 16,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 0,
        respectForHours: 0,
        workEnvironment: 0,
      ),
      reviews: [],
    ),
    Gig(
      id: 'greenmart-grocery',
      employerName: 'GreenMart Grocery',
      role: 'Sales Associate',
      hourlyRate: 110,
      distanceKm: 1.8,
      latitude: 10.6985,
      longitude: 122.5615,
      address: '45 General Luna St., Iloilo City',
      rating: 0,
      reviewCount: 0,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/greenmart_grocery.jpg',
      about:
          'Help shoppers locate items, restock fresh produce shelves, and assist with quick checkout bagging during peak hours.',
      requirements: [
        'At least 18 years old',
        'Detail-oriented and reliable',
        'Available for afternoon or weekend shifts',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'gm-sat',
          dayShort: 'Sat',
          dayFull: 'Saturday',
          startHour: 10,
          endHour: 16,
        ),
        ShiftSlot(
          id: 'gm-sun',
          dayShort: 'Sun',
          dayFull: 'Sunday',
          startHour: 10,
          endHour: 15,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 0,
        respectForHours: 0,
        workEnvironment: 0,
      ),
      reviews: [],
    ),
  ];

  static final List<JobApplication> initialApplications = [
    JobApplication(
      id: 'app-1',
      gigId: 'cafe-horizon',
      employerName: 'Cafe Horizon',
      role: 'Barista / Crew',
      imageAsset: 'assets/images/cafe_horizon.jpg',
      appliedDateLabel: 'Apr 25, 2025',
      status: ApplicationStatus.pending,
      selectedShift: initialGigs[0].availableShifts[0],
      applicantEmail: 'christian.paul@wvsu.edu.ph',
      applicantName: 'Christian Paul',
      applicantProgramAndSchool: 'BSIT Student \u2022 WVSU',
      applicantPhone: '+63 917 482 1034',
      applicantBio:
          '3rd-year BS Information Technology student looking for flexible part-time shifts around morning classes.',
    ),
    JobApplication(
      id: 'app-2',
      gigId: 'greenmart-grocery',
      employerName: 'GreenMart Grocery',
      role: 'Sales Associate',
      imageAsset: 'assets/images/greenmart_grocery.jpg',
      appliedDateLabel: 'Apr 20, 2025',
      status: ApplicationStatus.accepted,
      selectedShift: initialGigs[1].availableShifts[0],
      applicantEmail: 'christian.paul@wvsu.edu.ph',
      applicantName: 'Christian Paul',
      applicantProgramAndSchool: 'BSIT Student \u2022 WVSU',
      applicantPhone: '+63 917 482 1034',
      applicantBio:
          '3rd-year BS Information Technology student looking for flexible part-time shifts around morning classes.',
    ),
  ];

  static const List<AppNotification> initialNotifications = [
    AppNotification(
      id: 'notif-1',
      title: 'Schedule Conflict Detected',
      body:
          'Cafe Horizon (Wed 9:00 AM \u2013 1:00 PM) overlaps with your Wednesday 8:00 AM \u2013 12:00 PM class.',
      timeAgo: '10m ago',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-2',
      title: 'Application Accepted!',
      body: 'GreenMart Grocery confirmed your Saturday Sales Associate shift.',
      timeAgo: '2d ago',
      isRead: false,
    ),
  ];
}
