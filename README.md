# ShiftMatch

**Flexible gig work that fits a student's real schedule.**

ShiftMatch is a Flutter application with student and business-owner experiences. Accounts, gigs, applications, schedules, notifications, and reviews are stored locally in the current browser/device. There is no backend, so this is not multi-device or cross-browser sync.

The app starts with no sample accounts, gigs, applications, schedules, notifications, or reviews. Create a student or business account to begin. The welcome screen labels the local-only mode; the Profile settings and Business Profile include a confirmed **Reset local data** control.

## Choose an Experience

### Student

- Choose **Student Account** in **Create an Account** to register a student profile, or sign in through **Log In**. Account credentials are saved on this device so they remain available after reloading the app.
- Browse gigs, apply for shifts, track applications, manage a weekly schedule, and review employers after a business confirms the completed shift.
- Includes location-aware nearby filtering and schedule/application-conflict detection scoped to the signed-in student.
- New student accounts start with empty schedules, applications, and notifications. Each student's schedule and notifications remain separate; listings and applications are shared between accounts on this device. Passwords are stored as salted hashes in local browser/device storage.

### Business Owner

- Choose **Business Owner Account** in **Create an Account** to register a business, or use **Business Log In** to sign in to a previously registered account.
- Manage the business from the Dashboard, Gigs, Applicants, and Business tabs.
- Create gigs with a worker capacity, review applicant details, and move shifts through accepted, scheduled, completed, and reviewed states. Either participant can cancel an accepted/scheduled shift with a reason or open a dispute after completion; the other participant records the resolution. A dispute pauses reviews. Removing a gig removes it and its applications from this device.

## Student Screens

1. **Welcome / Onboarding** (`lib/screens/welcome_screen.dart`) — Custom ShiftMatch calendar-clock vector logo, layered purple wave backdrop, student account creation form, and interactive student `Log In` sheet.
2. **Home Dashboard** (`lib/screens/home_screen.dart`) — Student greeting, unread notifications drawer, employer feedback and average rating after completed shifts, hero banner, Quick Access shortcuts, and Featured Gigs.
3. **Browse Gigs** (`lib/screens/browse_gigs_screen.dart`) — Live multi-token keyword search (`employer`, `role`, `location`), filter chips (`Nearby` using Android device location via `geolocator` with campus distance fallback, `Flexible Hours`, `Highest Rating`), and infinite-scroll pagination (10 items per page).
4. **Job Details** (`lib/screens/job_details_screen.dart`) — Verified employer badge, student-submitted review rating link, hourly pay (`₱/hour`), job description, requirements checklist, bookmark toggle, and shift-aware `Apply Now` sheet.
5. **Schedule & Conflict Alert** (`lib/screens/schedule_screen.dart`) — Add schedule blocks for each day, edit existing blocks, and resolve real-time overlaps with `View Alternative Shifts`.
6. **Employer Reviews** (`lib/screens/employer_reviews_screen.dart`) — Ratings and reviews submitted by students with completed shifts, a gig selector, and an empty state until the first review.
7. **My Applications** (`lib/screens/my_applications_screen.dart`) — Tabbed status view (`Pending`, `Accepted`, `Rejected`) with infinite-scroll pagination (10 per page), status badges, and gig details navigation.
8. **Profile** (`lib/screens/profile_screen.dart`) — Student stats (`Applications`, `Hired Gigs`, `Avg. Rating`), employer feedback, editable `Personal Information`, `Settings`, and `Help & Support`.

## Business Screens

1. **Business Dashboard** (`lib/screens/business_dashboard_screen.dart`) — Business identity, open-gig count, applicant and application status metrics, a shift-completion and hired-student review flow, recent student reviews, and the business review average.
2. **My Gigs** (`lib/screens/business_gigs_screen.dart`) — Create a gig with its role, pay, address, description, and number of workers, view accepted capacity and applicant counts, and remove listings.
3. **Applicants** (`lib/screens/business_applications_screen.dart`) — Review pending or rejected applicants and set their status. Accepted applicants leave the business review list and remain in the student's `Accepted` application history.
4. **Business Profile** (`lib/screens/business_profile_screen.dart`) — Update the business name, switch to the student experience, or log out.

## Project Structure

```text
shiftmatch/
├── android/                  # Android Gradle Kotlin DSL & manifest/resources
├── assets/images/            # Offline gig, banner, and avatar assets
├── lib/
│   ├── services/local_app_store.dart
│   ├── models/
│   ├── screens/
│   ├── state/app_state.dart
│   ├── theme/app_theme.dart
│   ├── widgets/
│   └── main.dart
├── test/fixtures/mock_data.dart # test-only fixtures; never seeded in the app
├── test/widget_test.dart
└── pubspec.yaml
```

## Getting Started (Local Machine)

This repository intentionally omits build artifacts (`build/`, `.dart_tool/`, `android/local.properties`) so it is ready to push directly to GitHub.

```bash
# 1. Fetch Flutter packages
flutter pub get

# 2. Run widget tests
flutter test

# 3. Run on an Android device or emulator
flutter run

# 4. Run browser-level signup/reload and account-sync tests
npm install
npx playwright install chromium
npm run test:e2e

# 5. Build a release APK when ready
flutter build apk --release
```

The browser tests build and serve the Flutter web app from an isolated `build_e2e/web` directory. If Chromium downloads are unavailable but Chrome is installed, set `PLAYWRIGHT_CHANNEL=chrome` before running the tests.

## Pushing to GitHub

```bash
git init
git add .
git commit -m "Initial ShiftMatch Flutter Android app"
git branch -M main
git remote add origin https://github.com/<your-username>/shiftmatch.git
git push -u origin main
```
