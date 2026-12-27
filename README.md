![Monefy WiddCally Preview](./flutter-preview-final.png)
# Keuangan — Monefy (WiddCally)

A multi-platform personal finance management application combining a **React + TypeScript + Vite** web interface and a **Flutter & Dart** cross-platform app (`monefy_widdcally`). Designed to track income and expenses, monitor monthly budgets, browse transaction history, analyze spending statistics, and manage accounts or wallets within a single ecosystem.

## Key Features & Architecture
- **Transaction Logging:** Supports creating new transactions, inspecting transaction details, and filtering records by time period.
- **Dashboard & Summaries:** Provides balance overviews, cash-flow snapshots, and summary calculations via the domain layer (`summary_calculator.dart`).
- **Budgets & Categories:** Dedicated screens and forms for accounts/wallets, categories, and budget limits (`budgets`, `accounts`, `categories`).
- **History & Statistics:** Full transaction history views and monthly breakdowns (including `MonthlyAnalysisView.tsx` on the web side).
- **Storage & Environment:** Template-based environment configuration (`.env.example`) alongside local/Drift storage experiments (`_drifttest/`, Drift/SQLite web workers).
- **Multi-Platform Layout:**
  - **Web (Root):** React, TypeScript, Vite (`index.html`, `package.json`, `tsconfig.json`, `vite.config.ts`).
  - **Flutter (`monefy_widdcally/`):** Feature-modularized structure (`auth`, `common`, `dashboard`, `history`, `manage`, `stats`, `transactions`) targeting Android, iOS, Web, and Windows.

## Tech Stack
- **Web Frontend:** React, TypeScript, Vite, npm / lockfile (`package-lock.json`).
- **Flutter App:** Flutter SDK with Dart and Drift/SQLite web worker support.
- **Version Control & Security:** Git, `.gitignore` (excluding `.env` / `.env.*` secrets), and repository documentation (`README.md`).

## Project Structure
```text
Finance/
├── _drifttest/                                 # Drift / SQLite test directory
├── _scaffold/                                  # Initial scaffolding and experimental assets
├── monefy_widdcally/                           # Flutter / Dart application
│   ├── android/                                # Android build configuration
│   ├── ios/                                    # iOS build configuration
│   ├── lib/                                    # Primary Flutter source code
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── summary_calculator.dart     # Financial summary calculations
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   └── login_screen.dart           # Authentication screen
│   │   │   ├── common/
│   │   │   │   ├── period_filter.dart          # Period filtering logic
│   │   │   │   ├── period_selector_bar.dart    # Period selector UI bar
│   │   │   │   └── transaction_tile.dart       # Transaction list item widget
│   │   │   ├── dashboard/
│   │   │   │   └── dashboard_screen.dart       # Overview dashboard
│   │   │   ├── history/
│   │   │   │   └── history_screen.dart         # Transaction history
│   │   │   ├── manage/
│   │   │   │   ├── accounts/
│   │   │   │   │   ├── account_form_screen.dart
│   │   │   │   │   └── accounts_screen.dart
│   │   │   │   ├── budgets/
│   │   │   │   │   ├── budget_form_screen.dart
│   │   │   │   │   └── budgets_screen.dart
│   │   │   │   ├── categories/
│   │   │   │   │   ├── categories_screen.dart
│   │   │   │   │   └── category_form_screen.dart
│   │   │   │   ├── settings/
│   │   │   │   │   └── settings_screen.dart    # App settings
│   │   │   │   └── manage_screen.dart          # Master data management hub
│   │   │   ├── stats/
│   │   │   │   └── stats_screen.dart           # Charts and statistics
│   │   │   └── transactions/
│   │   │       ├── add_transaction_screen.dart # Add transaction form
│   │   │       └── transaction_detail_screen.dart
│   │   └── main.dart                           # Flutter entry point
│   ├── test/
│   │   ├── smoke_test.dart                     # Smoke tests
│   │   └── widget_test.dart                    # Widget tests
│   ├── web/
│   │   ├── icons/                              # PWA / web icons
│   │   ├── drift_worker.dart                   # Drift web worker source
│   │   ├── drift_worker.js                     # Compiled worker script
│   │   ├── favicon.png                         # Web favicon
│   │   ├── index.html                          # Flutter Web HTML template
│   │   ├── manifest.json                       # Web app manifest
│   │   └── sqlite3.wasm                        # SQLite WASM binary
│   ├── windows/                                # Windows desktop configuration
│   ├── .gitignore                              # Flutter module ignore rules
│   ├── analysis_options.yaml                   # Dart/Flutter lint configuration
│   ├── pubspec.lock                            # Locked Dart dependencies
│   ├── pubspec.yaml                            # Flutter package manifest
│   └── README.md                               # Flutter module documentation
├── src/                                        # React + Vite web source code
│   └── components/
│       └── MonthlyAnalysisView.tsx             # Monthly analysis view
├── .env.example                                # Environment variable template
├── .gitignore                                  # Root repository ignore rules
├── flutter-preview-final.png                   # Final Flutter UI preview
├── flutter-preview.png                         # Flutter UI preview
├── index.html                                  # Web entry HTML
├── login-premium-after.png                     # Login screen preview (after)
├── login-premium.png                           # Login screen preview (initial)
├── metadata.json                               # Applet / project metadata
├── package-lock.json                           # Locked npm dependencies
├── package.json                                # React + Vite scripts & dependencies
├── react-preview.png                           # React UI preview
├── README.md                                   # Repository documentation
├── reference-preview.png                       # UI design reference
├── run-check.png                               # Runtime verification screenshot
├── tsconfig.json                               # TypeScript configuration
└── vite.config.ts                              # Vite configuration
```

## Getting Started

### 1. Web App (React + Vite)
```bash
npm install
npm run dev
```
To build and preview for production:
```bash
npm run build
npm run preview
```

### 2. Flutter App (`monefy_widdcally`)
```bash
cd monefy_widdcally
flutter pub get
flutter devices
flutter run -d chrome
```
- Replace `-d chrome` with `-d edge` or `-d windows` depending on available targets.
- If `flutter` is not recognized in PowerShell, add the SDK `bin` directory to `PATH` (for example, `D:\flutter\bin`).
- To run tests:
```bash
flutter test
```

## Environment & Security
1. Copy `.env.example` to `.env` in your local working directory (do not commit it).
2. Populate required values such as `GEMINI_API_KEY` and `APP_URL` inside your local `.env` file or hosting environment secrets.
3. Keep `.env` and `.env.*` covered in `.gitignore` so credentials are never tracked.
4. If a real secret was ever committed to history, rotate it with the provider immediately.

## Git Workflow & Sync
```bash
git status
git pull --rebase origin main
git add .
git commit -m "feat: describe your change"
git push origin main
```

## Development Notes
- Root `*.png` files serve as visual UI previews; review whether they are needed before making the repository public to keep history size lean.
- Isolate experimental edits in `_drifttest/` and `_scaffold/` from main releases when appropriate.
