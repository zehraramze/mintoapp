# Minto — Personal Finance Companion (Flutter)

Minto is a lightweight personal finance companion app (not a banking app). It helps users track daily transactions, see simple patterns, and stay engaged with a monthly savings goal + no-spend streak.

## Features

- **Home dashboard**: current balance, income, expenses, monthly savings progress, weekly spend chart, recent activity.
- **Transaction tracking**: add/edit/delete transactions, searchable history, quick filters (type + categories).
- **Goals hub**: monthly savings goal, no-spend streak, and quick actions.
  - **Budgets**: per-category monthly limits with overspend warnings.
  - **Badges**: achievement-style milestones for streaks and goal progress.
- **Insights hub**: trends, category breakdown, and smart signals.
  - **Monthly report**: month selector + summary + top expenses.
  - **Recurring**: mock recurring pattern detection from repeated expenses.
- **Mobile UX**: bottom navigation, bottom-sheet data entry, empty/loading/error states, swipe-to-delete.
- **Onboarding guide**: swipeable, 3D-highlight walkthrough with a preview video (no backend required).
- **Mock auth**: local-only signup/login + session (stored on device).
- **Dark mode**: Material You color system + theme toggle.

## High-Level Architecture

- **Routing layer**: `lib/routing/*`
  - Centralized route names + custom page transitions.
- **UI layer**: `lib/screens/*` and `lib/widgets/*`
  - Screens are focused on layout and user interaction.
  - Reusable widgets keep screens clean and consistent.
- **State layer**: `lib/state/*`
  - `ChangeNotifier` controllers for finance state, auth state, budgets, and theming.
- **Repository layer**: `lib/repositories/*`
  - Seeds first-run data from `assets/mock/transactions.json`.
  - Persists user edits locally using `SharedPreferences`.
- **Core config**: `lib/core/app_constants.dart`
  - Single-source constants for storage keys, timeouts, and API endpoints (for future backend work).
- **Models**: `lib/models/*`
  - `MoneyTransaction` and `SavingsGoal` with JSON serialization.

## Data & Assets

- **Mock data**: `assets/mock/transactions.json` is used on first run.
- **Local persistence**: transactions + goal are stored in `SharedPreferences` so CRUD changes survive restarts.
- **Images**: UI uses **network images** (Unsplash URLs) for lightweight, backend-free visuals.

## Run Locally

From the project root:

```bash
flutter pub get
flutter run
```

Useful options:

```bash
flutter run -d chrome
flutter run -d android
```

## Demo Login

- Email: `demo@minto.app`
- Password: `password`

The demo account is created locally on your device the first time you tap **Use demo account** on the login screen.

## Where To Find New Pages

- **Goals** → **Budgets** (set category limits)
- **Goals** → **Badges** (achievement milestones)
- **Insights** → **Report** (monthly report)
- **Insights** → **Recurring** (recurring spending signals)

## Folder Structure

```text
lib/
  app.dart
  main.dart
  core/
  models/
  repositories/
  routing/
  screens/
  state/
  utils/
  widgets/
assets/
  mock/
test/
```

<br />
