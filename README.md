# SyncSpend

SyncSpend is a native iPhone expense tracker built with SwiftUI. It keeps expense
logging fast and local-first, with optional manual syncing to a Notion database.

## Features

- Add, edit, and delete expenses with amount, merchant, notes, date, category,
  and payment method.
- Dashboard totals for 7 days, month, quarter, and year.
- Spending trend chart and top category breakdown using Swift Charts.
- Recent expense list grouped by date.
- Custom category and payment method libraries with SF Symbols and category
  colors.
- Currency preference for USD, EUR, GBP, INR, SGD, MYR, and AUD.
- Local onboarding and settings stored with `UserDefaults`.
- SwiftData persistence for expenses, categories, and payment methods.
- Optional Notion connection validation and manual sync for pending expenses.
- App Shortcuts support for quickly logging an expense through Siri or
  Shortcuts.

## Tech Stack

- SwiftUI
- SwiftData
- Swift Charts
- App Intents
- Notion API
- Xcode 16.2 project format
- Swift 6
- iOS 17.4+

## Project Structure

```text
SyncSpend/
  Intents/      App Intent and shortcut definitions
  Models/       SwiftData models and value types
  Services/     Persistence, default seeding, formatting, and Notion sync
  Stores/       App settings backed by UserDefaults
  Views/        Onboarding, dashboard, expenses, settings, and shared UI
```

## Requirements

- macOS with Xcode 16.2 or newer
- iOS 17.4 or newer
- Apple Developer Team configured in Xcode if running on a physical device

## Run Locally

1. Open `SyncSpend.xcodeproj` in Xcode.
2. Select the `SyncSpend` scheme.
3. Choose an iPhone simulator or a connected iPhone.
4. If using a physical device, update Signing & Capabilities with your Apple
   Team and, if needed, your own bundle identifier.
5. Build and run.

## Notion Sync

Notion sync is optional and manual. Expenses are stored locally first. When
Notion sync is enabled, new or edited expenses are marked as pending until you
sync them from `Settings > Notion`.

To connect Notion:

1. Create a Notion integration and copy its internal integration token.
2. Create or choose a Notion database for expenses.
3. Share the database with your integration.
4. In SyncSpend, open `Settings > Notion`.
5. Enter the integration token, database ID, and property names.
6. Tap `Validate Connection`.
7. Tap `Sync Pending Expenses` when you want to push local expenses.

Default Notion property names:

| SyncSpend field | Notion property | Expected type |
| --- | --- | --- |
| Merchant/category title | `Name` | Title |
| Amount | `Amount` | Number |
| Date | `Date` | Date |
| Category | `Category` | Rich text |
| Payment method | `Payment Method` | Rich text |
| Notes | `Notes` | Rich text |

Do not commit real Notion tokens or private database IDs. The app stores the
Notion configuration locally in `UserDefaults`.

## Publish To GitHub

This folder is not initialized as a git repository yet. From the project root,
run:

```sh
git init
git add .
git commit -m "Initial SyncSpend app"
git branch -M main
git remote add origin https://github.com/5ivatej/syncspend.git
git push -u origin main
```

If you already initialized git locally and only need to attach the GitHub repo:

```sh
git remote add origin https://github.com/5ivatej/syncspend.git
git branch -M main
git push -u origin main
```

If `origin` already exists, use this instead of `git remote add`:

```sh
git remote set-url origin https://github.com/5ivatej/syncspend.git
git branch -M main
git push -u origin main
```

Before committing, run `git status --short` and confirm local build artifacts
such as `.deriveddata`, `.modulecache`, and `.build.log` are not listed.

## Notes

- This is an independent SwiftUI implementation and is not affiliated with any
  existing SyncSpend product.
- The app does not require an account and does not use CloudKit.
- Default categories and payment methods are seeded on first launch.
- Notion sync currently creates pages for pending expenses; it does not perform
  two-way sync or remote updates.
