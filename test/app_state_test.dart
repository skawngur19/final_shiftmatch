import 'package:flutter_test/flutter_test.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/models/student_profile.dart';
import 'package:shiftmatch/services/demo_account_store.dart';
import 'package:shiftmatch/services/local_app_store.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/utils/geo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/mock_data.dart';

class _FakeLocationProvider extends LocationProvider {
  const _FakeLocationProvider(this.point);

  final GeoPoint? point;

  @override
  Future<GeoPoint?> currentLocation() async => point;
}

Gig _makeGig({
  required String id,
  String employerName = 'Employer',
  String role = 'Crew',
  int hourlyRate = 100,
  double distanceKm = 1.0,
  double latitude = 10.7,
  double longitude = 122.56,
  String address = 'Iloilo City',
  double rating = 4.5,
  int reviewCount = 10,
  bool isFlexibleHours = true,
  bool isVerified = true,
  int workersNeeded = 1,
  List<ShiftSlot>? availableShifts,
}) {
  return Gig(
    id: id,
    employerName: employerName,
    role: role,
    hourlyRate: hourlyRate,
    workersNeeded: workersNeeded,
    distanceKm: distanceKm,
    latitude: latitude,
    longitude: longitude,
    address: address,
    rating: rating,
    reviewCount: reviewCount,
    isFlexibleHours: isFlexibleHours,
    employmentType: 'Part-time',
    isVerified: isVerified,
    imageAsset: 'assets/images/cafe_horizon.jpg',
    about: 'About $employerName',
    requirements: const ['At least 18 years old'],
    availableShifts: availableShifts ??
        const [
          ShiftSlot(
            id: 'slot-1',
            dayShort: 'Tue',
            dayFull: 'Tuesday',
            startHour: 13,
            endHour: 17,
          ),
        ],
    ratingBreakdown: const RatingBreakdown(
      payPunctuality: 4.5,
      respectForHours: 4.5,
      workEnvironment: 4.5,
    ),
    reviews: const [],
  );
}

AppState _seededState({
  LocationProvider locationProvider = const _FakeLocationProvider(null),
  StudentProfile? profile,
  List<ScheduleEntry>? schedule,
  List<Gig>? gigs,
  List<JobApplication>? applications,
  List<StudentReview>? studentReviews,
  List<AppNotification>? notifications,
  DateTime Function()? clock,
  DemoAccountStore? accountStore,
}) {
  return AppState(
    locationProvider: locationProvider,
    profile: profile ?? MockData.initialProfile,
    schedule: schedule ?? MockData.initialSchedule,
    gigs: gigs ?? MockData.initialGigs,
    applications: applications ?? MockData.initialApplications,
    studentReviews: studentReviews,
    notifications: notifications ?? MockData.initialNotifications,
    clock: clock,
    accountStore: accountStore,
  );
}

Future<void> _createCafeOwner(AppState state) async {
  await state.createBusinessAccount(
    businessName: 'Cafe Horizon',
    email: 'business@cafehorizon.ph',
    password: 'cafe-owner-pass',
  );
}

