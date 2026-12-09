import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/models/student_profile.dart';
import 'package:shiftmatch/services/demo_account_store.dart';
import 'package:shiftmatch/services/local_app_store.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/services/password_credential.dart';
import 'package:shiftmatch/utils/date_format.dart';
import 'package:shiftmatch/utils/geo.dart';
import 'package:shiftmatch/utils/paginator.dart';

enum AppRole {
  student,
  employer,
}

class AppState extends ChangeNotifier {
  AppState({
    LocationProvider locationProvider = const DeviceLocationProvider(),
    StudentProfile? profile,
    List<ScheduleEntry>? schedule,
    List<Gig>? gigs,
    List<JobApplication>? applications,
    List<StudentReview>? studentReviews,
    List<AppNotification>? notifications,
    DateTime Function()? clock,
    DemoAccountStore? accountStore,
    LocalAppStore? localAppStore,
  })  : _locationProvider = locationProvider,
        _accountStore = accountStore,
        _localAppStore = localAppStore,
        _profile = profile ?? _emptyStudentProfile,
        _schedule = List<ScheduleEntry>.from(schedule ?? const []),
        _gigs = List<Gig>.from(gigs ?? const []),
        _applications = List<JobApplication>.from(
          applications ?? const [],
        ),
        _studentReviews = List<StudentReview>.from(studentReviews ?? const []),
        _notifications = List<AppNotification>.from(notifications ?? const []),
        _clock = clock ?? DateTime.now;

  static const int gigsPageSize = 10;
  static const StudentProfile _emptyStudentProfile = StudentProfile(
    fullName: '',
    firstName: '',
    programAndSchool: '',
    email: '',
    phone: '',
    bio: '',
    hiredGigsCount: 0,
    avgRating: 0,
  );

  final LocationProvider _locationProvider;
  final DemoAccountStore? _accountStore;
  final LocalAppStore? _localAppStore;
  final DateTime Function() _clock;
  final Paginator _gigPaginator = Paginator(pageSize: gigsPageSize);
  Future<void> _pendingPersistence = Future<void>.value();

  int _currentTabIndex = 0;
  int _nextIdentifier = 0;
  AppRole _role = AppRole.student;
  String _employerName = '';
  String _employerEmail = '';
  String _searchQuery = '';
  bool _nearbyFilter = true;
  bool _flexibleHoursOnly = false;
  bool _highestRatingFilter = false;

  GeoPoint? _userLocation;
  bool _isLocating = false;
  bool _disposed = false;
  List<Gig>? _filteredGigsCache;

  StudentProfile _profile;
  final List<ScheduleEntry> _schedule;
  final List<Gig> _gigs;
  final List<JobApplication> _applications;
  final List<StudentReview> _studentReviews;
  final List<AppNotification> _notifications;
  final Set<String> _bookmarkedGigIds = <String>{};
  final Map<String, _StudentAccount> _studentAccounts = {};
  final Map<String, _BusinessAccount> _businessAccounts = {};

  bool _conflictAlertsEnabled = true;
  bool _pushNotificationsEnabled = true;
  bool _verifiedOnlyDefault = true;
  String? _persistenceError;

  int get currentTabIndex => _currentTabIndex;
  AppRole get role => _role;
  String get employerName => _employerName;
  String get employerEmail => _employerEmail;
  String get searchQuery => _searchQuery;
  bool get nearbyFilter => _nearbyFilter;
  bool get flexibleHoursOnly => _flexibleHoursOnly;
  bool get highestRatingFilter => _highestRatingFilter;
  GeoPoint? get userLocation => _userLocation;

  StudentProfile get profile => _profile;
  List<ScheduleEntry> get schedule => List.unmodifiable(_schedule);
  List<Gig> get gigs => List.unmodifiable(_gigs);
  List<JobApplication> get applications => List.unmodifiable(
        _applications.where(
          (application) => application.applicantEmail == _profile.email,
        ),
      );
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  bool get conflictAlertsEnabled => _conflictAlertsEnabled;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get verifiedOnlyDefault => _verifiedOnlyDefault;
  String? get persistenceError => _persistenceError;

