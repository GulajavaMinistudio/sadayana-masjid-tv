# 🕌 Miqotul Khoir TV

![Platform: Android TV & Web PWA](https://img.shields.io/badge/platform-Android%20TV%20%7C%20Web%20PWA-green)
![Framework: Flutter](https://img.shields.io/badge/framework-Flutter-blue)
![Architecture: Clean Architecture](https://img.shields.io/badge/architecture-Clean%20Architecture-purple)
![Status: Production Ready](https://img.shields.io/badge/status-Production%20Ready-green)
![License: GPL v3](https://img.shields.io/badge/license-GPL%20v3-blue)
[![Get it on Google Play](https://img.shields.io/badge/Google%20Play-Get%20it%20on-black?logo=google-play&logoColor=white)](https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv&pli=1)
[![Web PWA Live](https://img.shields.io/badge/Web%20PWA-Live%20Demo-teal?logo=google-chrome&logoColor=white)](https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/)

Aplikasi **jam masjid digital** dan papan informasi jadwal sholat berbasis **Android TV** dan **Web PWA**. Dirancang untuk menggantikan jam jadwal sholat konvensional di masjid atau musala dengan tampilan yang indah dan mudah dibaca dari jarak jauh.

- 📱 **Aplikasi Android TV:** Tersedia di [Google Play Store](https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv&pli=1).
- 🌐 **Versi Web PWA (Smart TV / Desktop / Kiosk Browser):** Aktif dan dapat langsung dijalankan di [https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/](https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/).

Dirancang dengan prinsip **Offline-First** — cukup pilih lokasi masjid satu kali (tersimpan lokal di SQLite Android maupun SQLite WASM / IndexedDB browser), dan aplikasi ini menghitung jadwal sholat secara **presisi abadi** tanpa perlu terus terhubung ke internet. Kompatibel dengan **TV Android**, **TV Pintar (Smart TV Browser)**, **Kotak Dekoder**, serta **Mini-PC / Browser Kiosk**.

---

## ✨ Fitur Utama

### 🕐 Jadwal Sholat Real-Time (Offline)

- Kalkulasi astronomis menggunakan library `adhan-dart` — **100% offline**
- Mendukung 7 waktu sholat: **Subuh, Syuruq, Dhuha, Dzuhur, Ashar, Maghrib, Isya**
- Standar **Kemenag RI (SIHAT)** — Subuh 20°, Isya 18°, Ihtiyat bawaan +2 menit
- Koreksi Ketinggian Tempat (**DPL/Elevasi**) — akurasi Syuruq & Maghrib untuk kota dataran tinggi
- Koreksi manual (Ihtiyat) per waktu sholat (-30 s/d +30 menit)
- **Penanganan Jum'at** — label, durasi iqomah, dan durasi layar mati khusus hari Jumat
- Konversi tanggal Hijriah dengan adjustment manual (H-1 / H+1)

### 🔄 State Machine — 9 Mode Tampilan Otomatis

| State                    | Trigger                                                   | Tampilan                                                               |
| ------------------------ | --------------------------------------------------------- | ---------------------------------------------------------------------- |
| **Standby**              | Default                                                   | Jam besar, tanggal, jadwal sholat, running text                        |
| **Pre-Adzan**            | H-N menit sebelum waktu sholat (default 10, dapat diatur) | Countdown timer + highlight jadwal terkait                             |
| **Adzan**                | Waktu sholat tiba                                         | Visual "SAATNYA ADZAN"                                                 |
| **Iqomah**               | Setelah adzan selesai                                     | Countdown timer iqomah (durasi per sholat)                             |
| **Sholat**               | Timer iqomah habis                                        | Layar gelap / jam redup (OLED safe)                                    |
| **Slideshow Pengumuman** | Periodik sesuai interval                                  | Full-screen gambar pengumuman (maks 3 slot gambar)                     |
| **Jadwal Imam**          | Periodik sesuai interval                                  | Full-screen jadwal imam sholat hari ini (maks 10 imam, support Jum'at) |
| **Kata Mutiara**         | Periodik sesuai interval                                  | Full-screen ayat Al-Quran / Hadits terjemahan                          |
| **Mode Hemat Daya**      | Jam malam yang dikonfigurasi (cross-midnight support)     | Layar hitam, jam digital redup, info Subuh, anti burn-in drift         |

### 📺 Dioptimalkan untuk Android TV & Web Smart TV (PWA)

- **D-Pad Navigation First (Android TV)** — seluruh elemen interaktif dapat diakses dengan tombol arah remote TV & tombol OK/Select
- **Smart TV Browser & Cursor Ergonomics (Web PWA)** — dukungan drag pointer (`AppScrollBehavior`), `Scrollbar` interaktif, tombol gulir klik `▲`/`▼` khusus Web (`TvScrollableArea`) tanpa mengganggu fokus D-Pad, tombol toggle **Fullscreen** di kanan atas, serta pembatasan tombol `Escape` agar keluar fullscreen tidak membuka menu pengaturan secara tidak sengaja
- **Offline-First Web PWA** — penyimpanan lokal via SQLite WASM + IndexedDB (`sqflite_common_ffi_web`, termasuk gambar slideshow BLOB hingga 5 MB/slot) serta caching offline via custom Service Worker (`web/sw.js`) dengan silent background updates tanpa mengganggu layar saat countdown ibadah berjalan
- **Autoplay & Kiosk Readiness (Web)** — indikator aktivasi audio interaktif (`WebAudioUnlockBanner`), Screen Wake Lock API + recovery visibilitas tab, serta letterbox proporsional 16:9 (`WebViewportFrame`) + panduan orientasi landscape
- Resolusi 16:9 Landscape (1920×1080 FHD)
- Anti screen burn-in mechanism (gradient shift periodik)
- Minimum tap target 48×48 logical pixels (accessibility, termasuk pada layar 720p)

### 🎨 Islamic Glassmorphism Design

- Tema **Deep Emerald Green** dengan aksen **Gold/Amber**
- Efek glassmorphism (backdrop blur + semi-transparent)
- Typography menggunakan font **Poppins** (bundled offline di APK dan aset Web PWA, tanpa runtime fetch)
- Responsive UI dengan `flutter_screenutil`

### ⚙️ Setup Wizard & Settings

- **4-step first-run wizard**: Welcome → Identitas Masjid → Lokasi → Konfirmasi
- Pilih kota dari database **514 kota, 34 provinsi** Indonesia (pre-populated, termasuk data elevasi)
- Menu settings dengan **15 kategori**: Identitas Masjid, Koreksi Waktu (Ihtiyat), Durasi Iqomah,
  Pengaturan Dhuha, Durasi Tampilan, Alarm Tanda Waktu, Running Text, Keamanan (PIN),
  Informasi Kas, Kata Mutiara, Slideshow Pengumuman, Jadwal Imam Sholat, Mode Hemat Daya,
  Reset Data, Tentang Aplikasi
- Menu settings dilindungi PIN opsional (SHA-256)
- **Informasi Kas Masjid** — tampilkan saldo, pemasukan, pengeluaran di layar utama (opsional)
- **Alarm Tanda Waktu** — bunyi alarm otomatis beberapa detik sebelum Adzan dan/atau Iqomah
  (5–15 detik, konfigurasi independen untuk Pre-Adzan dan Pre-Iqomah)
- **Mode Hemat Daya Tengah Malam** — screensaver otomatis jam malam dengan anti burn-in drift,
  window waktu lintas tengah malam dapat dikonfigurasi
- Running text (marquee) yang dapat diedit

---

## 🏗️ Arsitektur

Proyek ini menggunakan **Clean Architecture** dengan layer yang terpisah jelas:

```text
lib/
├── bootstrap/         # Composition root bootstrap (IO/Desktop vs Web IndexedDB & telemetry)
├── core/              # Utilities, constants, theme system, platform interfaces
│   ├── platform/      # Platform-agnostic contracts & conditional IO/Web stubs
│   └── theme/         # Islamic colors, typography, ThemeData, AppScrollBehavior, TVSafeArea
├── data/              # SQLite models, repositories, data sources
│   ├── datasources/   # DatabaseHelper (v12), local data sources
│   ├── models/        # Data models (fromMap/toMap)
│   ├── repositories/  # Repository implementations
│   └── services/      # AudioAlertServiceImpl, file/BLOB storage & error reporter
├── domain/            # Business logic (pure Dart, zero Flutter/SQLite/Firebase/io/web imports)
│   ├── entities/      # Immutable domain entities (incl. 9-state DisplayState)
│   ├── errors/        # Typed domain errors (WebStorageUnavailableException, SlideshowStorageError)
│   ├── repositories/  # Abstract repository interfaces
│   ├── services/      # Abstract service interfaces
│   └── usecases/      # Business use cases
└── presentation/      # UI layer (zero dart:io & zero lib/data imports)
    ├── cubits/        # State management (Cubit)
    ├── pages/         # Screen layouts, Setup Wizard, Splash, Preview & Settings
    └── widgets/       # Reusable UI components (GlassmorphismCard, FocusableWidget, TvScrollableArea, Web banners)
```

### Prinsip Arsitektur

- **Dependency Rule** — outer layer depends on inner, never reverse (`lib/domain/` murni Dart, `lib/presentation/` 0 import `lib/data/` & `dart:io`, dijaga otomatis oleh `web_architecture_purity_test.dart`)
- **State Management** — Cubit (dari `flutter_bloc`)
- **Data Persistence** — SQLite offline-first (`sqflite` pada Android/Desktop, `sqflite_common_ffi_web` IndexedDB WASM pada Web), single source of truth
- **Repository Pattern** — abstraksi akses data via interface

---

## 📦 Tech Stack

| Kategori               | Package                                              | Kegunaan                                                |
| ---------------------- | ---------------------------------------------------- | ------------------------------------------------------- |
| **Framework**          | Flutter (Dart SDK ^3.11.0)                           | UI framework lintas platform (Android TV & Web PWA)     |
| **Database**           | `sqflite` + `sqflite_common_ffi_web`                 | SQLite lokal (Android) & IndexedDB SQLite WASM (Web)    |
| **Web Interop**        | `web`                                                | Fullscreen API, Screen Wake Lock & deteksi visibilitas  |
| **State Management**   | `flutter_bloc` / Cubit                               | Reactive state management                               |
| **Prayer Calculation** | `adhan`                                              | Kalkulasi astronomi waktu sholat                        |
| **Calendar**           | `hijri`                                              | Konversi tanggal Hijriah                                |
| **UI Scaling**         | `flutter_screenutil`                                 | Responsive UI (1920×1080 baseline)                      |
| **Typography**         | `google_fonts`                                       | Font Poppins (bundled offline, zero runtime fetch)      |
| **Running Text**       | `marquee`                                            | Horizontal scrolling marquee                            |
| **Formatting**         | `intl`                                               | Format tanggal & angka Rupiah (`id_ID`)                 |
| **Equality**           | `equatable`                                          | Value equality untuk domain entities                    |
| **Security**           | `crypto`                                             | SHA-256 PIN hashing                                     |
| **Audio & Media**      | `audioplayers`, `image_picker`, `path_provider`      | Alarm audio pre-adzan/pre-iqomah & manajemen slideshow  |
| **UI Components**      | `material_ui`                                        | Material UI widget wrapper konsisten                    |
| **Monitoring**         | `firebase_core`, `firebase_analytics`, `firebase_crashlytics` | Analytics `app_open` & crash reporting (non-critical path) |

---

## 📊 Status Implementasi

|   #   | Plan                         | Scope                                                                                                  | Status |
| :---: | ---------------------------- | ------------------------------------------------------------------------------------------------------ | :----: |
|  01   | Database Infrastructure      | DatabaseHelper, DDL, migration v1-v9, seed 514 kota                                                    |   ✅    |
|  02   | Data Layer                   | Entities, models, repositories, PIN hashing                                                            |   ✅    |
|  03   | Theme System                 | Colors, typography, ThemeData, ScreenUtil, TV safe area                                                |   ✅    |
|  04   | UI Components                | GlassmorphismCard, FocusableWidget, IslamicBackground, RunningText                                     |   ✅    |
|  05   | Prayer Calculation           | PrayerTime entities, CalculateUseCase, Kemenag SIHAT, DPL                                              |   ✅    |
|  06   | Prayer Cubit                 | PrayerTimeCubit, states, midnight timer                                                                |   ✅    |
|  07   | State Evaluation             | DisplayState classes (7 states), EvaluateUseCase                                                       |   ✅    |
|  08   | Display State Machine        | DisplayStateCubit, tick timer, power recovery                                                          |   ✅    |
|  09   | Setup Wizard Logic           | SetupWizardCubit, validation, step navigation                                                          |   ✅    |
|  10   | Setup Wizard UI              | 4 step pages, city picker, prayer preview                                                              |   ✅    |
|  11   | Settings Logic               | SettingsCubit, auto-save, PIN management                                                               |   ✅    |
|  12   | Settings UI                  | Menu pages, DPadStepper, PinInput, 13 categories                                                       |   ✅    |
|  13   | Main Display UI              | 7 layout states, AnimatedSwitcher, D-Pad menu access                                                   |   ✅    |
|   —   | Kemenag Method Fix           | Ganti MUIS → SIHAT, fix ihtiyat bawaan +2 menit                                                        |   ✅    |
|   —   | Elevation/DPL                | Koreksi ketinggian tempat untuk akurasi Maghrib/Syuruq                                                 |   ✅    |
|   —   | Jum'at Handling              | Label dinamis, durasi layar & iqomah khusus Jum'at                                                     |   ✅    |
|   —   | Treasury/Kas Masjid          | Widget informasi saldo kas di Standby Layout                                                           |   ✅    |
|   —   | Rebranding                   | SMD → Miqotul Khoir TV, seluruh dokumen & kode                                                         |   ✅    |
|   —   | Kata Mutiara Islam           | WisdomQuoteState (state ke-6), katalog 11 item Quran & Hadits, Settings UI, preview page               |   ✅    |
|   —   | Mode Hemat Daya Tengah Malam | MidnightStandbyState (state ke-7), screensaver, anti burn-in, window konfigurasi cross-midnight        |   ✅    |
|   —   | Alarm Tanda Waktu            | Audio alert pre-adzan & pre-iqomah, AudioAlertService (DIP), konfigurasi 5–15 detik                    |   ✅    |
|   —   | Slideshow Pengumuman         | SlideshowAnnouncementState, 3 slot gambar, manajemen file lokal, Settings UI, migrasi v10              |   ✅    |
|   —   | Jadwal Imam Sholat           | ImamScheduleState (state ke-9), tabel imams+imam_schedules, FK enforcement, Settings CRUD, migrasi v11 |   ✅    |
|   —   | **Flutter Web Offline-First PWA** | `lib/bootstrap/`, `sqflite_common_ffi_web`, migrasi v12 (`slideshow_image_blobs`), custom `web/sw.js` silent updates, Fullscreen/Audio/Viewport ergonomics, deploy GitHub Pages |   ✅    |
|   —   | **Smart TV Cursor & Scroll Ergonomics** | `AppScrollBehavior` mouse-drag, `TvScrollableArea` (`▲`/`▼` Web-only + `Scrollbar`), picker auto-jump (`640.w` / `76.h`), sidebar & 15 Settings sections |   ✅    |

> **Legend**: ✅ Completed

### Test Coverage & Quality Gates

- **Total Tests:** **666 / 666** passing di **80** file test (`flutter test --reporter=expanded`, nol skip) — mencakup Data/SQLite, Domain Use Cases, Prayer & State Machine Cubits, Widgets, Setup Wizard, Settings (15 kategori), serta `web_architecture_purity_test.dart` dan `app_version_consistency_test.dart`.
- **Static Analysis:** `dart analyze` = **0 errors, 0 warnings, 0 infos (`No issues found!`)**.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (Dart SDK `^3.11.0`)
- Android Studio / VS Code
- Android TV emulator / perangkat fisik, **atau** browser Chromium/Chrome/Edge untuk menjalankan & men-debug versi Web PWA

### Instalasi & Menjalankan Lokal

```bash
# Clone repository
git clone https://github.com/GulajavaMinistudio/sadayana-masjid-tv.git
cd sadayana-masjid-tv

# Install dependencies
flutter pub get

# Run analyzer & full test suite
dart analyze
flutter test --reporter=expanded

# Run di Android TV emulator / perangkat
flutter run

# Run versi Web di browser lokal (debug hot-reload)
flutter run -d chrome
```

### Build & Preview Versi Web PWA (GitHub Pages Subpath)

Versi Web di-deploy secara aktif di **`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`** menggunakan **CanvasKit JS** dan custom Service Worker (`web/sw.js`):

```bash
# 1. Build production Web PWA untuk subpath GitHub Pages
flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"

# 2. Preview hasil build production secara lokal (port 8080, subpath /miqotul-khoir-tv-masjid-web/)
dart run tools/serve_web_subpath.dart

# 3. Mode Kiosk 24/7 (opsional untuk Mini-PC / Raspberry Pi agar autoplay alarm aktif tanpa klik awal)
chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/
```

Untuk panduan lengkap sinkronisasi SQLite WASM, bump `CACHE_VERSION` Service Worker, pembatasan API Key Firebase di Google Cloud Console (`ADR-0006`), dan penyalinan `build/web/` ke repositori deployment, lihat [`docs/how-to/flutter-web-pwa-guide.md`](docs/how-to/flutter-web-pwa-guide.md).

---

## 📁 Dokumentasi

| Dokumen                                                                    | Deskripsi                                                                      |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| [`Product_Requirement_Document.md`](Product_Requirement_Document.md)       | PRD lengkap dengan functional & non-functional requirements                    |
| [`CONTEXT.md`](CONTEXT.md)                                                 | Glosarium istilah domain kanonik (`20` istilah resmi & larangan sinonim)       |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)                             | Peta arsitektur kanonik: topologi, seams, invariant & baseline quality ratchet |
| [`docs/how-to/flutter-web-pwa-guide.md`](docs/how-to/flutter-web-pwa-guide.md) | Panduan langkah demi langkah build, preview & deploy Web PWA ke GitHub Pages |
| [`docs/DEVELOPMENT_WORKFLOW.md`](docs/DEVELOPMENT_WORKFLOW.md)             | Panduan Git workflow, testing, build APK/Web, dan release runbook (§4.5)       |
| [`docs/SPECIFICATION_OVERVIEW.md`](docs/SPECIFICATION_OVERVIEW.md)         | Overview technical specifications                                              |
| [`docs/ARCHITECTURE_PATTERNS.md`](docs/ARCHITECTURE_PATTERNS.md)           | State machine, offline-first, timer patterns                                   |
| [`docs/UI_UX_GUIDE.md`](docs/UI_UX_GUIDE.md)                               | Android TV design, ScreenUtil, glassmorphism                                   |
| [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md)                           | Testing strategies (SQLite, Cubit, widget)                                     |
| [`docs/adr/`](docs/adr/)                                                   | Architecture Decision Records (`ADR-0001` s.d. `ADR-0006`)                     |
| [`plan/README.md`](plan/README.md)                                         | Index implementation plans                                                     |

---

## 🎯 Target Users

- **Admin DKM (Primary Operator)** — Mengatur jadwal sholat dan konten via remote TV
- **Jamaah (Viewer)** — Melihat waktu sholat, iqomah, dan informasi masjid

---

## 🫶 Dukung Pengembangan

Jika kamu menyukai aplikasi ini dan ingin tetap berlanjut pengembangannya,
silahkan donasi seikhlasnya melalui Saweria berikut ini.

<a href="https://saweria.co/GulajavaMinistudio" target="_blank">
  <img src="assets/images/saweria_png_yellow.png" alt="QR Code Donasi Saweria - Gulajava Ministudio" width="280">
</a>

[☕ Donasi via Saweria — saweria.co/GulajavaMinistudio](https://saweria.co/GulajavaMinistudio)

---

## 📄 License

Proyek ini dilisensikan di bawah **GNU General Public License v3.0 (GPL-3.0)**.

Artinya Anda bebas untuk:
- ✅ Menggunakan, mempelajari, dan memodifikasi kode ini
- ✅ Mendistribusikan ulang kode ini
- ✅ Menggunakan untuk keperluan komersial

Dengan syarat:
- 📋 Kode turunan (modifikasi) **wajib** dilisensikan dengan GPL v3 juga
- 📋 Source code wajib tersedia / open source

Lihat file [LICENSE](LICENSE) untuk teks lengkap lisensi.