void main() {
  test('New app state has no seeded accounts or marketplace data', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );

    expect(state.gigs, isEmpty);
    expect(state.applications, isEmpty);
    expect(state.schedule, isEmpty);
    expect(state.notifications, isEmpty);
    expect(state.hasStudentAccount('christian.paul@wvsu.edu.ph'), isFalse);
    expect(state.hasBusinessAccount('business@cafehorizon.ph'), isFalse);
  });

  test('Student credentials restore the matching account', () async {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );

    expect(
      await state.createStudentAccount(
        fullName: 'Avery Lee',
        programAndSchool: 'BSCS • WVSU',
        email: 'avery@example.com',
        password: 'avery-password',
      ),
      isTrue,
    );
    expect(
      state.signInStudent(email: 'avery@example.com', password: 'wrong-pass'),
      isFalse,
    );
    expect(
      state.signInStudent(
        email: 'AVERY@example.com',
        password: 'avery-password',
      ),
      isTrue,
    );
    expect(state.profile.fullName, 'Avery Lee');
    expect(state.schedule, isEmpty);

    expect(
      state.signInStudent(
        email: 'christian.paul@wvsu.edu.ph',
        password: 'old-demo-password',
      ),
      isFalse,
    );
  });

  test('Registered student credentials survive app state recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final firstState = AppState(
      locationProvider: const _FakeLocationProvider(null),
      accountStore: DemoAccountStore(),
    );
    await firstState.restoreAccounts();

    expect(
      await firstState.createStudentAccount(
        fullName: 'Avery Lee',
        programAndSchool: 'BSCS • WVSU',
        email: 'avery@example.com',
        password: 'avery-password',
      ),
      isTrue,
    );
    expect(
      await firstState.createBusinessAccount(
        businessName: 'Harbor Cafe',
        email: 'owner@harbor.example',
        password: 'harbor-password',
      ),
      isTrue,
    );
    firstState.dispose();

    final restartedState = AppState(
      locationProvider: const _FakeLocationProvider(null),
      accountStore: DemoAccountStore(),
    );
    await restartedState.restoreAccounts();

    expect(
      restartedState.signInStudent(
        email: 'AVERY@example.com',
        password: 'avery-password',
      ),
      isTrue,
    );
    expect(restartedState.profile.fullName, 'Avery Lee');
    expect(
      restartedState.signInStudent(
        email: 'avery@example.com',
        password: 'wrong-password',
      ),
      isFalse,
    );
    expect(
      restartedState.signInBusiness(
        email: 'owner@harbor.example',
        password: 'harbor-password',
      ),
      isTrue,
    );
    expect(restartedState.employerName, 'Harbor Cafe');
    restartedState.dispose();
  });

  test('Marketplace, schedule, notifications, and reviews survive recreation',
      () async {
    SharedPreferences.setMockInitialValues({});
    final firstState = AppState(
      locationProvider: const _FakeLocationProvider(null),
      accountStore: DemoAccountStore(),
      localAppStore: LocalAppStore(),
      clock: () => DateTime(2026, 12, 8),
    );
    await firstState.restoreAccounts();
    await firstState.restoreMarketplaceData();
    await firstState.createStudentAccount(
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery@example.com',
      password: 'avery-password',
    );
    firstState.addScheduleEntry(
      const ScheduleEntry(
        dayShort: 'Mon',
        dayFull: 'Monday',
        startHour: 8,
        endHour: 12,
        type: ScheduleSlotType.classSlot,
      ),
    );
    await firstState.createBusinessAccount(
      businessName: 'Harbor Cafe',
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    final gig = _makeGig(
      id: 'harbor-gig',
      employerName: 'Harbor Cafe',
    );
    firstState.addEmployerGig(gig);
    firstState.signInStudent(
      email: 'avery@example.com',
      password: 'avery-password',
    );
    firstState.applyToGig(gig, gig.availableShifts.first);
    final application = firstState.applicationForGig(gig.id)!;

    firstState.signInBusiness(
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    firstState.updateApplicationStatus(
      application.id,
      ApplicationStatus.accepted,
    );
    expect(firstState.markApplicationScheduled(application.id), isTrue);
    expect(firstState.markApplicationWorkCompleted(application.id), isTrue);
    expect(
      firstState.postStudentReview(
        application.id,
        rating: 5,
        comment: 'Great student.',
      ),
      isTrue,
    );
    firstState.signInStudent(
      email: 'avery@example.com',
      password: 'avery-password',
    );
    expect(
      firstState.postEmployerReview(
        gig.id,
        rating: 4,
        comment: 'Supportive employer.',
      ),
      isTrue,
    );
    await firstState.flushPersistence();
    firstState.dispose();

    final restartedState = AppState(
      locationProvider: const _FakeLocationProvider(null),
      accountStore: DemoAccountStore(),
      localAppStore: LocalAppStore(),
    );
    await restartedState.restoreAccounts();
    await restartedState.restoreMarketplaceData();
    expect(
      restartedState.signInStudent(
        email: 'avery@example.com',
        password: 'avery-password',
      ),
      isTrue,
    );
    expect(restartedState.schedule.single.dayShort, 'Mon');
    expect(restartedState.notifications, hasLength(3));
    expect(
      restartedState.applicationForGig('harbor-gig')!.status,
      ApplicationStatus.reviewed,
    );
    expect(
        restartedState.receivedStudentReviews.single.comment, 'Great student.');
    expect(restartedState.gigById('harbor-gig')!.reviews.single.comment,
        'Supportive employer.');

    expect(
      restartedState.signInBusiness(
        email: 'owner@harbor.example',
        password: 'harbor-password',
      ),
      isTrue,
    );
    expect(restartedState.employerGigs.single.id, 'harbor-gig');
    expect(
        restartedState.employerStudentReviews.single.studentName, 'Avery Lee');
    restartedState.dispose();
  });

  test('Reset local data clears saved accounts and listings', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      accountStore: DemoAccountStore(),
      localAppStore: LocalAppStore(),
    );
    await state.createStudentAccount(
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery@example.com',
      password: 'avery-password',
    );
    await state.resetLocalData();

    expect(state.gigs, isEmpty);
    expect(state.hasStudentAccount('avery@example.com'), isFalse);
    expect(state.profile.email, isEmpty);
    await state.restoreAccounts();
    await state.restoreMarketplaceData();
    expect(state.gigs, isEmpty);
    expect(state.hasStudentAccount('avery@example.com'), isFalse);
    state.dispose();
  });

  test('Shift cancellation frees capacity and disputes pause reviews',
      () async {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      profile: MockData.initialProfile,
      clock: () => DateTime(2026, 12, 8),
    );
    await state.createStudentAccount(
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery@example.com',
      password: 'avery-password',
    );
    await state.createBusinessAccount(
      businessName: 'Harbor Cafe',
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    final cancelGig = _makeGig(
      id: 'cancel-gig',
      employerName: 'Harbor Cafe',
    );
    final disputeGig = _makeGig(
      id: 'dispute-gig',
      employerName: 'Harbor Cafe',
    );
    state.addEmployerGig(cancelGig);
    state.addEmployerGig(disputeGig);

    state.signInStudent(email: 'avery@example.com', password: 'avery-password');
    state.applyToGig(cancelGig, cancelGig.availableShifts.first);
    final cancelApplication = state.applicationForGig(cancelGig.id)!;
    state.signInBusiness(
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    state.updateApplicationStatus(
      cancelApplication.id,
      ApplicationStatus.accepted,
    );
    expect(state.markApplicationScheduled(cancelApplication.id), isTrue);
    state.signInStudent(email: 'avery@example.com', password: 'avery-password');
    expect(
      state.cancelApplication(cancelApplication.id, reason: 'Schedule changed'),
      isTrue,
    );
    expect(
      state.applicationForGig(cancelGig.id)!.status,
      ApplicationStatus.cancelled,
    );
    expect(state.acceptedApplicantCount(cancelGig.id), 0);

    state.applyToGig(disputeGig, disputeGig.availableShifts.first);
    final disputeApplication = state.applicationForGig(disputeGig.id)!;
    state.signInBusiness(
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    state.updateApplicationStatus(
      disputeApplication.id,
      ApplicationStatus.accepted,
    );
    state.markApplicationScheduled(disputeApplication.id);
    state.markApplicationWorkCompleted(disputeApplication.id);
    state.signInStudent(email: 'avery@example.com', password: 'avery-password');
    expect(
      state.openApplicationDispute(
        disputeApplication.id,
        reason: 'Hours differed from the agreed shift.',
      ),
      isTrue,
    );
    expect(state.canReviewGig(disputeGig.id), isFalse);

    state.signInBusiness(
      email: 'owner@harbor.example',
      password: 'harbor-password',
    );
    expect(
      state.resolveApplicationDispute(
        disputeApplication.id,
        resolution: 'Agreed to correct the logged hours.',
      ),
      isTrue,
    );
    expect(
      state.employerApplications
          .singleWhere((application) => application.id == disputeApplication.id)
          .status,
      ApplicationStatus.completed,
    );
    expect(
      state.employerApplications
          .singleWhere((application) => application.id == disputeApplication.id)
          .disputeResolution,
      'Agreed to correct the logged hours.',
    );
    state.dispose();
  });

  test('Notifications stay with their student account', () async {
    final state = _seededState();
    await state.createStudentAccount(
      fullName: 'Christian Paul',
      programAndSchool: 'BSIT Student • WVSU',
      email: 'christian.paul@wvsu.edu.ph',
      password: 'christian-password',
    );
    expect(
      await state.createStudentAccount(
        fullName: 'Eliza Cruz',
        programAndSchool: 'BSBA • WVSU',
        email: 'eliza@example.com',
        password: 'eliza-password',
      ),
      isTrue,
    );
    expect(state.notifications, isEmpty);

    await _createCafeOwner(state);
    state.updateApplicationStatus('app-1', ApplicationStatus.accepted);
    state.signInStudent(email: 'eliza@example.com', password: 'eliza-password');
    expect(state.notifications, isEmpty);

    state.signInStudent(
      email: 'christian.paul@wvsu.edu.ph',
      password: 'christian-password',
    );
    expect(state.notifications, hasLength(1));

    state.markAllNotificationsRead();
    expect(state.notifications.every((notification) => notification.isRead),
        isTrue);
    state.signInStudent(email: 'eliza@example.com', password: 'eliza-password');
    expect(state.notifications, isEmpty);
  });

  test('Business accounts only manage their own gigs', () async {
    final state = _seededState();
    final harborGig = _makeGig(
      id: 'harbor-gig',
      employerName: 'Harbor Cafe',
    );

    expect(
      await state.createBusinessAccount(
        businessName: 'Harbor Cafe',
        email: 'owner@harbor.example',
        password: 'harbor-password',
      ),
      isTrue,
    );
    state.addEmployerGig(harborGig);
    await _createCafeOwner(state);
    expect(
      state.signInBusiness(
        email: 'owner@harbor.example',
        password: 'harbor-password',
      ),
      isTrue,
    );
    expect(state.employerGigs.map((gig) => gig.id), ['harbor-gig']);
    expect(
      state.signInBusiness(
        email: 'business@cafehorizon.ph',
        password: 'cafe-owner-pass',
      ),
      isTrue,
    );
    expect(state.employerGigs.map((gig) => gig.id), ['cafe-horizon']);
  });

  test('Removing a gig also removes it from student listings', () async {
    final state = _seededState();
    await _createCafeOwner(state);
    state.removeEmployerGig('cafe-horizon');
    state.setRole(AppRole.student);

    expect(state.gigById('cafe-horizon'), isNull);
    expect(
        state.openGigs.map((gig) => gig.id), isNot(contains('cafe-horizon')));
    expect(
      state.filteredGigs.map((gig) => gig.id),
      isNot(contains('cafe-horizon')),
    );
  });

  test('Only completed applicants can receive a business review', () async {
    final state = _seededState(
      clock: () => DateTime(2026, 12, 8),
    );
    await _createCafeOwner(state);

    expect(state.canReviewStudent('app-1'), isFalse);
    state.updateApplicationStatus('app-1', ApplicationStatus.accepted);
    expect(state.canReviewStudent('app-1'), isFalse);
    expect(state.markApplicationScheduled('app-1'), isTrue);
    expect(state.markApplicationWorkCompleted('app-1'), isTrue);
    expect(state.canReviewStudent('app-1'), isTrue);
    expect(
      state.postStudentReview(
        'app-1',
        rating: 5,
        comment: 'Reliable and professional.',
      ),
      isTrue,
    );
    expect(state.canReviewStudent('app-1'), isFalse);
    expect(state.employerStudentReviews.single.studentName, 'Christian Paul');
    expect(state.receivedStudentReviews.single.comment,
        'Reliable and professional.');
    expect(state.studentAverageRating, 5);
  });

  test('Employer can accept applicants and add or remove gigs', () async {
    final state = _seededState();
    await _createCafeOwner(state);
    state.updateApplicationStatus(
      'app-1',
      ApplicationStatus.accepted,
    );
    expect(
      state.employerApplications.firstWhere((app) => app.id == 'app-1').status,
      ApplicationStatus.accepted,
    );

    final gig = state.employerGigs.first;
    state.removeEmployerGig(gig.id);
    expect(state.employerGigs, isEmpty);
    expect(state.employerApplications, isEmpty);
  });

  test('Gig remains open until its accepted worker capacity is reached',
      () async {
    final gig = _makeGig(
      id: 'capacity-gig',
      employerName: 'Cafe Horizon',
      workersNeeded: 2,
    );
    final shift = gig.availableShifts.first;
    final applications = [
      JobApplication(
        id: 'app-one',
        gigId: gig.id,
        employerName: gig.employerName,
        role: gig.role,
        imageAsset: gig.imageAsset,
        appliedDateLabel: 'Dec 1, 2026',
        status: ApplicationStatus.pending,
        selectedShift: shift,
        applicantEmail: 'student.one@example.com',
        applicantName: 'Student One',
      ),
      JobApplication(
        id: 'app-two',
        gigId: gig.id,
        employerName: gig.employerName,
        role: gig.role,
        imageAsset: gig.imageAsset,
        appliedDateLabel: 'Dec 2, 2026',
        status: ApplicationStatus.pending,
        selectedShift: shift,
        applicantEmail: 'student.two@example.com',
        applicantName: 'Student Two',
      ),
    ];
    final state = AppState(
      profile: MockData.initialProfile,
      gigs: [gig],
      applications: applications,
    );

    await state.createBusinessAccount(
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
      password: 'cafe-owner-pass',
    );
    state.updateApplicationStatus('app-one', ApplicationStatus.accepted);
    expect(state.acceptedApplicantCount(gig.id), 1);
    expect(state.isGigFilled(gig.id), isFalse);
    expect(state.filteredGigs.map((item) => item.id), contains(gig.id));

    state.updateApplicationStatus('app-two', ApplicationStatus.accepted);
    expect(state.acceptedApplicantCount(gig.id), 2);
    expect(state.isGigFilled(gig.id), isTrue);
    expect(state.filteredGigs, isEmpty);
    expect(state.employerGigs, contains(gig));
  });

  test('Pagination loads 10 per page and resets on filter toggle', () {
    final gigs = List<Gig>.generate(
      25,
      (i) => _makeGig(
        id: 'gig-$i',
        employerName: 'Employer $i',
        distanceKm: (i + 1).toDouble(),
      ),
    );
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      gigs: gigs,
      applications: const [],
    );

    expect(state.visibleGigs.length, 10);
    expect(state.hasMoreGigs, isTrue);

    state.loadMoreGigs();
    expect(state.visibleGigs.length, 20);
    expect(state.hasMoreGigs, isTrue);

    state.loadMoreGigs();
    expect(state.visibleGigs.length, 25);
    expect(state.hasMoreGigs, isFalse);

    state.toggleFlexibleHoursOnly();
    expect(state.visibleGigs.length, 10);
    expect(state.hasMoreGigs, isTrue);
  });

  test('Device location updates Nearby order and distance labels', () async {
    final gigA = _makeGig(
      id: 'gig-a',
      employerName: 'Gig A',
      distanceKm: 0.5,
      latitude: 14.6,
      longitude: 121.0,
    );
    final gigB = _makeGig(
      id: 'gig-b',
      employerName: 'Gig B',
      distanceKm: 5.0,
      latitude: 10.7,
      longitude: 122.56,
    );
    final state = AppState(
      locationProvider: const _FakeLocationProvider(GeoPoint(10.7, 122.56)),
      gigs: [gigA, gigB],
      applications: const [],
    );

    expect(state.filteredGigs.first.id, 'gig-a');

    await state.refreshLocation();

    expect(state.filteredGigs.first.id, 'gig-b');
    expect(state.distanceLabelFor(gigB), '0.0 km');
  });

  test('No gigs are shown until an employer posts one', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );

    expect(state.filteredGigs, isEmpty);
  });

  test(
      'Highest rating sorts descending, verified first, and preserves tie order',
      () {
    final g1 = _makeGig(id: 'g1', rating: 4.5, isVerified: true);
    final g2 = _makeGig(id: 'g2', rating: 4.5, isVerified: true);
    final g3 = _makeGig(id: 'g3', rating: 4.9, isVerified: true);
    final g4 = _makeGig(id: 'g4', rating: 5.0, isVerified: false);

    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      gigs: [g1, g2, g3, g4],
      applications: const [],
    );
    state.toggleHighestRatingFilter();

    expect(
      state.filteredGigs.map((g) => g.id).toList(),
      ['g3', 'g1', 'g2', 'g4'],
    );
  });

  test('Multi-token search matches across fields', () {
    final state = _seededState();
    state.setSearchQuery('cafe iloilo');

    expect(
      state.filteredGigs.map((g) => g.id).toList(),
      ['cafe-horizon'],
    );
  });

  test(
      'Conflict-free alternative shifts exclude class and application overlaps',
      () {
    final state = _seededState();

    final alternatives = state.getConflictFreeAlternativeShifts('cafe-horizon');
    expect(alternatives.map((s) => s.id).toList(), ['ch-tue', 'ch-thu']);
  });

  test('Application overlap checks only use the signed-in student history',
      () async {
    final state = _seededState();
    final greenmartShift =
        state.gigById('greenmart-grocery')!.availableShifts.first;

    await state.createStudentAccount(
      fullName: 'Christian Paul',
      programAndSchool: 'BSIT Student • WVSU',
      email: 'christian.paul@wvsu.edu.ph',
      password: 'christian-password',
    );
    await state.createStudentAccount(
      fullName: 'Eliza Cruz',
      programAndSchool: 'BSBA • WVSU',
      email: 'eliza@example.com',
      password: 'eliza-password',
    );

    expect(
      state.findApplicationOverlap(
        greenmartShift,
        excludeGigId: 'new-student-gig',
      ),
      isNull,
    );
    expect(state.conflicts, isEmpty);

    state.signInStudent(
      email: 'christian.paul@wvsu.edu.ph',
      password: 'christian-password',
    );
    expect(
      state
          .findApplicationOverlap(
            greenmartShift,
            excludeGigId: 'new-student-gig',
          )
          ?.applicantEmail,
      'christian.paul@wvsu.edu.ph',
    );
  });

  test('applyToGig preserves or resets status and re-queues rejected apps', () {
    final state = AppState(
      profile: MockData.initialProfile,
      gigs: MockData.initialGigs
          .map(
            (gig) => gig.id == 'greenmart-grocery'
                ? gig.copyWith(workersNeeded: 2)
                : gig,
          )
          .toList(),
      applications: MockData.initialApplications,
      clock: () => DateTime(2026, 12, 7),
    );

    final greenmart = state.gigById('greenmart-grocery')!;
    final sameShift = greenmart.availableShifts[0]; // gm-sat
    final otherShift = greenmart.availableShifts[1]; // gm-sun

    state.applyToGig(greenmart, sameShift);
    expect(
      state.applicationForGig('greenmart-grocery')!.status,
      ApplicationStatus.accepted,
    );

    state.applyToGig(greenmart, otherShift);
    expect(
      state.applicationForGig('greenmart-grocery')!.status,
      ApplicationStatus.pending,
    );

    final greenmartGig = MockData.initialGigs[1];
    final rejectedShift = greenmartGig.availableShifts[0];
    final rejectedApp = JobApplication(
      id: 'app-rejected',
      gigId: greenmartGig.id,
      employerName: greenmartGig.employerName,
      role: greenmartGig.role,
      imageAsset: greenmartGig.imageAsset,
      appliedDateLabel: 'Apr 1, 2025',
      status: ApplicationStatus.rejected,
      selectedShift: rejectedShift,
      applicantEmail: 'christian.paul@wvsu.edu.ph',
      applicantName: 'Christian Paul',
    );
    final stateWithRejected = AppState(
      locationProvider: const _FakeLocationProvider(null),
      profile: MockData.initialProfile,
      gigs: [greenmartGig],
      applications: [rejectedApp],
      clock: () => DateTime(2026, 12, 7),
    );
    stateWithRejected.applyToGig(
      greenmartGig,
      greenmartGig.availableShifts[1],
    );

    final updated = stateWithRejected.applications.first;
    expect(updated.gigId, greenmartGig.id);
    expect(updated.status, ApplicationStatus.pending);
    expect(updated.appliedDateLabel, 'Dec 7, 2026');
  });

  test(
      'postEmployerReview computes exact average and formats reviewer metadata',
      () async {
    final state = _seededState(
      clock: () => DateTime(2026, 12, 7),
    );
    await _createCafeOwner(state);

    expect(state.canReviewGig('cafe-horizon'), isFalse);
    state.updateApplicationStatus('app-1', ApplicationStatus.accepted);
    expect(state.canReviewGig('cafe-horizon'), isFalse);
    state.markApplicationScheduled('app-1');
    state.markApplicationWorkCompleted('app-1');
    state.setRole(AppRole.student);
    expect(state.canReviewGig('cafe-horizon'), isTrue);
    expect(
      state.postEmployerReview(
        'cafe-horizon',
        rating: 5,
        comment: 'Flexible hours and friendly staff.',
      ),
      isTrue,
    );

    final gig = state.gigById('cafe-horizon')!;
    expect(gig.rating, 5);
    expect(gig.reviewCount, 1);
    expect(state.canReviewGig('cafe-horizon'), isFalse);

    final latest = gig.reviews.first;
    expect(latest.reviewerName, 'Christian P.');
    expect(latest.avatarAsset, isNull);
    expect(latest.dateLabel, 'Dec 7, 2026');
    expect(latest.comment, 'Flexible hours and friendly staff.');
    expect(latest.reviewerEmail, 'christian.paul@wvsu.edu.ph');
  });

  test('Review options only include completed gigs without a prior review',
      () async {
    final state = _seededState();
    await _createCafeOwner(state);

    expect(state.reviewableGigs, isEmpty);
    state.updateApplicationStatus('app-1', ApplicationStatus.accepted);
    state.markApplicationScheduled('app-1');
    state.markApplicationWorkCompleted('app-1');
    state.setRole(AppRole.student);
    expect(
      state.reviewableGigs.map((gig) => gig.id),
      contains('cafe-horizon'),
    );
    expect(state.canReviewGig('cafe-horizon'), isTrue);
    expect(
      state.postEmployerReview(
        'cafe-horizon',
        rating: 5,
        comment: 'Completed shift.',
      ),
      isTrue,
    );
    expect(state.reviewableGigs, isEmpty);
    expect(state.canReviewGig('greenmart-grocery'), isFalse);
  });

  test('updateScheduleEntry ignores invalid endHour <= startHour', () {
    final state = _seededState();
    final before = state.schedule.firstWhere((e) => e.dayShort == 'Mon');

    state.updateScheduleEntry(
      dayShort: 'Mon',
      startHour: 12,
      endHour: 12,
      type: ScheduleSlotType.free,
    );
    state.updateScheduleEntry(
      dayShort: 'Mon',
      startHour: 14,
      endHour: 10,
      type: ScheduleSlotType.free,
    );

    final after = state.schedule.firstWhere((e) => e.dayShort == 'Mon');
    expect(after.startHour, before.startHour);
    expect(after.endHour, before.endHour);
    expect(after.type, before.type);
  });
}
