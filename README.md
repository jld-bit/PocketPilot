# PocketPilot (SwiftUI + SwiftData)

PocketPilot is an original personal budgeting and expense-tracking iPhone app concept built with SwiftUI and MVVM.

## Features
- Onboarding flow and first-run setup
- Transaction creation (expense/income): amount, category, note, date
- Monthly category budgets
- Dashboard cards with remaining budget, ring-chart spending summary, recent transactions
- Savings goals tracking
- Bill reminders with local notifications
- Search/filter transaction history
- CSV export
- StoreKit 2 monetization:
  - Free: limited categories + one monthly budget
  - Premium: unlimited budgets, goals, reminders, advanced charts, CSV export
- Preview-friendly sample data via in-memory SwiftData container

## Architecture
- **SwiftUI + MVVM**
- **SwiftData** models for local-first persistence
- **Services** for notifications and CSV export
- **Store** layer for StoreKit 2 purchase state

## Folder Layout
- `PocketPilot/App` – app entry point
- `PocketPilot/Models` – SwiftData models
- `PocketPilot/ViewModels` – presentation logic
- `PocketPilot/Views` – SwiftUI screens/components
- `PocketPilot/Services` – notifications/export
- `PocketPilot/Store` – StoreKit 2 monetization manager
- `PocketPilot/PreviewContent` – sample data seeding

## Notes
- Uses only original copy, iconography, and UI structure.
- Replace product ID `com.pocketpilot.premium.yearly` with your App Store Connect product identifier.
- To run in Xcode, create a new iOS App target named **PocketPilot** and add these source files.
