# VNR Task & Expense Tracker

An offline-first Flutter application for tracking tasks with associated expenses. Built with **BLoC** state management, **SQLite** local persistence, and a clean architecture approach.

---

## 🎥 Demo Recording

> 🎬 **Demo Video Link**: [Watch End-to-End Demo Recording (Google Drive)](https://drive.google.com/file/d/17FvodSlq6b1aKjT8UoJ7ossrlbetrG9o/view?usp=drivesdk)  
> *Demonstrates end-to-end user flow: offline task creation with "Pending Sync" badge indicator, spending calculations, and automatic background sync once connectivity is restored.*

---

## 📱 Download APK

> 📥 **Direct APK Download**: [Download Release APK (Google Drive)](https://drive.google.com/file/d/10AmVhx7Ug_k0xKqZCE3fuHQeCjVWz1Vc/view?usp=sharing)  
> *Pre-built release APK (`app-release.apk`) ready to install on any Android device.*

---

## ✨ Features

| Feature | Detail |
|---|---|
| 🔐 Auth | Mock login with email format & password length validation, secure token storage (`flutter_secure_storage`), persistent auto-login |
| 📊 Dashboard | Financial summary card (Total Budget, Total Spent, Remaining Balance), donut spending chart by category (`fl_chart`), recent activity list |
| ✅ Tasks CRUD | Create, view, edit, delete tasks with categories (Work, Personal, Travel, Food), due dates, and expense amounts in ₹ |
| 🔍 Search & Filter | Debounced (400ms) real-time title search, status filters (All / Pending / Completed), and category bottom-sheet filter |
| 🗑️ Swipe-to-Delete | Dismissible task list items accompanied by a transient "Undo" SnackBar action |
| 📈 Reports & Analytics | Weekly spending bar breakdown, category distribution analysis, monthly spending trends |
| ⚙️ Settings & Profile | User profile ("Ravindra"), in-app monthly budget editor dialog, preferences toggles, and secure logout |
| 📡 Offline-First Persistence | All operations stored locally in SQLite (`sqflite`); offline-created tasks flagged with `isSynced: false` and a "Pending Sync" badge |
| 🔄 Reactive Auto-Sync | `connectivity_plus` network listener automatically triggers background synchronization when connectivity is restored |
| 🌱 Initial Seed Data | Fetches dummy tasks on first launch from JSONPlaceholder (`/todos`) mapped into local domain models |
| 🎨 Material 3 & Custom Design | Beautiful custom theme with primary `#6C4CE7`, status chips, responsive cards, and full 4-tab bottom navigation |

---

## 🏗 Architecture & State Management

### 1. Clean Architecture Approach
The codebase follows **Clean Architecture** organized with a feature-first structure:
- **Domain Layer (`domain/`)**: Pure Dart with zero framework dependencies. Contains core business entities (`Task`), repository contracts (`TaskRepository`), and isolated use cases (`CreateTaskUseCase`, `GetTasksUseCase`, etc.).
- **Data Layer (`data/`)**: Implements repository interfaces. Manages local SQLite storage (`TaskLocalDataSource`), remote network requests (`TaskRemoteDataSource`), and mapping between DTOs and domain entities.
- **Presentation Layer (`presentation/`)**: Decoupled UI and reactive state components.

```
lib/
├── core/                        # Shared infrastructure
│   ├── constants/               # Theme, brand colors, app constants
│   ├── database/                # AppDatabase (SQLite singleton)
│   ├── di/                      # get_it service locator
│   ├── error/                   # Sealed Result<T> failure types
│   ├── network/                 # ConnectivityService
│   └── utils/                   # Date & currency formatters
│
├── features/
│   ├── auth/
│   │   ├── data/                # AuthLocalDataSource, AuthRepositoryImpl
│   │   ├── domain/              # AuthRepository contract
│   │   └── presentation/        # AuthBloc, LoginPage
│   │
│   ├── dashboard/
│   │   └── presentation/        # BudgetCubit, DashboardPage, SummaryCard, SpendingChart
│   │
│   ├── tasks/
│   │   ├── data/                # TaskDto, TaskLocalDataSource, TaskRemoteDataSource, TaskRepositoryImpl
│   │   ├── domain/              # Task entity, TaskRepository contract, Use Cases
│   │   └── presentation/        # TaskBloc, TasksPage, TaskFormSheet, TaskListItem, FilterBar
│   │
│   ├── reports/
│   │   └── presentation/        # ReportsPage (weekly charts, category breakdown, spending trends)
│   │
│   └── settings/
│       └── presentation/        # SettingsPage (user profile, budget configuration, preferences, logout)
│
└── app/
    └── routes/                  # AppRouter (go_router + 4-tab StatefulShellRoute with auth guard)
```

### 2. State Management (BLoC & Cubit)
- **`TaskBloc` (Event-driven)**: Manages complex state flows with events (`TasksStarted`, `TaskCreated`, `TaskUpdated`, `TaskDeleted`, `TaskStatusToggled`, `TaskSearchChanged`, `TaskFilterChanged`, `TaskSyncTriggered`). Decouples side-effects and background connectivity listening from UI widgets.
- **`BudgetCubit` (Simple state)**: Manages numeric monthly budget state with persistent storage.
- **`AuthBloc`**: Controls authentication state and integrates with `GoRouter`'s `refreshListenable` for route guards.

### 3. Offline-First Synchronization Strategy
1. **Local-first write**: All operations write directly to local SQLite database immediately for sub-second UI responsiveness.
2. **Sync status tracking**: Every task carries an `isSynced` flag (`1` for synced, `0` for pending).
3. **Reactive Connectivity**: `ConnectivityService` listens to platform network changes via `connectivity_plus`. When internet is restored, it emits a stream event that triggers `TaskSyncTriggered` on the `TaskBloc` to synchronize any pending tasks automatically.

---

## 🧰 Tech Stack

| Package | Purpose |
|---|---|
| `flutter_bloc` | State management (BLoC + Cubit) |
| `equatable` | Value equality for entities and states |
| `go_router` | Declarative routing with auth redirect guard |
| `sqflite` + `path` | Local SQLite persistence |
| `flutter_secure_storage` | Encrypted auth token storage |
| `shared_preferences` | Budget preference storage |
| `http` | Remote API for seed data |
| `connectivity_plus` | Network state stream for auto-sync |
| `get_it` | Manual dependency injection |
| `fl_chart` | Interactive donut chart for category spending |
| `intl` | Currency (₹) and date formatting |
| `bloc_test` + `mocktail` | Unit and BLoC testing |

---

## 🚀 Setup & Build

### Prerequisites
- Flutter SDK ≥ 3.13 (Dart 3+)
- Android Studio / VS Code with Flutter plugin
- Connected physical device or emulator/simulator

### Steps
```bash
# 1. Clone the repository
git clone <your-repo-url>
cd "VNR PRoject"

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Run tests
flutter test
```

> **Demo credentials**: Any valid email (e.g. `test@vnr.com`) and any password ≥ 6 characters.

---

## 🧪 Tests

| File | Coverage |
|---|---|
| `test/task_bloc_test.dart` | TasksStarted success/error, filter transitions, offline creation |
| `test/auth_repository_test.dart` | login, logout, isLoggedIn — with mocked datasource |
| `test/widget_test.dart` | LoginPage: empty email, invalid format, short password, valid dispatch |

Run tests with coverage:
```bash
flutter test --coverage
```

---

## ⚖️ Trade-offs & Time Constraints

| Decision | Reason & Trade-off |
|---|---|
| `equatable` over `freezed` | Avoided code-generation (`build_runner`) overhead during iterative submission, while maintaining value equality. |
| `get_it` manual registration over `injectable` | Eliminates build runner steps; predictable, simple service locator setup. |
| Simulated mock sync (delay-based) | Assignment required offline-first demonstration without requiring a custom remote backend deployment. |
| Consolidated use-case file | Kept task use cases in a cohesive file to avoid class proliferation for a small-to-medium project. |
| Client-side in-memory filter | Fast and responsive for typical task counts (< 1,000 items); pagination would be used for larger enterprise datasets. |

---

## 🔭 Production Improvements

- **Real Backend Sync**: Implement bidirectional REST/GraphQL/gRPC sync with idempotency keys and timestamp-based conflict resolution (e.g., Last-Write-Wins or CRDTs).
- **Code Generation (`freezed` + `json_serializable`)**: Stronger immutability and boilerplate-free serialization.
- **Reactive DB (`Drift` or `ObjectBox`)**: Native reactive streams directly from SQLite without manual refresh events.
- **Pagination**: Add cursor-based pagination to the SQLite query layer for infinite scrolling.
- **Biometric Authentication**: Fingerprint / Face ID integration using `local_auth`.
- **Scheduled Push Notifications**: Local notifications for due-date alerts and daily budget reminders.
- **Automated CI/CD**: GitHub Actions workflow running `flutter analyze`, `flutter test`, and build artifact generation.

---

## 📋 Evaluation & Submission Checklist

- [x] **Clean Architecture**: Clear separation of Data (SQLite / Remote), Domain (Entities, Repository Interfaces, Use Cases), and Presentation (BLoC, Cubit, Widgets).
- [x] **Declarative UI**: Zero business logic or direct database/API calls inside UI widgets.
- [x] **Dependency Injection**: Decoupled service locator via `get_it`.
- [x] **Mocked Authentication**: Email format & password length validation, simulated 1.5s latency, `flutter_secure_storage` token persistence, and auto-login guard.
- [x] **Financial Summary & Visual Spending**: Total Budget (user-editable), Total Spent (dynamically computed), Remaining Balance, and `fl_chart` donut breakdown.
- [x] **Task & Expense CRUD**: Modal bottom sheet with form validation (`GlobalKey<FormState>`), categories (Work, Personal, Travel, Food), expense input (₹), and due dates.
- [x] **Debounced Search & Filtering**: 400ms debounced title search with status (All, Pending, Completed) and category filter bottom sheet.
- [x] **Swipe-to-Delete with Undo**: List item dismissal with transient SnackBar undo action.
- [x] **Offline-First Persistence & Auto-Sync**: SQLite local database, JSONPlaceholder `/todos` initial seed data, "Pending Sync" badge for offline modifications, and automatic background sync via `connectivity_plus`.
- [x] **Automated Testing Suite**: 15 unit and widget tests passing with 100% pass rate.
- [x] **Documentation**: Complete build instructions, architectural explanations, trade-offs, and production considerations.
