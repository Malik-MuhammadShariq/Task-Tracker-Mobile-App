# Task Tracker Mobile App (Internee.pk)

A Flutter + Firebase Firestore task tracker for **Interns** and **Admins**, built with
Provider for state management and `flutter_animate` / `lottie` / implicit animations
for a polished, motion-rich UI.

---

## Tech Stack

| Concern        | Choice                                   |
| -------------- | ---------------------------------------- |
| Framework      | Flutter (latest stable)                  |
| Database       | Cloud Firestore (real-time streams)      |
| State          | Provider                                 |
| Animations     | flutter_animate, lottie, shimmer, implicit animations |
| Fonts          | Google Fonts (Poppins)                   |
| Dates          | intl                                     |

---

## Project Structure

```
lib/
├── main.dart                     # Firebase init (with error fallback) + Provider setup + AuthGate
├── models/
│   ├── task_model.dart           # TaskModel + TaskStatus enum (pending / inProgress / completed)
│   └── user_model.dart           # AppUser (id, name, email, role)
├── services/
│   └── firebase_service.dart     # addTask, updateTask, updateTaskStatus, deleteTask,
│                                 #   getTasksForUser, getAllTasks, getInterns, seedDemoData
├── providers/
│   ├── auth_provider.dart        # Demo role-selection login (upserts into `users`)
│   └── task_provider.dart        # Live task stream + optimistic mutations + stats
├── theme/
│   └── app_theme.dart            # Material 3 theme, palette (#1E88E5 / #E3F2FD), page transitions
├── utils/
│   ├── constants.dart            # Colors + status color/icon helpers
│   ├── page_transitions.dart     # slideFromRight / fadeThrough route builders
│   └── dialogs.dart              # Shared confirmation dialog
├── widgets/
│   ├── task_card.dart            # Animated list item
│   ├── status_chip.dart          # Status pill
│   ├── filter_bar.dart           # Status filter chips
│   ├── stats_card.dart           # Admin dashboard stat tile
│   ├── animated_progress_ring.dart  # CustomPainter ring with animated value
│   ├── animated_fab.dart         # FAB with press-scale micro-interaction
│   ├── shimmer_loading.dart      # Shimmer placeholder list
│   ├── success_overlay.dart      # Lottie checkmark celebration dialog
│   ├── empty_view.dart           # Empty state
│   └── error_view.dart           # Stream error state
└── screens/
    ├── login_screen.dart         # Role selector + animated logo
    ├── intern_dashboard.dart     # Progress ring, filters, personal tasks
    ├── admin_dashboard.dart      # Stats grid, overall progress, all tasks + filters
    ├── add_edit_task_screen.dart # Create / edit / assign form
    └── task_detail_screen.dart   # Details + animated progress bar + status updater
assets/
└── lottie/success.json           # Checkmark Lottie animation
```

---

## Setup (follow in order)

### 1. Create the Flutter project

The files in this folder are the project **source** (pubspec + lib + assets). Run:

```bash
flutter create --org pk.internee --project-name task_tracker_app task_tracker_app
```

Then copy `pubspec.yaml`, `lib/` and `assets/` from this folder into the generated
`task_tracker_app/` directory (replacing the template files).

### 2. Configure Firebase

**Option A — FlutterFire CLI (recommended):**

```bash
dart pub global activate flutterfire_cli
cd task_tracker_app
flutterfire configure
```

This generates `lib/firebase_options.dart`. Then in `lib/main.dart`, import it and pass:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

**Option B — manual config files:**

- Android: put `google-services.json` in `android/app/`
- iOS: put `GoogleService-Info.plist` in `ios/Runner/`

(On mobile, `Firebase.initializeApp()` without options reads these automatically.)

### 3. Enable Firestore & set rules

In the Firebase console → Firestore Database → **Create database**. While developing,
use these open rules (⚠️ tighten before production — e.g. require Auth):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

Data model:

```
users/{userId}  → { name, email, role }          // role = 'intern' | 'admin'
tasks/{taskId}  → { title, description, assignedTo, assignedToName,
                    assignedBy, status, createdAt, dueDate }
```

### 4. Install deps & run

```bash
flutter pub get
flutter run
```

### 5. Explore the demo

On the login screen tap **"Load demo interns & tasks"** to seed three interns and five
tasks. Then:

- Sign in as **Intern** (any name/email) → personal dashboard, add tasks, change statuses.
- Sign in as **Admin** (role toggle → Admin) → stats dashboard, assign tasks to interns,
  filter by status/intern, monitor everything in real time.

---

## Feature Checklist

- [x] Two roles (Intern / Admin) via role selection on login
- [x] Intern: view assigned tasks, add personal tasks, update status, progress stats
- [x] Admin: view all interns' tasks, assign tasks to interns, real-time updates, dashboard
- [x] Real-time Firestore streams (changes appear instantly on both sides)
- [x] Custom slide/fade page transitions on every navigation
- [x] flutter_animate staggered list entrances
- [x] Shimmer loading placeholders while Firestore loads
- [x] Lottie success checkmark when a task is completed
- [x] Animated FABs, progress ring/bar, animated chips and counters
- [x] Consistent palette: Primary `#1E88E5`, Secondary `#E3F2FD`, Material 3 + Poppins
