# Zpendr — Personal Finance Companion

A modern, offline-first personal finance app built with Flutter. Track transactions, visualize spending, and manage financial goals — all with a premium mobile-first UI.

---

## Features

**Home Dashboard**
- At-a-glance view of current balance, total income, and total expenses
- Quick-add transactions via a bottom sheet modal
- Gradient-infused summary cards with clean information hierarchy

**Transaction Management**
- Full CRUD — add, view, edit, and delete transactions
- Fields: amount, type (income/expense), category, date, and notes
- Real-time search and filter

**Goals & Challenges**
- Set and name custom financial goals (e.g., "New Laptop", "Emergency Fund")
- Visual progress indicators to track milestones over time

**Insights & Analytics**
- Spending trends via bar and line charts (powered by `fl_chart`)
- Category breakdown to identify top expense areas
- Comparison across time periods

**UX/UI**
- Neumorphic and glassmorphic design with deep charcoals, electric greens, and gradient accents
- Global keyboard dismissal via gesture detectors — no UI clashes
- Intelligent loading, empty, and error states across all screens

---

## Tech Stack

| Category | Package | Purpose |
|---|---|---|
| Framework | Flutter (Dart SDK ^3.9.2) | Cross-platform mobile |
| State Management | `provider` ^6.1.2 | Reactive UI, business logic separation |
| Local Storage | `hive` + `hive_flutter` | Offline-first NoSQL persistence |
| Routing | `go_router` ^17.1.0 | Declarative navigation and deep linking |
| Charts | `fl_chart` ^1.2.0 | Interactive bar and line charts |
| Utilities | `intl`, `uuid` | Date/currency formatting, unique IDs |
| Export | `csv`, `share_plus`, `path_provider` | CSV export and sharing |

---

## Architecture

Feature-based architecture with clear separation of concerns.

```
lib/
├── core/
│   ├── routing/          # AppRouter (go_router)
│   ├── theme/            # AppTheme, gradients, color palette
│   └── providers/        # NavigationProvider, ThemeProvider
│
├── features/
│   ├── home/             # Dashboard UI + HomeProvider
│   ├── transactions/     # CRUD logic + TransactionProvider
│   ├── goals/            # Goal management + cards
│   ├── insights/         # Analytics charts + statistics
│   └── onboarding/       # Welcome flow
│
└── main.dart             # Entry point, Provider setup, Hive init
```

**State Management** — Business logic lives in dedicated `ChangeNotifier` providers (`HomeProvider`, `TransactionProvider`). UI rebuilds only on relevant state changes.

**Local Storage** — Hive adapters (`TransactionModelAdapter`, `GoalModelAdapter`) handle complex object persistence. The app is fully functional offline with zero latency on reads.

---

## Getting Started

**Prerequisites**
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable)
- Android Studio or Xcode for device emulation

**Steps**

```bash
# Clone the repo
git clone <repository_url>
cd zorvyn_sync

# Install dependencies
flutter pub get

# (Optional) Regenerate Hive adapters if needed
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

---

## Design Decisions

- **Offline First** — Hive was chosen over SQLite for speed and simplicity. A backend can be layered in cleanly due to the provider/repository separation.
- **Clarity over density** — Whitespace, card metaphors, and strong typography were prioritized over packing data into spreadsheet-style lists.
- **Keyboard UX** — Global `GestureDetector` and `FocusNode` management ensures the numeric keyboard never pushes or overlaps UI elements.

---

*Built as part of the Zorvyn FinTech internship assessment.*
