import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftmatch/main.dart';
import 'package:shiftmatch/models/application.dart';
import 'fixtures/mock_data.dart';
import 'package:shiftmatch/screens/business_shell_screen.dart';
import 'package:shiftmatch/screens/main_shell_screen.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/utils/geo.dart';

class _NoLocationProvider extends LocationProvider {
  const _NoLocationProvider();

  @override
  Future<GeoPoint?> currentLocation() async => null;
}

AppState _seededState() => AppState(
      locationProvider: const _NoLocationProvider(),
      profile: MockData.initialProfile,
      schedule: MockData.initialSchedule,
      gigs: MockData.initialGigs,
      applications: MockData.initialApplications,
      notifications: MockData.initialNotifications,
    );

Widget _app() => ShiftMatchApp(appState: _seededState());

Future<void> _createStudent(
  WidgetTester tester, {
  String fullName = 'Christian Paul',
  String programAndSchool = 'BSIT Student • WVSU',
  String email = 'christian.new@wvsu.edu.ph',
  String password = 'new-student-pass',
}) async {
  await tester.tap(find.text('Create an Account'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Student Account'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), fullName);
  await tester.enterText(find.byType(TextFormField).at(1), programAndSchool);
  await tester.enterText(find.byType(TextFormField).at(2), email);
  await tester.enterText(find.byType(TextFormField).at(3), password);
  await tester.ensureVisible(find.text('Create Account & Continue'));
  await tester.tap(find.text('Create Account & Continue'));
  await tester.pumpAndSettle();
}

Future<void> _createBusiness(
  WidgetTester tester, {
  String businessName = 'New Business',
  String email = 'owner@example.com',
}) async {
  await tester.tap(find.text('Create an Account'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Business Owner Account'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), businessName);
  await tester.enterText(find.byType(TextFormField).at(1), email);
  await tester.enterText(find.byType(TextFormField).at(2), 'business-pass');
  await tester.tap(find.text('Create Business Account & Continue'));
  await tester.pumpAndSettle();
}

Future<void> _studentLogin(WidgetTester tester) async {
  await _createStudent(
    tester,
    fullName: 'Christian Paul',
    programAndSchool: 'BSIT Student • WVSU',
    email: 'christian.paul@wvsu.edu.ph',
    password: 'student-password',
  );
}

void main() {
  testWidgets('Business signup opens the employer dashboard', (tester) async {
    await tester.pumpWidget(_app());
    await _createBusiness(
      tester,
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
    );

    expect(find.text('Business Dashboard'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
    expect(find.text('Manage Gigs'), findsOneWidget);
  });

  testWidgets('Business dashboard metric cards navigate to their sections',
      (tester) async {
    await tester.pumpWidget(_app());
    await _createBusiness(
      tester,
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
    );

    await tester.tap(find.text('Open Gigs'));
    await tester.pumpAndSettle();
    expect(find.text('My Gigs'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Applicants'), findsNWidgets(2));
  });

  testWidgets('Business can add a description when posting a gig',
      (tester) async {
    final state = AppState(locationProvider: const _NoLocationProvider());
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createBusiness(tester);

    await tester.tap(find.text('Gigs').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post Gig'));
    await tester.pumpAndSettle();

    const description = 'Help prepare drinks and serve customers.';
    await tester.enterText(find.byType(TextField).first, 'Cafe Assistant');
    await tester.enterText(find.byType(TextField).at(2), '2');
    await tester.enterText(find.byType(TextField).at(4), description);
    await tester.tap(find.text('Post Gig').last);
    await tester.pumpAndSettle();

    expect(
      state.employerGigs
          .singleWhere((gig) => gig.role == 'Cafe Assistant')
          .about,
      description,
    );
    expect(
      state.employerGigs
          .singleWhere((gig) => gig.role == 'Cafe Assistant')
          .workersNeeded,
      2,
    );
  });

  testWidgets('Accepted applicants leave business review but stay accepted',
      (tester) async {
    final state = _seededState();
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createBusiness(
      tester,
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
    );
    await tester.tap(find.text('Applicants').last);
    await tester.pumpAndSettle();

    expect(find.text('Christian Paul'), findsOneWidget);
    expect(find.text('christian.paul@wvsu.edu.ph'), findsOneWidget);
    expect(find.text('BSIT Student • WVSU'), findsOneWidget);
    expect(find.text('+63 917 482 1034'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.text('Christian Paul'), findsNothing);
    expect(find.text('No pending applicants to review'), findsOneWidget);
    expect(
      state
          .applicationsByStatus(ApplicationStatus.accepted)
          .any((application) => application.id == 'app-1'),
      isTrue,
    );
    expect(state.isGigFilled('cafe-horizon'), isTrue);
    expect(
      state.filteredGigs.any((gig) => gig.id == 'cafe-horizon'),
      isFalse,
    );
    expect(
      state.employerGigs.any((gig) => gig.id == 'cafe-horizon'),
      isTrue,
    );
  });

  testWidgets('Rejected applicants leave the business review queue',
      (tester) async {
    final state = _seededState();
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createBusiness(
      tester,
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
    );
    await tester.tap(find.text('Applicants').last);
    await tester.pumpAndSettle();

    expect(find.text('Christian Paul'), findsOneWidget);
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    expect(find.text('No pending applicants to review'), findsOneWidget);
    expect(find.text('Christian Paul'), findsNothing);
    expect(
        state.employerApplications.single.status, ApplicationStatus.rejected);
  });

  testWidgets('Business owner can review an accepted student', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final state = _seededState();
    addTearDown(state.dispose);
    await state.createStudentAccount(
      fullName: 'Christian Paul',
      programAndSchool: 'BSIT Student • WVSU',
      email: 'christian.paul@wvsu.edu.ph',
      password: 'student-password',
    );
    await state.createBusinessAccount(
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
      password: 'business-pass',
    );
    state.updateApplicationStatus('app-1', ApplicationStatus.accepted);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await tester.tap(find.text('Business Log In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'business@cafehorizon.ph',
    );
    await tester.enterText(find.byType(TextField).at(1), 'business-pass');
    await tester.tap(find.text('Log In to Business Dashboard'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Confirm Schedule'));
    await tester.tap(find.text('Confirm Schedule'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mark Work Complete'));
    await tester.tap(find.text('Mark Work Complete'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Review Student'));
    await tester.tap(find.text('Review Student'));
    await tester.pumpAndSettle();

    expect(find.text('Review Christian Paul'), findsOneWidget);
    const feedback = 'Reliable and professional.';
    await tester.enterText(find.byType(TextField).last, feedback);
    await tester.tap(find.text('Post Student Review'));
    await tester.pumpAndSettle();

    expect(state.employerStudentReviews.single.comment, feedback);
    expect(find.text(feedback), findsOneWidget);
    expect(find.textContaining('5/5'), findsOneWidget);

    expect(
      state.signInStudent(
        email: 'christian.paul@wvsu.edu.ph',
        password: 'student-password',
      ),
      isTrue,
    );
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(
          builder: (_) => const MainShellScreen(),
        ));
    await tester.pumpAndSettle();

    expect(find.text('Employer Feedback'), findsOneWidget);
    expect(find.text(feedback), findsOneWidget);
    expect(find.text('5.0'), findsOneWidget);
  });

  testWidgets('New student signup starts with an empty application history',
      (tester) async {
    final state = AppState(locationProvider: const _NoLocationProvider());
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createStudent(
      tester,
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery.lee@wvsu.edu.ph',
      password: 'avery-pass-123',
    );

    expect(find.text('Hello, Avery!'), findsOneWidget);
    expect(state.profile.fullName, 'Avery Lee');
    expect(state.profile.email, 'avery.lee@wvsu.edu.ph');
    expect(state.applicationsByStatus(ApplicationStatus.pending), isEmpty);
    expect(state.applicationsByStatus(ApplicationStatus.accepted), isEmpty);
    expect(state.applicationsByStatus(ApplicationStatus.rejected), isEmpty);
    expect(state.applicationForGig('cafe-horizon'), isNull);
    expect(state.schedule, isEmpty);
    expect(state.profile.hiredGigsCount, 0);
    expect(state.profile.avgRating, 0);
  });

  testWidgets('Student login checks credentials and restores the right account',
      (tester) async {
    final state = AppState(locationProvider: const _NoLocationProvider());
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createStudent(
      tester,
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery.lee@wvsu.edu.ph',
      password: 'avery-pass-123',
    );

    await tester.pumpWidget(
      ShiftMatchApp(
        key: const ValueKey('fresh-welcome-route'),
        appState: state,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'avery.lee@wvsu.edu.ph',
    );
    await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
    await tester.tap(find.text('Log In to ShiftMatch'));
    await tester.pumpAndSettle();

    expect(find.text('Password is incorrect.'), findsOneWidget);
    expect(find.text('Hello, Avery!'), findsNothing);

    await tester.enterText(find.byType(TextField).at(1), 'avery-pass-123');
    await tester.tap(find.text('Log In to ShiftMatch'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Avery!'), findsOneWidget);
    expect(state.profile.email, 'avery.lee@wvsu.edu.ph');
  });

  testWidgets('Account creation lets a business owner enter their dashboard',
      (tester) async {
    final state = AppState(locationProvider: const _NoLocationProvider());
    addTearDown(state.dispose);
    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await _createBusiness(
      tester,
      businessName: 'Harbor Cafe',
      email: 'owner@harborcafe.ph',
    );

    expect(find.text('Business Dashboard'), findsOneWidget);
    expect(state.role, AppRole.employer);
    expect(state.employerName, 'Harbor Cafe');
    expect(state.employerEmail, 'owner@harborcafe.ph');
    expect(state.employerGigs, isEmpty);
  });

  testWidgets('New student can add a schedule and edit it later',
      (tester) async {
    await tester.pumpWidget(_app());
    await _createStudent(tester);
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('No schedule added yet'), findsOneWidget);
    expect(find.text('Add Schedule'), findsOneWidget);
    expect(find.text('All Clear \u2014 No Schedule Conflicts'), findsNothing);

    await tester.tap(find.text('Add Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a Day to Add'), findsOneWidget);
    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Schedule').last);
    await tester.pumpAndSettle();

    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Add another day'), findsOneWidget);
  });

  testWidgets('Welcome screen renders brand and navigates to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());

    expect(
      find.text('Flexible gig work that fits\na student\u2019s real schedule'),
      findsOneWidget,
    );
    expect(find.text('Create an Account'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);

    await _createStudent(tester);

    expect(find.text('Hello, Christian!'), findsOneWidget);
    expect(find.text('Work Smarter,\nNot Harder'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
  });

  testWidgets('Browse Gigs supports live search filtering',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await _createStudent(tester);

    await tester.tap(find.text('Gigs'));
    await tester.pumpAndSettle();

    expect(find.text('Browse Gigs'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
    expect(find.text('GreenMart Grocery'), findsNothing);
    expect(find.text('TechZone PH'), findsNothing);
    expect(find.text('StudyHub Coworking'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Cafe');
    await tester.pumpAndSettle();

    expect(find.text('Cafe Horizon'), findsOneWidget);
  });

  testWidgets('Job Details opens Employer Reviews screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _studentLogin(tester);

    await tester.ensureVisible(find.text('Cafe Horizon').first);
    await tester.tap(find.text('Cafe Horizon').first);
    await tester.pumpAndSettle();

    expect(find.text('Job Details'), findsOneWidget);
    expect(find.text('Barista / Crew'), findsOneWidget);
    expect(find.text('About the Job'), findsOneWidget);
    expect(find.text('Requirements'), findsOneWidget);
    expect(find.text('Update Shift / Re-apply'), findsOneWidget);

    await tester.tap(find.text('(0 reviews)'));
    await tester.pumpAndSettle();

    expect(find.text('Employer Reviews'), findsOneWidget);
    expect(find.text('0.0'), findsOneWidget);
    expect(find.text('No student reviews yet.'), findsOneWidget);
    expect(find.text('Maria S.'), findsNothing);
    expect(find.text('James T.'), findsNothing);
    expect(find.text('Ella D.'), findsNothing);
  });

  testWidgets('Eligible student can review a gig and the owner sees it',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final state = _seededState();
    addTearDown(state.dispose);
    await state.createStudentAccount(
      fullName: 'Avery Lee',
      programAndSchool: 'BSCS • WVSU',
      email: 'avery.lee@wvsu.edu.ph',
      password: 'avery-pass-123',
    );
    final gig = state.gigById('cafe-horizon')!;
    state.applyToGig(gig, gig.availableShifts.first);
    final application = state.applicationForGig(gig.id)!;
    await state.createBusinessAccount(
      businessName: 'Cafe Horizon',
      email: 'business@cafehorizon.ph',
      password: 'business-pass',
    );
    state.updateApplicationStatus(
      application.id,
      ApplicationStatus.accepted,
    );
    state.markApplicationScheduled(application.id);
    state.markApplicationWorkCompleted(application.id);
    state.setRole(AppRole.student);

    await tester.pumpWidget(ShiftMatchApp(appState: state));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'avery.lee@wvsu.edu.ph',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'avery-pass-123',
    );
    await tester.tap(find.text('Log In to ShiftMatch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reviews & Ratings'));
    await tester.tap(find.text('Reviews & Ratings'));
    await tester.pumpAndSettle();

    expect(find.text('No student reviews yet.'), findsOneWidget);
    await tester.tap(find.text('+ Review'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a Gig to Review'), findsOneWidget);
    expect(find.text('Barista / Crew'), findsOneWidget);
    await tester.tap(find.text('Cafe Horizon').last);
    await tester.pumpAndSettle();

    const comment = 'Flexible hours and a supportive team.';
    await tester.enterText(find.byType(TextField).last, comment);
    await tester.tap(find.text('Post Review'));
    await tester.pumpAndSettle();

    expect(state.gigById('cafe-horizon')!.reviews.single.comment, comment);
    expect(state.employerReviews.single.review.reviewerName, 'Avery L.');

    expect(
      state.signInBusiness(
        email: 'business@cafehorizon.ph',
        password: 'business-pass',
      ),
      isTrue,
    );
    state.setTab(0);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(
          builder: (_) => const BusinessShellScreen(),
        ));
    await tester.pumpAndSettle();

    expect(find.text('Student Reviews'), findsOneWidget);
    expect(find.text('Avery L.'), findsOneWidget);
    expect(find.text(comment), findsOneWidget);

    expect(
      state.signInStudent(
        email: 'avery.lee@wvsu.edu.ph',
        password: 'avery-pass-123',
      ),
      isTrue,
    );
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(
          builder: (_) => const MainShellScreen(),
        ));
    await tester.pumpAndSettle();
  });

  testWidgets('Schedule screen detects conflict and resolves via switch',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _studentLogin(tester);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Schedule & Conflict Alert'), findsOneWidget);
    expect(find.text('Your Weekly Schedule'), findsOneWidget);
    expect(find.text('Add Schedule'), findsOneWidget);
    await tester.tap(find.text('Add Schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wednesday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Schedule').last);
    await tester.pumpAndSettle();

    expect(find.text('Schedule Conflict Detected'), findsOneWidget);
    expect(find.text('View Alternative Shifts'), findsOneWidget);

    await tester.ensureVisible(find.text('View Alternative Shifts'));
    await tester.tap(find.text('View Alternative Shifts'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Switch').first);
    await tester.pumpAndSettle();

    expect(
      find.text('All Clear \u2014 No Schedule Conflicts'),
      findsOneWidget,
    );
  });

  testWidgets('My Applications tabs and Profile screen render correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _studentLogin(tester);

    await tester.tap(find.text('My\nApplications'));
    await tester.pumpAndSettle();

    expect(find.text('My Applications'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
    expect(find.text('TechZone PH'), findsNothing);

    await tester.tap(find.text('Active & history'));
    await tester.pumpAndSettle();
    expect(find.text('GreenMart Grocery'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Christian Paul'), findsOneWidget);
    expect(find.text('BSIT Student \u2022 WVSU'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
  });
}
