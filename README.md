# Keuangan — Monefy (WiddCally)

Aplikasi manajemen keuangan pribadi multi-platform yang menggabungkan antarmuka web berbasis **React + TypeScript + Vite** dan aplikasi lintas platform berbasis **Flutter & Dart** (`monefy_widdcally`). Proyek ini dirancang untuk mencatat pemasukan dan pengeluaran, memantau anggaran bulanan, menelusuri riwayat transaksi, menganalisis statistik, serta mengelola akun atau dompet dalam satu ekosistem.

## Ringkasan Fitur & Arsitektur
- **Pencatatan Transaksi:** Mendukung input transaksi baru, peninjauan detail transaksi, serta penyaringan berdasarkan periode waktu.
- **Dashboard & Ringkasan:** Menyajikan gambaran saldo, arus kas, dan kalkulasi ringkasan melalui lapisan domain (`summary_calculator.dart`).
- **Anggaran & Kategori:** Pengelolaan daftar serta form akun/dompet, kategori, dan batas anggaran (`budgets`, `accounts`, `categories`).
- **Riwayat & Statistik:** Tampilan riwayat transaksi dan analisis bulanan (termasuk komponen `MonthlyAnalysisView.tsx` di sisi web).
- **Penyimpanan & Lingkungan:** Mendukung konfigurasi variabel lingkungan berbasis template (`.env.example`) serta eksperimen penyimpanan lokal/Drift (`_drifttest/`, worker web Drift/SQLite).
- **Multi-Platform:**
  - **Web (Root):** React, TypeScript, Vite (`index.html`, `package.json`, `tsconfig.json`, `vite.config.ts`).
  - **Flutter (`monefy_widdcally/`):** Struktur fitur terpisah (`auth`, `common`, `dashboard`, `history`, `manage`, `stats`, `transactions`) dengan target Android, iOS, Web, dan Windows.

## Teknologi yang Digunakan
- **Frontend Web:** React, TypeScript, Vite, npm / lockfile (`package-lock.json`).
- **Aplikasi Flutter:** Flutter SDK (teruji di lingkungan lokal dengan Dart & Drift/SQLite web worker).
- **Version Control & Keamanan:** Git, `.gitignore` (mengabaikan file rahasia `.env` / `.env.*`), serta dokumentasi `README.md`.