  void dismissPersistenceError() {
    if (_persistenceError == null) return;
    _persistenceError = null;
    super.notifyListeners();
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  String _newId(String prefix) =>
      '$prefix-${_clock().microsecondsSinceEpoch}-${_nextIdentifier++}';

  @override
  void notifyListeners() {
    _filteredGigsCache = null;
    super.notifyListeners();
    _queuePersistence();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> refreshLocation() async {
    if (_isLocating) return;
    _isLocating = true;
    GeoPoint? point;
    try {
      point = await _locationProvider.currentLocation();
    } finally {
      _isLocating = false;
    }
    if (_disposed) return;
    if (point != null) {
      _userLocation = point;
      notifyListeners();
    }
  }

  double distanceKmTo(Gig gig) {
    final location = _userLocation;
    if (location == null) return gig.distanceKm;
    return distanceKmBetween(
      location,
      GeoPoint(gig.latitude, gig.longitude),
    );
  }

  String distanceLabelFor(Gig gig) => formatDistanceKm(distanceKmTo(gig));

  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setRole(AppRole role) {
    _role = role;
    _currentTabIndex = 0;
    notifyListeners();
  }

  Future<void> restoreAccounts() async {
    final store = _accountStore;
    if (store == null) return;

    for (final record in await store.loadStudentAccounts()) {
      final account = _StudentAccount.fromRecord(record);
      _studentAccounts[_normalizeEmail(account.profile.email)] = account;
    }
    for (final record in await store.loadBusinessAccounts()) {
      final account = _BusinessAccount.fromRecord(record);
      _businessAccounts[_normalizeEmail(account.email)] = account;
    }
  }

  Future<void> restoreMarketplaceData() async {
    final store = _localAppStore;
    if (store == null) return;
    final snapshot = await store.loadSnapshot();
    if (snapshot == null) return;
    final gigs = snapshot['gigs'] as List<dynamic>;
    final applications = snapshot['applications'] as List<dynamic>;
    final studentReviews = snapshot['studentReviews'] as List<dynamic>;
    _gigs
      ..clear()
      ..addAll(
        gigs.map((item) => Gig.fromJson(item as Map<String, dynamic>)),
      );
    _applications
      ..clear()
      ..addAll(
        applications.map(
          (item) => JobApplication.fromJson(item as Map<String, dynamic>),
        ),
      );
    _studentReviews
      ..clear()
      ..addAll(
        studentReviews.map(
          (item) => StudentReview.fromJson(item as Map<String, dynamic>),
        ),
      );
    _bookmarkedGigIds
      ..clear()
      ..addAll((snapshot['bookmarkedGigIds'] as List<dynamic>? ?? const [])
          .cast<String>());
  }

  Future<void> flushPersistence() => _pendingPersistence;

  Future<void> resetLocalData() async {
    await _localAppStore?.clear();
    await _accountStore?.clear();
    _studentAccounts.clear();
    _businessAccounts.clear();
    _gigs.clear();
    _applications.clear();
    _studentReviews.clear();
    _schedule.clear();
    _notifications.clear();
    _bookmarkedGigIds.clear();
    _profile = _emptyStudentProfile;
    _employerName = '';
    _employerEmail = '';
    _role = AppRole.student;
    _currentTabIndex = 0;
    notifyListeners();
    await flushPersistence();
  }

  void _queuePersistence() {
    final accountStore = _accountStore;
    final localStore = _localAppStore;
    if (accountStore == null && localStore == null) return;

    final studentRecords = _studentAccounts.values
        .where((account) => account.credential != null)
        .map((account) => account.toRecord())
        .toList();
    final businessRecords = _businessAccounts.values
        .where((account) => account.credential != null)
        .map((account) => account.toRecord())
        .toList();
    final snapshot = {
      'version': 1,
      'gigs': _gigs.map((gig) => gig.toJson()).toList(),
      'applications':
          _applications.map((application) => application.toJson()).toList(),
      'studentReviews':
          _studentReviews.map((review) => review.toJson()).toList(),
      'bookmarkedGigIds': _bookmarkedGigIds.toList(),
    };

    _pendingPersistence = _pendingPersistence.then((_) async {
      try {
        await localStore?.saveSnapshot(snapshot);
        await accountStore?.saveStudentAccounts(studentRecords);
        await accountStore?.saveBusinessAccounts(businessRecords);
        if (_persistenceError != null && !_disposed) {
          _persistenceError = null;
          super.notifyListeners();
        }
      } on Exception catch (error) {
        _reportPersistenceError(error);
      } on StateError catch (error) {
        _reportPersistenceError(error);
      }
    });
    unawaited(_pendingPersistence);
  }

  void _reportPersistenceError(Object error) {
    _persistenceError = error.toString();
    if (!_disposed) super.notifyListeners();
  }

  Future<bool> createStudentAccount({
    required String fullName,
    required String programAndSchool,
    required String email,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedProgram = programAndSchool.trim();
    final trimmedEmail = email.trim();
    final key = _normalizeEmail(trimmedEmail);
    if (trimmedName.isEmpty ||
        trimmedProgram.isEmpty ||
        !_isValidEmail(trimmedEmail) ||
        password.length < 8 ||
        _studentAccounts.containsKey(key)) {
      return false;
    }

    _saveActiveStudent();
    final nameParts =
        trimmedName.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    final profile = _profile.copyWith(
      fullName: trimmedName,
      firstName: nameParts.first,
      programAndSchool: trimmedProgram,
      email: trimmedEmail,
      phone: '',
      bio: '',
      hiredGigsCount: 0,
      avgRating: 0,
    );
    final account = _StudentAccount(
      profile: profile,
      credential: PasswordCredential.create(password),
      schedule: [],
      notifications: [],
    );
    _studentAccounts[key] = account;
    try {
      await _persistStudentAccounts();
    } on Object {
      _studentAccounts.remove(key);
      rethrow;
    }
    _profile = profile;
    _schedule.clear();
    _notifications.clear();
    _role = AppRole.student;
    _currentTabIndex = 0;
    notifyListeners();
    return true;
  }

  bool signInStudent({required String email, required String password}) {
    final account = _studentAccounts[_normalizeEmail(email.trim())];
    if (account == null || !account.matches(password)) return false;
    _saveActiveStudent();
    _profile = account.profile;
    _schedule
      ..clear()
      ..addAll(account.schedule);
    _notifications
      ..clear()
      ..addAll(account.notifications);
    _role = AppRole.student;
    _currentTabIndex = 0;
    notifyListeners();
    return true;
  }

  bool hasStudentAccount(String email) =>
      _studentAccounts.containsKey(_normalizeEmail(email));

  Future<bool> createBusinessAccount({
    required String businessName,
    required String email,
    required String password,
  }) async {
    final trimmedName = businessName.trim();
    final trimmedEmail = email.trim();
    final key = _normalizeEmail(trimmedEmail);
    if (trimmedName.isEmpty ||
        !_isValidEmail(trimmedEmail) ||
        password.length < 8 ||
        _businessAccounts.containsKey(key)) {
      return false;
    }
    final account = _BusinessAccount(
      name: trimmedName,
      email: trimmedEmail,
      credential: PasswordCredential.create(password),
    );
    _businessAccounts[key] = account;
    try {
      await _persistBusinessAccounts();
    } on Object {
      _businessAccounts.remove(key);
      rethrow;
    }
    _activateBusinessAccount(account);
    return true;
  }

  bool signInBusiness({required String email, required String password}) {
    final account = _businessAccounts[_normalizeEmail(email.trim())];
    if (account == null || !account.matches(password)) return false;
    _activateBusinessAccount(account);
    return true;
  }

  bool hasBusinessAccount(String email) =>
      _businessAccounts.containsKey(_normalizeEmail(email));

  void _activateBusinessAccount(_BusinessAccount account) {
    _employerName = account.name;
    _employerEmail = account.email;
    _role = AppRole.employer;
    _currentTabIndex = 0;
    notifyListeners();
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static bool _isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  Future<void> _persistStudentAccounts() async {
    final store = _accountStore;
    if (store == null) return;
    final records = _studentAccounts.values
        .where((account) => account.credential != null)
        .map((account) => account.toRecord())
        .toList();
    await store.saveStudentAccounts(records);
  }

  Future<void> _persistBusinessAccounts() async {
    final store = _accountStore;
    if (store == null) return;
    final records = _businessAccounts.values
        .where((account) => account.credential != null)
        .map((account) => account.toRecord())
        .toList();
    await store.saveBusinessAccounts(records);
  }

  void _saveActiveStudent() {
    final account = _studentAccounts[_normalizeEmail(_profile.email)];
    if (account == null) return;
    account.profile = _profile;
    account.schedule = List<ScheduleEntry>.from(_schedule);
    account.notifications = List<AppNotification>.from(_notifications);
  }

  void setEmployerName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || _employerName == trimmed) return;
    final account = _businessAccounts[_normalizeEmail(_employerEmail)];
    if (account != null) account.name = trimmed;
    final ownedGigIds = _gigs.where(_ownsGig).map((gig) => gig.id).toSet();
    _employerName = trimmed;
    for (var i = 0; i < _gigs.length; i++) {
      if (ownedGigIds.contains(_gigs[i].id)) {
        _gigs[i] = _gigs[i].copyWith(employerName: trimmed);
      }
    }
    for (var i = 0; i < _applications.length; i++) {
      if (ownedGigIds.contains(_applications[i].gigId)) {
        _applications[i] = _applications[i].copyWith(
          employerName: trimmed,
        );
      }
    }
    notifyListeners();
  }

  List<Gig> get employerGigs => List<Gig>.unmodifiable(
        _gigs.where(_ownsGig),
      );

  bool _ownsGig(Gig gig) {
    final ownerEmail = gig.ownerEmail;
    if (ownerEmail != null) {
      return _normalizeEmail(ownerEmail) == _normalizeEmail(_employerEmail);
    }
    return gig.employerName == _employerName;
  }

  List<Gig> get openGigs =>
      List<Gig>.unmodifiable(_gigs.where((gig) => !isGigFilled(gig.id)));

  List<Gig> get openEmployerGigs => List<Gig>.unmodifiable(
        employerGigs.where((gig) => !isGigFilled(gig.id)),
      );

  int acceptedApplicantCount(String gigId) => _applications
      .where(
        (application) =>
            application.gigId == gigId && _holdsWorkerSlot(application.status),
      )
      .length;

  bool _holdsWorkerSlot(ApplicationStatus status) => switch (status) {
        ApplicationStatus.accepted ||
        ApplicationStatus.scheduled ||
        ApplicationStatus.completed ||
        ApplicationStatus.reviewed ||
        ApplicationStatus.disputed =>
          true,
        ApplicationStatus.pending ||
        ApplicationStatus.cancelled ||
        ApplicationStatus.rejected =>
          false,
      };

  bool isGigFilled(String gigId) {
    final gig = gigById(gigId);
    return gig != null && acceptedApplicantCount(gigId) >= gig.workersNeeded;
  }

  List<JobApplication> get employerApplications {
    final gigIds = employerGigs.map((gig) => gig.id).toSet();
    return List<JobApplication>.unmodifiable(
      _applications.where((application) => gigIds.contains(application.gigId)),
    );
  }

  List<({Gig gig, EmployerReview review})> get employerReviews {
    final result = <({Gig gig, EmployerReview review})>[];
    for (final gig in employerGigs) {
      for (final review in gig.reviews) {
        result.add((gig: gig, review: review));
      }
    }
    return List.unmodifiable(result);
  }

  List<StudentReview> get employerStudentReviews => List.unmodifiable(
        _studentReviews.where(
          (review) =>
              _normalizeEmail(review.businessEmail) ==
              _normalizeEmail(_employerEmail),
        ),
      );

  List<StudentReview> get receivedStudentReviews => List.unmodifiable(
        _studentReviews.where(
          (review) =>
              _normalizeEmail(review.studentEmail) ==
              _normalizeEmail(_profile.email),
        ),
      );

  double get studentAverageRating {
    final reviews = receivedStudentReviews;
    if (reviews.isEmpty) return _profile.avgRating;
    return reviews.fold<int>(0, (total, review) => total + review.rating) /
        reviews.length;
  }

  StudentReview? studentReviewForApplication(String applicationId) {
    for (final review in _studentReviews) {
      if (review.applicationId == applicationId &&
          _normalizeEmail(review.businessEmail) ==
              _normalizeEmail(_employerEmail)) {
        return review;
      }
    }
    return null;
  }

  List<Gig> get reviewableGigs =>
      List<Gig>.unmodifiable(_gigs.where((gig) => canReviewGig(gig.id)));

  bool canReviewGig(String gigId) {
    final application = applicationForGig(gigId);
    final gig = gigById(gigId);
    if (_role != AppRole.student ||
        (application?.status != ApplicationStatus.completed &&
            application?.status != ApplicationStatus.reviewed) ||
        gig == null) {
      return false;
    }
    return !gig.reviews.any((review) => review.reviewerEmail == _profile.email);
  }

  void updateApplicationStatus(
    String applicationId,
    ApplicationStatus status,
  ) {
    final index = _applications
        .indexWhere((application) => application.id == applicationId);
    if (index == -1) return;
    final application = _applications[index];
    final gig = gigById(application.gigId);
    if (_role != AppRole.employer ||
        application.status != ApplicationStatus.pending ||
        (status != ApplicationStatus.accepted &&
            status != ApplicationStatus.rejected) ||
        gig == null ||
        !_ownsGig(gig) ||
        (status == ApplicationStatus.accepted &&
            acceptedApplicantCount(gig.id) >= gig.workersNeeded)) {
      return;
    }
    _applications[index] = _applications[index].copyWith(status: status);
    _notifyStudent(
      _applications[index],
      status == ApplicationStatus.accepted
          ? 'Application accepted'
          : 'Application update',
      status == ApplicationStatus.accepted
          ? '$_employerName accepted your $application.role application.'
          : '$_employerName declined your $application.role application.',
    );
    notifyListeners();
  }

  bool markApplicationScheduled(String applicationId) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1) return false;
    final application = _applications[index];
    final gig = gigById(application.gigId);
    if (_role != AppRole.employer ||
        application.status != ApplicationStatus.accepted ||
        gig == null ||
        !_ownsGig(gig)) {
      return false;
    }
    _applications[index] = application.copyWith(
      status: ApplicationStatus.scheduled,
      scheduledAt: _clock(),
    );
    _notifyStudent(
      application,
      'Shift scheduled',
      '$_employerName confirmed your $application.role shift.',
    );
    notifyListeners();
    return true;
  }