## Struktur Proyek
```text
Finance/
├── _drifttest/                                 # Direktori uji coba Drift / SQLite
├── _scaffold/                                  # Kerangka awal dan aset eksperimen proyek
├── monefy_widdcally/                           # Aplikasi Flutter / Dart
│   ├── android/                                # Konfigurasi dan build Android
│   ├── ios/                                    # Konfigurasi dan build iOS
│   ├── lib/                                    # Kode sumber utama Flutter
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── summary_calculator.dart     # Kalkulasi ringkasan keuangan
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   └── login_screen.dart           # Halaman login
│   │   │   ├── common/
│   │   │   │   ├── period_filter.dart          # Logika filter periode
│   │   │   │   ├── period_selector_bar.dart    # Bar pemilih periode
│   │   │   │   └── transaction_tile.dart       # Komponen item transaksi
│   │   │   ├── dashboard/
│   │   │   │   └── dashboard_screen.dart       # Halaman utama ringkasan
│   │   │   ├── history/
│   │   │   │   └── history_screen.dart         # Riwayat transaksi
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
│   │   │   │   │   └── settings_screen.dart    # Pengaturan aplikasi
│   │   │   │   └── manage_screen.dart          # Pusat pengelolaan data master
│   │   │   ├── stats/
│   │   │   │   └── stats_screen.dart           # Statistik & visualisasi
│   │   │   └── transactions/
│   │   │       ├── add_transaction_screen.dart # Form tambah transaksi
│   │   │       └── transaction_detail_screen.dart
│   │   └── main.dart                           # Entry point aplikasi Flutter
│   ├── test/
│   │   ├── smoke_test.dart                     # Smoke test
│   │   └── widget_test.dart                    # Widget test
│   ├── web/
│   │   ├── icons/                              # Ikon PWA / web
│   │   ├── drift_worker.dart                   # Worker Drift
│   │   ├── drift_worker.js                     # Hasil kompilasi worker JS
│   │   ├── favicon.png                         # Favicon web
│   │   ├── index.html                          # Template HTML Flutter Web
│   │   ├── manifest.json                       # Manifest aplikasi web
│   │   └── sqlite3.wasm                        # Binary SQLite WASM
│   ├── windows/                                # Konfigurasi dan build Windows desktop
│   ├── .gitignore                              # Aturan ignore khusus modul Flutter
│   ├── analysis_options.yaml                   # Aturan lint Dart/Flutter
│   ├── pubspec.lock                            # Kunci versi dependensi Dart
│   ├── pubspec.yaml                            # Definisi paket & dependensi Flutter
│   └── README.md                               # Dokumentasi modul Flutter
├── src/                                        # Kode sumber aplikasi web React + Vite
│   └── components/
│       └── MonthlyAnalysisView.tsx             # Tampilan analisis bulanan
├── .env.example                                # Contoh variabel lingkungan
├── .gitignore                                  # Aturan ignore root repository
├── flutter-preview-final.png                   # Pratinjau UI Flutter (final)
├── flutter-preview.png                         # Pratinjau UI Flutter
├── index.html                                  # Entry HTML aplikasi web
├── login-premium-after.png                     # Pratinjau halaman login (sesudah)
├── login-premium.png                           # Pratinjau halaman login (awal)
├── metadata.json                               # Metadata proyek / applet
├── package-lock.json                           # Kunci dependensi npm
├── package.json                                # Skrip & dependensi React + Vite
├── react-preview.png                           # Pratinjau UI React
├── README.md                                   # Dokumentasi utama repository
├── reference-preview.png                       # Referensi desain UI
├── run-check.png                               # Bukti pemeriksaan runtime
├── tsconfig.json                               # Konfigurasi TypeScript
└── vite.config.ts                              # Konfigurasi Vite
```

## Cara Menjalankan

### 1. Web App (React + Vite)
```bash
npm install
npm run dev
```
Untuk membuat build produksi:
```bash
npm run build
npm run preview
```

### 2. Aplikasi Flutter (`monefy_widdcally`)
```bash
cd monefy_widdcally
flutter pub get
flutter devices
flutter run -d chrome
```
- Ganti `-d chrome` menjadi `-d edge` atau `-d windows` sesuai target yang tersedia.
- Jika perintah `flutter` tidak dikenali di PowerShell, tambahkan direktori `bin` SDK Flutter ke `PATH` (contoh: `D:\flutter\bin`).
- Untuk menjalankan pengujian:
```bash
flutter test
```

## Konfigurasi Lingkungan & Keamanan
1. Salin `.env.example` menjadi `.env` pada direktori kerja lokal (jangan di-commit ke Git).
2. Isi variabel yang dibutuhkan seperti `GEMINI_API_KEY` dan `APP_URL` di file `.env` lokal atau pada secret/environment platform hosting.
3. Pastikan aturan `.gitignore` tetap mencakup `.env` dan `.env.*` agar kredensial tidak terekspos.
4. Jika pernah ada secret asli yang sempat masuk ke riwayat commit, lakukan rotasi kunci pada penyedia layanan terkait.

## Alur Kontribusi & Sinkronisasi Git
```bash
git status
git pull --rebase origin main
git add .
git commit -m "feat: describe your change"
git push origin main
```

## Catatan Pengembangan
- File gambar `*.png` di root berfungsi sebagai dokumentasi visual/pratinjau antarmuka; evaluasi kembali sebelum menjadikan repository publik agar ukuran riwayat tetap efisien.
- Pisahkan perubahan eksperimental di `_drifttest/` dan `_scaffold/` dari rilis utama bila diperlukan.