  bool markApplicationWorkCompleted(String applicationId) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1 ||
        _applications[index].status != ApplicationStatus.scheduled) {
      return false;
    }
    final application = _applications[index];
    final gig = gigById(application.gigId);
    if (_role != AppRole.employer || gig == null || !_ownsGig(gig)) {
      return false;
    }
    _applications[index] = application.copyWith(
      status: ApplicationStatus.completed,
      completedAt: _clock(),
    );
    _notifyStudent(
      application,
      'Shift completed',
      '$application.role at $_employerName was marked complete. You can now review each other.',
    );
    notifyListeners();
    return true;
  }

  bool _isCurrentParticipant(JobApplication application) {
    final gig = gigById(application.gigId);
    final isEmployer = gig != null && _ownsGig(gig);
    final isApplicant = _normalizeEmail(application.applicantEmail) ==
        _normalizeEmail(_profile.email);
    return (isEmployer && _role == AppRole.employer) ||
        (isApplicant && _role == AppRole.student);
  }

  bool canCancelApplication(String applicationId) {
    final application = _applicationById(applicationId);
    return application != null &&
        _isCurrentParticipant(application) &&
        (application.status == ApplicationStatus.accepted ||
            application.status == ApplicationStatus.scheduled);
  }

  JobApplication? _applicationById(String applicationId) {
    for (final application in _applications) {
      if (application.id == applicationId) return application;
    }
    return null;
  }

  bool cancelApplication(String applicationId, {required String reason}) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1 ||
        reason.trim().isEmpty ||
        !canCancelApplication(applicationId)) {
      return false;
    }
    final application = _applications[index];
    final actorEmail =
        _role == AppRole.employer ? _employerEmail : _profile.email;
    _applications[index] = application.copyWith(
      status: ApplicationStatus.cancelled,
      cancelReason: reason.trim(),
      cancelledByEmail: actorEmail,
      cancelledAt: _clock(),
    );
    _notifyStudent(
      application,
      'Shift cancelled',
      'The ${application.role} shift was cancelled. Reason: ${reason.trim()}',
    );
    notifyListeners();
    return true;
  }

  bool openApplicationDispute(
    String applicationId, {
    required String reason,
  }) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1 ||
        reason.trim().isEmpty ||
        !canOpenApplicationDispute(applicationId)) {
      return false;
    }
    final application = _applications[index];
    final actorEmail =
        _role == AppRole.employer ? _employerEmail : _profile.email;
    _applications[index] = application.copyWith(
      status: ApplicationStatus.disputed,
      disputeReason: reason.trim(),
      disputedByEmail: actorEmail,
      disputeOpenedAt: _clock(),
    );
    _notifyStudent(
      application,
      'Shift dispute opened',
      'A dispute was opened for ${application.role}. Reviews are paused until it is resolved.',
    );
    notifyListeners();
    return true;
  }

  bool canOpenApplicationDispute(String applicationId) {
    final application = _applicationById(applicationId);
    if (application == null ||
        !_isCurrentParticipant(application) ||
        application.status != ApplicationStatus.completed ||
        application.disputeResolvedAt != null) {
      return false;
    }
    final gig = gigById(application.gigId);
    return !_studentReviews
            .any((review) => review.applicationId == applicationId) &&
        !(gig?.reviews.any(
              (review) => review.reviewerEmail == application.applicantEmail,
            ) ??
            false);
  }

  bool canResolveApplicationDispute(String applicationId) {
    final application = _applicationById(applicationId);
    if (application == null ||
        !_isCurrentParticipant(application) ||
        application.status != ApplicationStatus.disputed) {
      return false;
    }
    final currentEmail =
        _role == AppRole.employer ? _employerEmail : _profile.email;
    return _normalizeEmail(currentEmail) !=
        _normalizeEmail(application.disputedByEmail ?? '');
  }

  bool resolveApplicationDispute(
    String applicationId, {
    required String resolution,
  }) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1 ||
        resolution.trim().isEmpty ||
        !canResolveApplicationDispute(applicationId)) {
      return false;
    }
    final application = _applications[index];
    _applications[index] = application.copyWith(
      status: ApplicationStatus.completed,
      disputeResolution: resolution.trim(),
      disputeResolvedAt: _clock(),
    );
    _notifyStudent(
      application,
      'Shift dispute resolved',
      'The dispute for ${application.role} was resolved. Reviews are available again.',
    );
    notifyListeners();
    return true;
  }

  void _notifyStudent(
    JobApplication application,
    String title,
    String body,
  ) {
    final account =
        _studentAccounts[_normalizeEmail(application.applicantEmail)];
    if (account == null) return;
    final notification = AppNotification(
      id: _newId('notification'),
      title: title,
      body: body,
      timeAgo: 'Just now',
      isRead: false,
    );
    account.notifications = [notification, ...account.notifications];
    if (_normalizeEmail(_profile.email) ==
        _normalizeEmail(application.applicantEmail)) {
      _notifications
        ..clear()
        ..addAll(account.notifications);
    }
  }

  bool canReviewStudent(String applicationId) {
    JobApplication? application;
    for (final entry in _applications) {
      if (entry.id == applicationId) {
        application = entry;
        break;
      }
    }
    if (_role != AppRole.employer ||
        application == null ||
        (application.status != ApplicationStatus.completed &&
            application.status != ApplicationStatus.reviewed) ||
        studentReviewForApplication(applicationId) != null) {
      return false;
    }
    final gig = gigById(application.gigId);
    return gig != null && _ownsGig(gig);
  }

  bool postStudentReview(
    String applicationId, {
    required int rating,
    required String comment,
  }) {
    if (!canReviewStudent(applicationId)) return false;
    final application =
        _applications.firstWhere((entry) => entry.id == applicationId);
    final now = _clock();
    _studentReviews.insert(
      0,
      StudentReview(
        id: _newId('student-review'),
        applicationId: application.id,
        gigId: application.gigId,
        studentEmail: application.applicantEmail,
        studentName: application.applicantName,
        role: application.role,
        businessEmail: _employerEmail,
        businessName: _employerName,
        dateLabel: formatDateLabel(now),
        rating: rating.clamp(1, 5),
        comment: comment.trim(),
      ),
    );
    _updateReviewedStatus(application.id);
    notifyListeners();
    return true;
  }

  void _updateReviewedStatus(String applicationId) {
    final index = _applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index == -1) return;
    final application = _applications[index];
    final gig = gigById(application.gigId);
    final studentReviewExists =
        _studentReviews.any((review) => review.applicationId == applicationId);
    final employerReviewExists = gig?.reviews.any(
          (review) => review.reviewerEmail == application.applicantEmail,
        ) ??
        false;
    if (studentReviewExists &&
        employerReviewExists &&
        (application.status == ApplicationStatus.completed ||
            application.status == ApplicationStatus.reviewed)) {
      _applications[index] =
          application.copyWith(status: ApplicationStatus.reviewed);
    }
  }

  void addEmployerGig(Gig gig) {
    _gigs.insert(
      0,
      gig.ownerEmail == null ? gig.copyWith(ownerEmail: _employerEmail) : gig,
    );
    _gigPaginator.reset();
    notifyListeners();
  }

  void removeEmployerGig(String gigId) {
    final ownedGigIds = _gigs
        .where((gig) => gig.id == gigId && _ownsGig(gig))
        .map((gig) => gig.id)
        .toSet();
    if (ownedGigIds.isEmpty) return;
    _gigs.removeWhere((gig) => ownedGigIds.contains(gig.id));
    _applications
        .removeWhere((application) => ownedGigIds.contains(application.gigId));
    _gigPaginator.reset();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleNearbyFilter() {
    _nearbyFilter = !_nearbyFilter;
    if (_nearbyFilter) {
      _highestRatingFilter = false;
      if (_userLocation == null) {
        unawaited(refreshLocation());
      }
    }
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleFlexibleHoursOnly() {
    _flexibleHoursOnly = !_flexibleHoursOnly;
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleHighestRatingFilter() {
    _highestRatingFilter = !_highestRatingFilter;
    if (_highestRatingFilter) {
      _nearbyFilter = false;
    }
    _gigPaginator.reset();
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _nearbyFilter = true;
    _flexibleHoursOnly = false;
    _highestRatingFilter = false;
    _gigPaginator.reset();
    notifyListeners();
  }

  List<Gig> get filteredGigs =>
      _filteredGigsCache ??= List.unmodifiable(_computeFilteredGigs());

  List<Gig> get visibleGigs =>
      List.unmodifiable(_gigPaginator.page(filteredGigs));

  bool get hasMoreGigs => _gigPaginator.hasMore(filteredGigs.length);

  void loadMoreGigs() {
    if (_gigPaginator.loadMore(filteredGigs.length)) {
      notifyListeners();
    }
  }

  List<Gig> _computeFilteredGigs() {
    final tokens = _searchQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final results = _gigs.where((gig) {
      if (isGigFilled(gig.id)) return false;
      if (_flexibleHoursOnly && !gig.isFlexibleHours) return false;
      if (tokens.isEmpty) return true;
      final employer = gig.employerName.toLowerCase();
      final role = gig.role.toLowerCase();
      final address = gig.address.toLowerCase();
      return tokens.every(
        (token) =>
            employer.contains(token) ||
            role.contains(token) ||
            address.contains(token),
      );
    }).toList();

    final originalIndex = <String, int>{};
    final distances = <String, double>{};
    for (var i = 0; i < results.length; i++) {
      final gig = results[i];
      originalIndex[gig.id] = i;
      distances[gig.id] = distanceKmTo(gig);
    }

    results.sort((a, b) {
      if (_verifiedOnlyDefault && a.isVerified != b.isVerified) {
        return a.isVerified ? -1 : 1;
      }
      if (_highestRatingFilter) {
        final ratingCmp = b.rating.compareTo(a.rating);
        if (ratingCmp != 0) return ratingCmp;
      } else if (_nearbyFilter) {
        final distCmp = distances[a.id]!.compareTo(distances[b.id]!);
        if (distCmp != 0) return distCmp;
      }
      return originalIndex[a.id]!.compareTo(originalIndex[b.id]!);
    });

    return results;
  }

  Gig? gigById(String id) {
    for (final gig in _gigs) {
      if (gig.id == id) return gig;
    }
    return null;
  }

  bool isBookmarked(String gigId) => _bookmarkedGigIds.contains(gigId);

  void toggleBookmark(String gigId) {
    if (_bookmarkedGigIds.contains(gigId)) {
      _bookmarkedGigIds.remove(gigId);
    } else {
      _bookmarkedGigIds.add(gigId);
    }
    notifyListeners();
  }

  JobApplication? applicationForGig(String gigId) {
    for (final app in _applications) {
      if (app.gigId == gigId && app.applicantEmail == _profile.email) {
        return app;
      }
    }
    return null;
  }

  List<JobApplication> applicationsByStatus(ApplicationStatus status) {
    return _applications
        .where(
          (application) =>
              (status == ApplicationStatus.accepted
                  ? _isActiveApplicationHistory(application.status)
                  : application.status == status) &&
              application.applicantEmail == _profile.email,
        )
        .toList();
  }

  bool _isActiveApplicationHistory(ApplicationStatus status) =>
      switch (status) {
        ApplicationStatus.accepted ||
        ApplicationStatus.scheduled ||
        ApplicationStatus.completed ||
        ApplicationStatus.reviewed ||
        ApplicationStatus.cancelled ||
        ApplicationStatus.disputed =>
          true,
        ApplicationStatus.pending || ApplicationStatus.rejected => false,
      };

  ScheduleEntry? findConflictForShift(ShiftSlot shift) {
    for (final entry in _schedule) {
      if (entry.type == ScheduleSlotType.classSlot &&
          entry.dayShort == shift.dayShort &&
          hoursOverlap(
            shift.startHour,
            shift.endHour,
            entry.startHour,
            entry.endHour,
          )) {
        return entry;
      }
    }
    return null;
  }

  JobApplication? findApplicationOverlap(
    ShiftSlot shift, {
    required String excludeGigId,
  }) {
    for (final app in _applications) {
      if (app.applicantEmail != _profile.email) continue;
      if (app.status == ApplicationStatus.rejected ||
          app.status == ApplicationStatus.cancelled) {
        continue;
      }
      if (app.gigId == excludeGigId) continue;
      if (app.selectedShift.dayShort == shift.dayShort &&
          hoursOverlap(
            shift.startHour,
            shift.endHour,
            app.selectedShift.startHour,
            app.selectedShift.endHour,
          )) {
        return app;
      }
    }
    return null;
  }

  List<ScheduleConflict> get conflicts {
    if (!_conflictAlertsEnabled) return const [];
    final list = <ScheduleConflict>[];
    for (final app in _applications) {
      if (app.applicantEmail != _profile.email) continue;
      if (app.status == ApplicationStatus.rejected ||
          app.status == ApplicationStatus.cancelled) {
        continue;
      }
      final classOverlap = findConflictForShift(app.selectedShift);
      if (classOverlap != null) {
        list.add(
          ScheduleConflict(
            applicationId: app.id,
            gigId: app.gigId,
            gigName: app.employerName,
            role: app.role,
            dayFull: classOverlap.dayFull,
            classTimeRange: classOverlap.timeRange,
            shiftTimeRange: app.selectedShift.timeRange,
            conflictingShift: app.selectedShift,
          ),
        );
      }
    }
    return list;
  }

  List<ShiftSlot> getConflictFreeAlternativeShifts(String gigId) {
    final gig = gigById(gigId);
    if (gig == null) return const [];
    return gig.availableShifts
        .where(
          (shift) =>
              findConflictForShift(shift) == null &&
              findApplicationOverlap(shift, excludeGigId: gigId) == null,
        )
        .toList();
  }

  void switchApplicationShift(String applicationId, ShiftSlot newShift) {
    final index = _applications.indexWhere((a) => a.id == applicationId);
    if (index == -1 ||
        _applications[index].status != ApplicationStatus.pending ||
        _role != AppRole.student) {
      return;
    }
    if (_applications[index].selectedShift.id == newShift.id) return;
    _applications[index] = _applications[index].copyWith(
      selectedShift: newShift,
      status: ApplicationStatus.pending,
    );
    notifyListeners();
  }

  void applyToGig(Gig gig, ShiftSlot shift) {
    if (_role != AppRole.student ||
        _profile.email.isEmpty ||
        isGigFilled(gig.id)) {
      return;
    }
    final existingIndex = _applications.indexWhere(
      (application) =>
          application.gigId == gig.id &&
          application.applicantEmail == _profile.email,
    );
    if (existingIndex == -1) {
      final now = _clock();
      _applications.insert(
        0,
        JobApplication(
          id: _newId('app'),
          gigId: gig.id,
          employerName: gig.employerName,
          role: gig.role,
          imageAsset: gig.imageAsset,
          appliedDateLabel: formatDateLabel(now),
          status: ApplicationStatus.pending,
          selectedShift: shift,
          applicantEmail: _profile.email,
          applicantName: _profile.fullName,
          applicantProgramAndSchool: _profile.programAndSchool,
          applicantPhone: _profile.phone,
          applicantBio: _profile.bio,
        ),
      );
    } else if (_applications[existingIndex].status ==
        ApplicationStatus.rejected) {
      final existing = _applications.removeAt(existingIndex);
      _applications.insert(
        0,
        existing.copyWith(
          selectedShift: shift,
          status: ApplicationStatus.pending,
          appliedDateLabel: formatDateLabel(_clock()),
          applicantEmail: _profile.email,
          applicantName: _profile.fullName,
          applicantProgramAndSchool: _profile.programAndSchool,
          applicantPhone: _profile.phone,
          applicantBio: _profile.bio,
        ),
      );
    } else if (_applications[existingIndex].selectedShift.id == shift.id) {
      return;
    } else {
      _applications[existingIndex] = _applications[existingIndex].copyWith(
        selectedShift: shift,
        status: ApplicationStatus.pending,
        applicantName: _profile.fullName,
        applicantEmail: _profile.email,
        applicantProgramAndSchool: _profile.programAndSchool,
        applicantPhone: _profile.phone,
        applicantBio: _profile.bio,
      );
    }
    notifyListeners();
  }

  void withdrawApplication(String applicationId) {
    _applications.removeWhere(
      (application) =>
          application.id == applicationId &&
          application.applicantEmail == _profile.email &&
          application.status == ApplicationStatus.pending,
    );
    notifyListeners();
  }

  void updateScheduleEntry({
    required String dayShort,
    required int startHour,
    required int endHour,
    required ScheduleSlotType type,
  }) {
    if (endHour <= startHour) return;
    final index = _schedule.indexWhere((e) => e.dayShort == dayShort);
    if (index == -1) return;
    _schedule[index] = _schedule[index].copyWith(
      startHour: startHour,
      endHour: endHour,
      type: type,
    );
    _saveActiveStudent();
    notifyListeners();
  }

  void addScheduleEntry(ScheduleEntry entry) {
    if (entry.endHour <= entry.startHour ||
        _schedule.any((existing) => existing.dayShort == entry.dayShort)) {
      return;
    }
    _schedule.add(entry);
    _saveActiveStudent();
    notifyListeners();
  }

  void _addEmployerReview(String gigId, EmployerReview review) {
    final index = _gigs.indexWhere((g) => g.id == gigId);
    if (index == -1) return;
    final current = _gigs[index];
    final updatedReviews = [review, ...current.reviews];
    final newCount = updatedReviews.length;
    final newAvg =
        updatedReviews.fold<int>(0, (total, item) => total + item.rating) /
            newCount;
    _gigs[index] = current.copyWith(
      reviews: updatedReviews,
      reviewCount: newCount,
      rating: newAvg,
    );
    notifyListeners();
  }

  bool postEmployerReview(
    String gigId, {
    required int rating,
    required String comment,
  }) {
    if (!canReviewGig(gigId)) return false;
    final now = _clock();
    final parts = _profile.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final reviewerName = parts.length >= 2
        ? '${parts.first} ${parts.last[0].toUpperCase()}.'
        : (parts.isNotEmpty ? parts.first : _profile.firstName);

    _addEmployerReview(
      gigId,
      EmployerReview(
        id: _newId('review'),
        reviewerName: reviewerName,
        avatarAsset: null,
        dateLabel: formatDateLabel(now),
        rating: rating.clamp(1, 5),
        comment: comment.trim(),
        reviewerEmail: _profile.email,
      ),
    );
    final application = applicationForGig(gigId);
    if (application != null) _updateReviewedStatus(application.id);
    notifyListeners();
    return true;
  }

  void updateProfile({
    required String fullName,
    required String programAndSchool,
    required String email,
    required String phone,
    required String bio,
  }) {
    final trimmedName = fullName.trim();
    final nameParts =
        trimmedName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final firstName = nameParts.isEmpty ? _profile.firstName : nameParts.first;
    final trimmedProgram = programAndSchool.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final updatedEmail = trimmedEmail.isEmpty ? _profile.email : trimmedEmail;
    final oldEmail = _profile.email;

    if (updatedEmail != _profile.email) {
      for (var i = 0; i < _applications.length; i++) {
        if (_applications[i].applicantEmail == _profile.email) {
          _applications[i] = _applications[i].copyWith(
            applicantEmail: updatedEmail,
          );
        }
      }
    }

    _profile = _profile.copyWith(
      fullName: trimmedName.isEmpty ? _profile.fullName : trimmedName,
      firstName: firstName,
      programAndSchool:
          trimmedProgram.isEmpty ? _profile.programAndSchool : trimmedProgram,
      email: updatedEmail,
      phone: trimmedPhone.isEmpty ? _profile.phone : trimmedPhone,
      bio: bio.trim(),
    );
    if (updatedEmail != oldEmail) {
      final account = _studentAccounts.remove(_normalizeEmail(oldEmail));
      if (account != null) {
        account.profile = _profile;
        _studentAccounts[_normalizeEmail(updatedEmail)] = account;
      }
    } else {
      _saveActiveStudent();
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _saveActiveStudent();
    notifyListeners();
  }

  void setConflictAlertsEnabled(bool value) {
    _conflictAlertsEnabled = value;
    notifyListeners();
  }

  void setPushNotificationsEnabled(bool value) {
    _pushNotificationsEnabled = value;
    notifyListeners();
  }

  void setVerifiedOnlyDefault(bool value) {
    if (_verifiedOnlyDefault == value) return;
    _verifiedOnlyDefault = value;
    _gigPaginator.reset();
    notifyListeners();
  }
}

class _StudentAccount {
  _StudentAccount({
    required this.profile,
    this.credential,
    required this.schedule,
    required this.notifications,
  });

  StudentProfile profile;
  final PasswordCredential? credential;
  List<ScheduleEntry> schedule;
  List<AppNotification> notifications;

  bool matches(String password) => credential?.matches(password) ?? false;

  Map<String, dynamic> toRecord() => {
        'fullName': profile.fullName,
        'firstName': profile.firstName,
        'programAndSchool': profile.programAndSchool,
        'email': profile.email,
        'phone': profile.phone,
        'bio': profile.bio,
        'hiredGigsCount': profile.hiredGigsCount,
        'avgRating': profile.avgRating,
        'schedule': schedule.map((entry) => entry.toJson()).toList(),
        'notifications':
            notifications.map((notification) => notification.toJson()).toList(),
        'credential': credential!.toJson(),
      };

  factory _StudentAccount.fromRecord(Map<String, dynamic> record) {
    final fullName = record['fullName'];
    final firstName = record['firstName'];
    final programAndSchool = record['programAndSchool'];
    final email = record['email'];
    final phone = record['phone'];
    final bio = record['bio'];
    final hiredGigsCount = record['hiredGigsCount'];
    final avgRating = record['avgRating'];
    final credentialData = record['credential'];
    final scheduleData = record['schedule'] as List<dynamic>? ?? const [];
    final notificationData =
        record['notifications'] as List<dynamic>? ?? const [];
    if (fullName is! String ||
        firstName is! String ||
        programAndSchool is! String ||
        email is! String ||
        phone is! String ||
        bio is! String ||
        hiredGigsCount is! int ||
        avgRating is! num ||
        credentialData is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved student account.');
    }
    return _StudentAccount(
      profile: StudentProfile(
        fullName: fullName,
        firstName: firstName,
        programAndSchool: programAndSchool,
        email: email,
        phone: phone,
        bio: bio,
        hiredGigsCount: hiredGigsCount,
        avgRating: avgRating.toDouble(),
      ),
      credential: PasswordCredential.fromJson(credentialData),
      schedule: scheduleData
          .map((item) => ScheduleEntry.fromJson(item as Map<String, dynamic>))
          .toList(),
      notifications: notificationData
          .map(
            (item) => AppNotification.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class _BusinessAccount {
  _BusinessAccount({
    required this.name,
    required this.email,
    this.credential,
  });

  String name;
  final String email;
  final PasswordCredential? credential;

  bool matches(String password) => credential?.matches(password) ?? false;

  Map<String, dynamic> toRecord() => {
        'name': name,
        'email': email,
        'credential': credential!.toJson(),
      };

  factory _BusinessAccount.fromRecord(Map<String, dynamic> record) {
    final name = record['name'];
    final email = record['email'];
    final credentialData = record['credential'];
    if (name is! String ||
        email is! String ||
        credentialData is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved business account.');
    }
    return _BusinessAccount(
      name: name,
      email: email,
      credential: PasswordCredential.fromJson(credentialData),
    );
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
