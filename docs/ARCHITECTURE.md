---
goal: Repository Architecture and Clean Architecture Seams Documentation
date_created: 2026-10-15
last_updated: 2026-12-10
status: 'Active'
tags: ["architecture", "clean-architecture", "polya-topography", "system-map"]
---
<!-- markdownlint-disable -->

# Repository Architecture Documentation

![Status: Active](https://img.shields.io/badge/status-active-brightgreen)

This document serves as the canonical architectural map of the repository. It outlines the system topology, Clean Architecture seams, directory responsibilities, and module constraints to assist developers and AI agents in navigating and maintaining the codebase safely.

---

## 1. Executive Overview & Domain Context

- **System Purpose:** Miqotul Khoir TV (MKT) is an offline-first mosque digital signage application for **Android TV** and **Smart TV / Desktop Web Browsers (PWA)**. It computes astronomical prayer times with zero internet dependency (Kemenag RI / SIHAT standard with elevation correction), operates a 9-state automatic display machine, and ships a 4-step setup wizard plus a PIN-protected 15-category settings menu supporting both D-Pad remote navigation and Web Smart TV cursor-mode scroll ergonomics. Primary users: DKM administrators (operators) and congregation (viewers).
- **Domain Ubiquitous Language:** The canonical glossary lives in [`CONTEXT.md`](../CONTEXT.md) — 20 terms across 3 groups (Prayer Schedule, Display Features, Mosque Administration), each carrying strict `_Avoid:_` synonym rules that MUST be honoured in code, specs, and user-facing copy. Key concepts: Prayer Time (Subuh, Syuruq, Dhuha, Dzuhur, Ashar, Maghrib, Isya), Pre-Adzan, Adzan, Iqomah, Sholat, Ihtiyat (time correction), Elevation / DPL, Jum'at handling, Display State, Wisdom Quote, Slideshow Announcement, Imam Schedule (imam & khatib), Midnight Standby (power saving), Treasury (Kas Masjid), Running Text.
- **Target Environments:** Android TV / Smart TV / set-top boxes (primary; published on Google Play as `gulajava.mini.miqotul_khoir_tv`, GPL-3.0) and an Offline-First Flutter Web PWA (CanvasKit JS + IndexedDB-backed SQLite WASM) deployed on GitHub Pages at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`. The in-app version is the **single source of truth** `pubspec.yaml` `version:` field, resolved at compile time through [`lib/core/app_version.dart`](../lib/core/app_version.dart) (`AppVersion`) — it is intentionally never restated as a literal here. Windows/Linux/macOS desktop is also supported at runtime via SQLite FFI for development and testing.

---

## 2. High-Level Tech Stack & Tooling

| Dimension | Technologies / Tools | Configuration Files |
| :--- | :--- | :--- |
| **Primary Language(s)** | Dart (SDK `^3.11.0`); Kotlin (Android host layer, JVM target 17) | `pubspec.yaml`, `android/app/build.gradle.kts` |
| **Core Frameworks** | Flutter `3.50.2` stable (Material); `flutter_bloc` `^9.1.2` (Cubit); `flutter_screenutil` `^5.9.3` (1920×1080 baseline); `google_fonts` `^9.0.0` (Poppins bundled offline) | `pubspec.yaml`, `lib/core/theme/` |
| **Persistence / Storage** | SQLite via `sqflite` `^2.4.6` (IO), `sqflite_common_ffi` `^2.4.7` (desktop), and `sqflite_common_ffi_web` `^1.3.2` (IndexedDB SQLite WASM on Web) — schema v12, 6 tables; `path_provider` `^2.1.6` app-directory storage (IO) / BLOB storage (Web); bundled JSON seed assets | `lib/data/datasources/database_helper.dart`, `assets/data/`, `web/sqlite3.wasm` |
| **Domain Calculation** | `adhan` `^2.0.0+1` (astronomical prayer times); `hijri` `^3.0.1` (Hijri calendar); `intl` `^0.20.3` (`id_ID` formatting); `crypto` `^3.0.8` (SHA-256 PIN hashing) | `pubspec.yaml` |
| **Audio, Media & Web** | `audioplayers` `^6.8.1` + `audioplayers_android_exo` `^0.1.4` (pre-adzan/pre-iqomah alerts); `image_picker` `^1.2.4` (slideshow images); `marquee` `^2.3.0` (running text); `web` `^1.1.2` (Web browser JS interop) | `pubspec.yaml`, `assets/sound/`, `lib/core/platform/` |
| **External SaaS** | Firebase Core `^5.2.0` + Analytics `^13.1.0` + Crashlytics `^6.1.0` (project `mqotulkhoir7`; monitoring only, off the critical path; Crashlytics IO-only) | `firebase.json`, `lib/firebase_options.dart`, `docs/adr/0006-*` |
| **Build & Packaging** | Android: Flutter + Gradle Kotlin DSL (`compileSdk 37`, `minSdk 24`, `targetSdk 37`, multiDex, release signing); Web: CanvasKit JS (`--pwa-strategy=none`, `--base-href /miqotul-khoir-tv-masjid-web/`) | `android/app/build.gradle.kts`, `web/`, `docs/adr/0004-*` |
| **Testing Harnesses** | `flutter_test`, `bloc_test` `^10.0.1`, `mocktail` `^1.0.5`, `sqflite_common_ffi` `^2.4.7` (in-memory SQLite), `fake_async` `^1.3.3` — 80 test files / 666 tests under `test/` | `test/`, `pubspec.yaml` |
| **Linter & Formatters** | `flutter_lints` `^6.0.0` (recommended Flutter preset; no custom rule overrides) | `analysis_options.yaml` |

> [!NOTE]
> **Desktop SQLite FFI packaging note:** `pubspec.yaml` currently declares `sqflite_common_ffi: ^2.4.7` under `dependencies:` (alongside `sqflite_common_ffi_web: ^1.3.2`), so `dart analyze` reports **0** `depend_on_referenced_packages` infos. Earlier Android-only APK sizing history (**41.24 → 42.89 MB (+1.65 MB)** when `sqlite3` `code_assets` bundles `libsqlite3.so`) is preserved in §8.4 `EX-005` for future APK size audits.

---

## 3. Pólya's Topological Map ("Draw a Figure")

*Pólya Heuristic (How to Solve It, p. 99): "Draw a figure... to find a lucid representation for your nongeometrical problem is an important step."*

### 3.1 C4 / High-Level System Container Topology

```text
┌────────────────────────────────────────────────────────────────────────────┐
│ RUNTIME HOSTS — Android TV (Primary IO) · Smart TV / Browser Web PWA       │
│ D-Pad + cursor scroll ergonomics · 1920×1080 16:9 · 100% offline runtime   │
└────────────────────────────────────────────────────────────────────────────┘
                                    │  PlatformBootstrap (IO vs Web WASM)
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│ PRESENTATION — lib/presentation/           [Interface Adapters]            │
│ Cubits: PrayerTime · DisplayState (1s tick) · Settings (global)            │
│         SetupWizard · SlideshowSection · ImamSchedule (page-scoped)        │
│ Pages:  Splash ▶ SetupWizard (4 steps) ▶ MainDisplay (9 layouts)           │
│         15 settings sections · TvScrollableArea · AppScrollBehavior        │
│ Web UI: WebViewportFrame · WebPortraitGuidanceOverlay · MemorySlideshow    │
└────────────────────────────────────────────────────────────────────────────┘
                                    │  depends on abstract ports (DIP)
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│ DOMAIN CORE — lib/domain/         [Entities · Use Cases · Ports]           │
│ 13 Entities (Equatable) · sealed DisplayState hierarchy = 9 states         │
│ 2 Use Cases: CalculatePrayerTimes · EvaluateDisplayState (pure)            │
│ 9 Ports: 6 Repository interfaces + 3 Service interfaces                    │
└────────────────────────────────────────────────────────────────────────────┘
                                    │  implements ports (DIP)
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│ DATA ADAPTERS — lib/data/         [Adapters · Frameworks & Drivers]        │
│ 6 Repository Impls ▶ 6 Local Data Sources ▶ DBHelper "miqotul_khoir.db" v12│
│ 3 Service Impls: AudioAlert · ErrorReporting · SlideshowStorage (IO/BLOB)  │
│ Seed assets: cities.json (514) · wisdom_quotes.json (11) · Poppins         │
└────────────────────────────────────────────────────────────────────────────┘

Outbound (monitoring, non-critical path): Firebase Analytics (IO+Web) / Crashlytics (IO)
Composition root: lib/bootstrap/ + lib/main.dart — RepositoryProvider ×10 · BlocProvider ×3
```

### 3.2 Domain Display State Machine (9 States)

`DisplayStateCubit` evaluates the active display state every 1 second (`Timer.periodic`) by invoking `EvaluateDisplayStateUseCase` — a pure function whose first matching time window wins (deterministic priority order, source: `lib/domain/usecases/evaluate_display_state_use_case.dart`):

```text
  1. Prayer phases     per obligatory prayer, from DailyPrayerTimes:
                       Standby ▶ Pre-Adzan (H-N min) ▶ Adzan ▶ Iqomah ▶ Sholat
  2. Midnight Standby  optional power-saving window (cross-midnight)
  3. Slideshow         optional announcement image rotation (3 slots)
  4. Imam Schedule     optional imam/khatib schedule of the day
  5. Wisdom Quote      optional Quran/Hadith quote rotation
  6. Standby           fallback resting layout
```

Sealed class hierarchy in `lib/domain/entities/display_state.dart`:
`StandbyState` · `PreAdzanState` · `AdzanState` · `IqomahState` · `SholatState` · `SlideshowAnnouncementState` · `ImamScheduleState` · `WisdomQuoteState` · `MidnightStandbyState`.

---

## 4. Clean Architecture Seams & Component Boundaries

*Dependency Rule: Source code dependencies MUST point inwards toward high-level business policies.*

```text
Entities (Domain Layer)
   └── Pure business logic, value objects, and domain invariants (Zero external dependencies)
Use Cases (Application Layer)
   └── Workflow orchestration, transaction boundaries, input/output ports
Interface Adapters (Controllers, Gateways, Presenters)
   └── HTTP controllers, repository implementations, external client adapters
Frameworks & Drivers (DB, Web Server, UI Runtimes)
   └── Web frameworks, ORM drivers, cloud SDKs, third-party libraries
```

### 4.1 Layer Breakdown

- **Domain Layer — `lib/domain/`:**
  - Contains: 13 entities (incl. the sealed `DisplayState` hierarchy), `WebStorageUnavailableException`, 6 abstract repository interfaces, 3 abstract service interfaces (`AudioAlertService`, `SlideshowFileStorageService`, `ErrorReportingService`), and 2 use cases (`CalculatePrayerTimesUseCase`, `EvaluateDisplayStateUseCase`).
  - Invariant: pure Dart only — imports limited to `dart:*`, `equatable`, `intl`, and the pure-Dart astronomy libraries `adhan`/`hijri`. Zero Flutter, SQLite, Firebase, `dart:io`, `dart:js_interop`, or `package:web` imports (verified by `test/analysis/web_architecture_purity_test.dart`).
- **Use Cases — `lib/domain/usecases/`:**
  - `CalculatePrayerTimesUseCase` depends only on the `SettingsRepository` port; `EvaluateDisplayStateUseCase` is a pure function over `DateTime`, `DailyPrayerTimes`, `TransitionConfig`, and content lists.
  - Invariant: orchestrates domain rules without touching delivery mechanisms.
- **Core Platform & UI Primitives — `lib/core/` (`theme/`, `platform/`, `app_version.dart`):**
  - Contains Islamic glassmorphism theme tokens, TV safe area, `AppVersion` seam, and 3 Web/IO conditional platform seams (`ScreenWakeLockService`, `FullscreenService`, `AudioUnlockController` with `{_stub,_io,_web}` variants).
  - Invariant: Flutter SDK only (+ `dart:js_interop` / `package:web` isolated inside `lib/core/platform/*_web.dart`); **zero** imports of `lib/domain/`, `lib/data/`, or `lib/presentation/` (verified).
- **Interface Adapters — `lib/data/repositories/`, `lib/data/models/`, `lib/data/datasources/`, and `lib/presentation/cubits/`:**
  - Repository implementations map SQLite rows ↔ domain entities (`fromMap`/`toMap`); local data sources own the query surface (shared cleanly between IO SQLite and Web IndexedDB WASM); Cubits act as presenters converting domain state into UI states.
  - Invariant: `lib/presentation/` must never import `lib/data/`, `dart:io`, or conditional imports directly (verified by `test/analysis/web_architecture_purity_test.dart`); `lib/data/` must never import `lib/presentation/` or `lib/core/`. All wiring happens at the composition root.
- **Frameworks & Drivers — `lib/data/services/`, `web/`, `android/`:**
  - `DatabaseHelper` (SQLite singleton, schema v12 with additive `slideshow_image_blobs`, platform-aware DB path resolver); `AudioAlertServiceImpl` (injectable `ErrorReportingService` + `onAutoplayBlocked` callback); factory triads (`error_reporting_service_factory*`, `slideshow_file_storage_service_factory*` selecting filesystem IO vs. Web BLOB adapter); Web PWA host (`web/` with `index.html`, `manifest.json`, silent-update `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`); Android host project.
- **Composition Root Tier — `lib/bootstrap/` + `lib/main.dart`:**
  - `lib/bootstrap/` (`platform_bootstrap_{contract,factory_stub,factory_io,factory_web}.dart`) isolates `Platform.*`, `sqflite_common_ffi` vs. `sqflite_common_ffi_web`, orientation lock, Firebase/Crashlytics setup, and deferred post-first-frame Web Firebase Analytics (`5s` offline-safe timeout). Allowed to import across all layers and platform SDKs, and **imported exclusively by `lib/main.dart`** (verified by `test/analysis/web_architecture_purity_test.dart`).
  - `lib/main.dart` runs `createPlatformBootstrap().initialize()`, wraps the UI tree in `WebViewportFrame` → `ScreenUtilInit` → `MaterialApp(builder: WebPortraitGuidanceOverlay)`, wires all data sources, repositories, services, and 3 global `BlocProvider`s, and registers 10 `RepositoryProvider`s (7 data/storage ports + 3 `lib/core/platform/` services). `SetupWizardCubit`, `SlideshowSectionCubit`, and `ImamScheduleCubit` remain page-scoped inside their own pages.

---

## 5. Data Flow Lifecycle & Core Invariants

### 5.1 Standard Request/Execution Flow

1. **App Bootstrap (cold start)** — `main()` executes in order: Flutter binding → `GoogleFonts.config.allowRuntimeFetching = false` → `intl` `id_ID` locale → `createPlatformBootstrap().initialize()` (IO: desktop SQLite FFI + DB warm-up + landscape lock + Firebase + Crashlytics; Web: `databaseFactoryFfiWeb` SQLite WASM + DB warm-up + offline-safe Firebase init) → `runApp(MiqotulKhoirApp(...))` → post-first-frame `bootstrap.startTelemetry()`.
2. **Initial Routing (first-run gate)** — `SplashPage` waits 2 s for branding, then reads `SettingsRepository.isFirstRun()`: first run (or read failure) routes to `SetupWizardPage`; otherwise it reloads `SettingsCubit` from the database and routes to `MainDisplayPage`.
3. **Dependency Wiring** — 10 `RepositoryProvider`s (7 data/storage ports + 3 `lib/core/platform/` services) feed use cases and 3 global Cubits owned by `_MiqotulKhoirAppState` (surviving `ScreenUtilInit` viewport resizes / fullscreen toggles); page-scoped Cubits are created inside feature pages.
4. **Prayer-Time Calculation** — `PrayerTimeCubit` → `CalculatePrayerTimesUseCase` → `SettingsRepository` (SQLite) → astronomical calculation via `adhan` + `hijri` → manual ihtiyat corrections and elevation (DPL) applied → `DailyPrayerTimes` emitted; refreshed by a midnight timer.
5. **Display State Loop** — `DisplayStateCubit` ticks every 1 s → `EvaluateDisplayStateUseCase.evaluate(now, dailyPrayerTimes, transitionConfig, ...)` applies the priority order from §3.2 → one of 9 sealed states is emitted → `MainDisplayPage` switches to the matching layout.
6. **Persistence Flow** — Cubit → repository port → repository implementation → local data source → `sqflite` / `sqflite_common_ffi_web` (transactions; foreign keys enforced via `PRAGMA foreign_keys = ON`).
7. **Media, File & Audio Flow** — slideshow images are stored in app-document files on IO or SQLite BLOBs (`slideshow_image_blobs`, capped at `5 MB` per slot) on Web, linked via `slideshow_images` metadata rows and hydrated into `StoredSlideshowImage`; alert audio plays bundled `assets/sound/` files, integrating `AudioUnlockController` on Web browsers with autoplay restrictions.
8. **Observability** — `ErrorReportingService` delegates fatal framework and uncaught async errors to Crashlytics on IO (and safe no-op on Web); Analytics only logs `app_open` after the first frame (non-blocking, with a 5 s offline-safe timeout on Web).

### 5.2 Architectural Invariants

| ID | Invariant | Enforcement / Evidence |
| :--- | :--- | :--- |
| INV-001 | **Dependency Rule** — `lib/domain/` is pure Dart | Verified: domain imports only `dart:*`, `equatable`, `intl`, `adhan`, `hijri`; zero Flutter/SQLite/Firebase imports |
| INV-002 | **Presentation never imports `lib/data/`** | Verified by import scan; `lib/main.dart` is the only wiring point (DIP) |
| INV-003 | **Data never imports `lib/presentation/`** | Verified by import scan |
| INV-004 | **Ports are the only cross-boundary contract** | 6 repository + 3 service abstract interfaces (`AudioAlertService`, `SlideshowFileStorageService`, `ErrorReportingService`) live in `lib/domain/` |
| INV-005 | **Async Cubit lifecycle safety** | Convention after the `emit-after-close` incident: `if (isClosed) return;` before every post-`await` `emit()` — **31 guards across all 6 Cubits** (8 `ImamScheduleCubit`, 11 `SlideshowSectionCubit`, 7 `SettingsCubit`, 2 `SetupWizardCubit`, 2 `PrayerTimeCubit`, 1 `DisplayStateCubit`); 29 were added by the 2026-06-20 remediation, 2 pre-date it in `PrayerTimeCubit` (the reference implementation) |
| INV-006 | **100% offline runtime** | Fonts, cities, quotes, and sounds are bundled; no runtime network fetch; Firebase is non-blocking and not required for any feature |
| INV-007 | **Database integrity & versioning** | `_databaseVersion = 12` with sequential `if (oldVersion < N)` migrations (additive `slideshow_image_blobs` table on v12); FK enforcement on; `settings` is a singleton row (`CHECK (id = 1)`) |
| INV-008 | **TV-safe & Web cursor-ergonomic rendering** | ScreenUtil baseline 1920×1080 (`.sp/.w/.h/.r` everywhere); landscape lock / 16:9 `WebViewportFrame`; minimum 48×48 logical-pixel targets; `AppScrollBehavior` (touch + mouse drag) + `TvScrollableArea` (Web `▲`/`▼` controls + `Scrollbar`); anti burn-in (dimmed Sholat screen, Midnight drift) |
| INV-009 | **Timer lifecycle symmetry** | Every timer started by a Cubit (tick timers, countdowns) is cancelled in `close()`/`dispose()`; `PrayerTimeCubit` is the reference implementation |

---

## 6. Directory Tree Map & Responsibilities

### 6.1 Repository Topography

```text
[Project Root]
├── lib/                             # 151 Dart files total
│   ├── bootstrap/                   # 5 files: Composition-root platform factories (IO vs Web WASM/Firebase)
│   ├── core/app_version.dart        # Build-identity seam over the compile-time FLUTTER_BUILD_NAME/NUMBER dart-defines (pubspec.yaml = single source of truth)
│   ├── core/platform/               # 12 files: Web/IO conditional seams (WakeLock, Fullscreen, AudioUnlock)
│   ├── core/theme/                  # 5 files: Islamic colors, typography, ThemeData (scrollbarTheme), AppScrollBehavior, TV safe area
│   ├── data/                        # 31 files
│   │   ├── datasources/             # DatabaseHelper singleton v12 (6 tables) + 6 local data sources
│   │   ├── models/                  # 6 SQLite row models (fromMap/toMap)
│   │   ├── repositories/            # 6 port implementations
│   │   └── services/                # 12 files: AudioAlert, ErrorReporting (IO + Web) & SlideshowFileStorage (IO + Web BLOB)
│   ├── domain/                      # 25 files
│   │   ├── entities/                # 13 Equatable entities (incl. 9-state sealed DisplayState)
│   │   ├── errors/                  # WebStorageUnavailableException (pure Dart)
│   │   ├── repositories/            # 6 abstract ports
│   │   ├── services/                # 3 abstract ports (AudioAlert, SlideshowFileStorage, ErrorReporting)
│   │   └── usecases/                # CalculatePrayerTimes, EvaluateDisplayState
│   ├── presentation/                # 70 files
│   │   ├── cubits/                  # 15 files: 6 Cubits (3 global + 3 page-scoped) + states
│   │   ├── pages/                   # 35 files: Splash, MainDisplay (9 layouts), SetupWizard, Settings (15 sections)
│   │   └── widgets/                 # 20 files: TV + Web widgets (TvScrollableArea, WebViewportFrame, banners, memory-image)
│   ├── firebase_options.dart        # Generated FlutterFire configuration (see ADR-0006)
│   └── main.dart                    # Composition root + app bootstrap
├── test/                            # 80 test files (666 tests) mirroring lib/ + architecture & Kemenag guards
│   ├── analysis/                    # Kemenag SIHAT, AppVersion & Web import-purity guards
│   ├── bootstrap/                   # PlatformBootstrap contract & Web telemetry fallback tests
│   ├── core/ · data/ · domain/ · presentation/   # Mirror of lib/ layers
│   └── preview_test.dart · widget_test.dart      # Root-level smoke tests
├── assets/                          # data (JSON), fonts (Poppins ×5), images, sound
├── android/                         # Android TV host project (Gradle Kotlin DSL)
├── web/                             # Static PWA host (index.html, flutter_bootstrap.js, manifest.json, sw.js, .nojekyll, sqlite3.wasm, sqflite_sw.js, icons)
├── spec/                            # 6 technical specifications (SDLC history)
├── plan/                            # Feature / bugfix implementation plans
├── docs/                            # Guides + specs + plans + this architecture map
│   ├── adr/                         # Architecture Decision Records (0001–0006)
│   └── how-to/                      # Operational guides (flutter-web-pwa-guide.md)
├── tools/                           # Seed scripts, codemods & local Web subpath server (serve_web_subpath.dart)
├── landingpage/                     # Static HTML promo & user-guide pages
├── .agents/ · .commandcode/         # AI-agent SDLC toolkit (skills, rules, instructions)
└── [root files]                     # pubspec.yaml, analysis_options.yaml, firebase.json, AGENTS.md, README.md, ...
```

### 6.2 Directory Responsibilities Matrix

| Directory / Module | Primary Purpose | Clean Architecture Layer | Allowed Dependencies | Rules & Constraints |
| :--- | :--- | :--- | :--- | :--- |
| `lib/bootstrap/` | Platform initialization (`Platform.*`, SQLite FFI vs Web WASM, orientation lock, Firebase + deferred Web telemetry) | Composition Root | All `lib/` layers, `firebase_*`, `sqflite_common_ffi*`, `flutter` | **Imported exclusively by `lib/main.dart`** (verified by `test/analysis/web_architecture_purity_test.dart`); hides all `Platform.*` branching from domain/presentation |
| `lib/domain/` | Entities, errors, use cases & ports | Entities + Use Cases (Core) | Pure Dart (`equatable`, `intl`, `adhan`, `hijri`) | Zero Flutter, SQLite, Firebase, `dart:io`, `dart:js_interop`, or `package:web` imports (verified); no dependency on outer layers |
| `lib/data/` | SQLite, file/BLOB & audio/reporting adapters | Interface Adapters + Frameworks & Drivers | `lib/domain/`, `sqflite*`, `path_provider`, `audioplayers`, `image_picker`, `firebase_crashlytics` (IO only via conditional factory) | Implements domain ports; must not import `lib/presentation/` or `lib/core/` (verified) |
| `lib/presentation/` | Cubits, pages, widgets | Interface Adapters (presenters) | `lib/domain/`, `lib/core/`, `flutter_bloc`, ScreenUtil | **Zero `dart:io`, zero conditional imports, zero `lib/data/` imports** (verified); feature pages use page-scoped Cubits |
| `lib/core/` | Islamic theme tokens, TV sizing helpers, `AppScrollBehavior`, `AppVersion` seam, and conditional Web/IO platform services (`platform/`) | Shared UI & Platform Primitives | Flutter SDK (+ `dart:js_interop` / `package:web` inside `platform/*_web.dart` only) | Zero `data`/`domain`/`presentation` imports (verified); `pubspec.yaml` is the single source of truth for in-app version resolved via `AppVersion` |
| `test/` | Automated suites mirroring `lib/` | Verification | All layers + `bloc_test`, `mocktail`, `sqflite_common_ffi`, `fake_async` | In-memory SQLite for repository tests; mirrors `lib/` layer-for-layer (`test/{bootstrap,core,data,domain,presentation}`) plus `test/analysis/` |
| `web/` | Static Offline-First PWA host (CanvasKit JS target under subpath `/miqotul-khoir-tv-masjid-web/`) | Frameworks & Drivers | Static Web assets (`index.html`, `flutter_bootstrap.js`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`, icons) | Zero COOP/COEP assumption; relative `./` asset paths; silent background SW update (`D-005`) |
| `assets/` | Seed JSON, fonts, images, alert sounds | Resources | — | `cities.json` (514 records) · `wisdom_quotes.json` (11 catalog) · Poppins ×5 weights bundled for offline use · 1 alert sound |
| `spec/` · `plan/` | SDLC artifacts (specs, plans) | Documentation | — | Historical documents may drift from code; code is the source of truth |
| `docs/` | Architecture map, ADRs, guides | Documentation | — | `ARCHITECTURE.md` (this file) is the canonical topology; `adr/` holds Accepted decision records; `how-to/` holds Web PWA guides |
| `tools/` | Seed scripts, codemods, and local Web subpath verification server (`serve_web_subpath.dart`) | Tooling | — | Not part of the shipped application |
| `landingpage/` | Static HTML promo & user-guide pages | Auxiliary | — | `index.html`, `panduan.html` + assets |
| `android/` | Android TV host project | Frameworks & Drivers | — | LEANBACK launcher; `compileSdk 37` / `minSdk 24` / `targetSdk 37`; Firebase Gradle plugins |

---

## 7. Key Configuration Files & Entry Points

- **App Initialization:** `lib/main.dart` + `lib/bootstrap/platform_bootstrap.dart` — bootstrap order: Flutter binding → Google Fonts offline lock → `intl` `id_ID` locale → `createPlatformBootstrap().initialize()` (IO: desktop SQLite FFI + DB warm-up + landscape lock + Firebase/Crashlytics; Web: `databaseFactoryFfiWeb` SQLite WASM + DB warm-up + offline-safe Firebase init) → `runApp` → post-frame `bootstrap.startTelemetry()`.
- **Routing / First-Run Gate:** `lib/presentation/pages/splash_page.dart` — 2 s branding delay, `isFirstRun()` check, error fallback to the setup wizard.
- **Database / Migrations:** `lib/data/datasources/database_helper.dart` — v12, sequential `if (oldVersion < N)` chain, platform-aware path (`getDatabasesPath()` on IO vs. `'miqotul_khoir.db'` on Web IndexedDB), tables: `settings` (singleton), `cities` (seeded), `slideshow_images`, `slideshow_image_blobs`, `imams`, `imam_schedules`; indexes `idx_cities_province`, `idx_cities_name`.
- **Seed Data Assets:** `assets/data/cities.json` (514 city/kabupaten records with elevation) · `assets/data/wisdom_quotes.json` (11-item Quran/Hadith catalog).
- **Android TV Host:** `android/app/src/main/AndroidManifest.xml` (`LEANBACK_LAUNCHER` intent filter; leanback and touchscreen features declared optional; TV banner) · `android/app/build.gradle.kts` (applicationId `gulajava.mini.miqotul_khoir_tv`, `compileSdk 37` / `minSdk 24` / `targetSdk 37`, release signing, Firebase plugins).
- **Web PWA Host:** `web/` (`index.html`, `flutter_bootstrap.js`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`) — deployed statically on GitHub Pages at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`; local verification harness at `tools/serve_web_subpath.dart` (documented in `docs/how-to/flutter-web-pwa-guide.md`).
- **Firebase:** `lib/firebase_options.dart` · `firebase.json` · `android/app/google-services.json` (project `mqotulkhoir7`; client API key restrictions governed by `ADR-0006`).
- **Static Analysis:** `analysis_options.yaml` (`flutter_lints` 6.0.0 preset; excludes platform folders; no custom rule overrides).
- **CI / Build Pipeline:** none checked in — neither `.github/` nor any CI runner exists. Quality gates run locally per §8.2: `dart analyze` → `flutter test --reporter=expanded` → `dart format --output=none --set-exit-if-changed lib test` → `flutter build apk` / `flutter build web --release --pwa-strategy=none --base-href /miqotul-khoir-tv-masjid-web/`.
- **Release Signing:** `android/signing.properties` supplies `storeFile` / `storePassword` / `keyAlias` / `keyPassword` to the Gradle `release` signing config. **The file was tracked in git and is absent from `.gitignore`** — mitigated on 2026-10-22 (gitignored + untracked), but keystore rotation and history purge remain open — see §8.6 `EX-001`.

---

## 8. Mechanical Quality Constraints, Verification Commands & Ratchets

*Quality bars are enforced mechanically via speed-tiered commands, non-regressing ratchets, and Floor-Guard anti-tampering rules. Static analysis, formatting, and test baselines in this section were last re-measured on **2026-12-10** against Flutter `3.50.2` stable / Dart SDK `^3.11.0` on Windows (release APK size remains baselined from the 2026-10-22/23 arm64 measurement).*

> [!IMPORTANT]
> The `check:fast` / `check:task` / `check:full` tiers below are **mapped onto this repository's real Dart/Flutter toolchain**. They are not shell aliases — run the exact CLI commands shown. No CI runner is checked in (§7), so these gates are executed locally by the developer or agent.

### 8.1 The Immutable Quality Floor (Zero Setup, Always Enforced)

- **Zero Suppressions:** No `// ignore:` or `// ignore_for_file:` directives added to silence analyzer findings; no `analysis_options.yaml` rule weakened or excluded to hide a diagnostic.
- **Zero Test Weakening:** No `skip:` markers, no `xdescribe` / `xtest`, no deleted failing tests, no stripped assertions.
- **Zero Unimplemented Stubs:** No `TODO` / `FIXME` placeholders in shipped Dart code. *(Verified: 0 occurrences across all 151 Dart files in `lib/`.)*
- **Zero Secrets in VCS:** No credential material committed to the repository. *(Locally mitigated 2026-10-22 — the signing properties file is gitignored and untracked. **Still open:** keystore rotation and history purge require owner action — see §8.6 `EX-001`.)*
- **Zero Bar-Lowering:** Agents MUST NEVER lower the numeric floors recorded in §8.3, weaken `analysis_options.yaml`, or relax an assertion to make a gate pass.

### 8.2 Speed-Tiered Verification Commands

| Tier | Target Latency | When Executed | Exact CLI Command(s) |
| :--- | :--- | :--- | :--- |
| **`check:fast`** | `< 15s` | Every file edit (Micro level) | `dart analyze` |
| **`check:task`** | `< 90s` | End of each Vertical Tracer Bullet | `dart analyze` + `flutter test <scoped paths> --reporter=expanded` |
| **`check:full`** | `< 5m` | Macro Phase Checkpoint / `/to-review` / pre-release | `dart analyze` + `flutter test --reporter=expanded` + `dart format --output=none --set-exit-if-changed lib test` + `flutter build apk --debug` |

Measured reference: the full `flutter test --reporter=expanded` suite (**80 files, 666 tests**) completes in **≈ 32.7 s** on Windows; `check:full` is therefore dominated by the APK or Web release build step.

> [!WARNING]
> **Never run `dart format .` at the repository root.** It crashes with `PathNotFoundException` while walking `build/` (Flutter plugin transform artifacts). Always scope it to `dart format lib test`. The pre-commit checklist in `docs/DEVELOPMENT_WORKFLOW.md` was corrected to the scoped form on 2026-10-22.

### 8.3 Non-Regressing Quality Ratchets (Measure & Hold)

*Each baseline below is an immutable non-regressing floor (most recently re-measured on **2026-12-10** for analyzer, tests, and formatting; APK binary size baselined 2026-10-22). Metrics may only improve (ratchet up), never regress.*

| Metric / Dimension | Current Ratchet Floor | Required Direction | Checked By |
| :--- | :--- | :--- | :--- |
| **Analyzer Errors** | `0` | Must not grow (`= 0`) | `dart analyze` |
| **Analyzer Warnings** | `0` | Must not grow (`= 0`) | `dart analyze` |
| **Analyzer Infos** | `0` | Must not grow (`= 0`) | `dart analyze` |
| **Passing Tests** | `666 / 666` (80 files) | Must not drop | `flutter test --reporter=expanded` |
| **Unformatted Dart Files (`lib` + `test`)** | `10` *(all in `test/`)* | Must not grow (`<= 10`) | `dart format --output=none --set-exit-if-changed lib test` |
| **TODO / FIXME in `lib/`** | `0` | Must not grow (`= 0`) | `grep -r "TODO\|FIXME" lib/` |
| **Domain Purity Violations** (`lib/domain/` importing Flutter / SQLite / Firebase) | `0` | Must not grow (`= 0`) | import scan over `lib/domain/**` |
| **`presentation → data` Import Violations** | `0` | Must not grow (`= 0`) | import scan over `lib/presentation/**` |
| **`data → presentation` Import Violations** | `0` | Must not grow (`= 0`) | import scan over `lib/data/**` |
| **Release APK Size (arm64, unminified)** | `41.24 MB` (43,240,043 bytes) | Must not grow (`<= 41.24 MB`) | `flutter build apk --release --target-platform android-arm64` |

> [!NOTE]
> **The APK-size ratchet is baselined against an unminified build.** The release build sets `isMinifyEnabled = false` and `isShrinkResources = false` in `android/app/build.gradle.kts`, so R8 never runs. The `41.24 MB` floor is therefore the *unminified* size — enabling R8 will **reduce** it substantially. Treat that drop as an explicit ratchet adjustment (re-baseline downwards), never as an unexplained change. Enabling minification later must also be checked against the `EX-005` native-SQLite floor before it is adopted.

> [!TIP]
> **APK composition at the 41.24 MB baseline** (arm64 release, 2026-10-22): `libflutter.so` 11.20 MB · `classes.dex` ×3 20.65 MB · `flutter_assets` 13.29 MB · `libapp.so` 6.31 MB · `res` 1.68 MB. The two largest *addressable* items are the uncompressed PNG assets — `assets/images/mosque_silhouette.png` alone is 6.63 MB, and `mktv_icon_large_transparent.png` 2.34 MB.

### 8.4 Approved Rule Exceptions (Time-Bounded)

*Any rare exception to the Quality Floor requires explicit human approval, a named owner, and an expiry date (default 90 days).*

| ID | Rule / Check Bypassed | File Path & Line | Technical Rationale | Approved By | Expires On |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `EX-005` | **Dependency Correctness (Historical)** — `depend_on_referenced_packages` info lint | `lib/main.dart:11` *(now in `lib/bootstrap/platform_bootstrap_factory_io.dart`)* | **Current state (2026-12-10):** `sqflite_common_ffi` (`^2.4.7`) is declared under `dependencies:` in `pubspec.yaml` (alongside `sqflite_common_ffi_web: ^1.3.2`), so `dart analyze` reports **0** infos. **Historical A/B measurement (2026-10-22) preserved for future APK-only audits:** keeping `sqflite_common_ffi` only under `dev_dependencies` saves **+1.65 MB** (41.24 → 42.89 MB, +4.0%) by avoiding transitive `sqlite3` `code_assets` bundling `libsqlite3.so` into Android APKs for a desktop-only (`Platform.isWindows/isLinux/isMacOS`) path. Re-evaluate before re-baselining the Android APK size floor. | *Historical record (re-evaluate before next Android APK release)* | *Superseded in `pubspec.yaml` `dependencies:` (keep record for APK audit)* |

### 8.5 Resolved Floor-Guard Violations (2026-10-22 Remediation)

| ID | Rule Violated | File Path | Resolution |
| :--- | :--- | :--- | :--- |
| `EX-003` | **Zero Unimplemented Stubs** | `android/app/build.gradle.kts` | Both stock Flutter `// TODO:` comments removed. The Application ID is specified on the line below the deleted comment, and the release `signingConfig` is wired to the `release` signing config — replaced by a comment documenting that it reads `android/signing.properties`. |
| `EX-004` | **Zero Suppressions** | `test/presentation/cubits/imam_schedule/imam_schedule_cubit_lifecycle_test.dart` | The redundant per-line `// ignore: invalid_use_of_protected_member` was deleted. The file-level `// ignore_for_file:` on line 1 already covers the diagnostic, so suppression behaviour is unchanged while the `duplicate_ignore` warning is cleared. |
| `EX-006` | **Release APK Size ratchet** (`CON-002` / `AC-013`) | `build/app/outputs/flutter-apk/app-release.apk` | Measured **43,240,139 bytes = +96 B** over the 43,240,043 floor on 2026-10-23 (about-page-version-drift plan TASK-014). **Resolution — owner override (explicit, 2026-10-23):** the owner verified the release build directly on a device ("Sudah saya tes dan berhasil") and accepted the +96-byte residual as-is — root cause is the approved `AppVersion` build-identity seam (all other release gates passed, including the AOT byte-scan: `1.4.4` present / `1.2.2` absent). The §8.3 floor row is deliberately NOT lowered; acceptance is recorded here subject to any future owner decision to re-open it (asset-optimisation re-measurement, or a formal time-bounded §8.4 exception with an expiry). |

> [!NOTE]
> `EX-002` (`depend_on_referenced_packages` on `lib/main.dart`) was **not** closed by promoting the dependency — measurement showed that trade-off costs +1.65 MB in every shipped APK. It was reclassified as a deliberate, time-bounded exception (`EX-005`) in §8.4, pending maintainer approval.

### 8.6 Open Floor-Guard Violations (Owner Action Required)

*These are recorded violations, not sanctioned exceptions. None carries maintainer approval or an expiry date, and none may be extended — each must be remediated.*

| ID | Rule Violated | File Path | Detail & Required Remediation | Owner |
| :--- | :--- | :--- | :--- | :--- |
| `EX-001` | **Zero Secrets in VCS** | `android/signing.properties` (committed in `67acf7e`, 2026-03-07) | Release keystore credentials (`storePassword`, `keyPassword`, `keyAlias`, `storeFile`) were committed with **non-empty values** and the file was **not** covered by `.gitignore`. The keystore binary (`android/upload-keystore-gulajava.jks`) was correctly ignored, but the passwords that unlock it were published to both public remotes (`github/main` and `gitlab/main`). **Mitigated locally:** the path is now in `.gitignore` and the file was untracked via `git rm --cached` (the local copy is preserved for the developer). **Still required — owner action:** (1) **rotate the keystore** and publish an upload-key replacement in the Play Console — deleting the file from history alone is insufficient because it is already cached on both remotes; (2) purge the file from git history on both remotes; (3) confirm whether the same password was reused elsewhere. | Project maintainer |

---

## 9. Architectural Health & Known Seams

- **Primary Seams:**
  - **Domain ports** — 6 repository interfaces + 3 service interfaces; new capabilities enter through a new port/adapter pair.
  - **Sealed `DisplayState`** — new display modes are additive: state class + evaluation window + layout.
  - **Versioned settings singleton** — optional features add columns through a new `if (oldVersion < N)` migration block.
  - **Composition root** — `lib/bootstrap/` + `lib/main.dart` form the single registration point for platform adapters, repositories, and global Cubits.
  - **Page-scoped Cubit pattern** — feature sections (Setup Wizard, Slideshow, Imam Schedule) instantiate and dispose their own Cubit locally.
- **Technical Debt / Hotspots:**
  - **Critical — signing credentials in version control:** `android/signing.properties` was committed with non-empty `storePassword` / `keyPassword` and was not covered by `.gitignore`, publishing the release signing credentials to both public remotes. Mitigated locally on 2026-10-22 (gitignored + untracked); **keystore rotation and history purge still require owner action** — see §8.6 `EX-001`.
  - **Packaging hygiene:** `sqflite_common_ffi` (`^2.4.7`) currently lives in `pubspec.yaml` `dependencies:` (eliminating the `depend_on_referenced_packages` info); when preparing the next Android-only release APK audit, check its +1.65 MB `libsqlite3.so` footprint against the §8.3/§8.4 `EX-005` baseline.
  - **In-app version binding:** `pubspec.yaml` is the single source of truth for the version displayed in-app, resolved via the `lib/core/app_version.dart` (`AppVersion`) seam; the historical about-page version drift (literal `'1.2.2'`/`'5'`) was eliminated by the about-page-version-drift plan and is enforced by `test/analysis/app_version_consistency_test.dart` (manifest-parity oracle + structural anti-regression scan).
  - **Unminified release build:** `isMinifyEnabled = false` and `isShrinkResources = false` mean R8 never runs; the APK-size ratchet is baselined against the current unminified build at **41.24 MB** (§8.3) — enabling minification later will read as a *regression* against that floor and must be handled as an explicit ratchet adjustment, not a silent drop. Re-measured 2026-10-23: **43,240,139 bytes (+96 B over the floor)** — owner override accepted after on-device verification (`EX-006`, §8.5); optimizing the oversized PNG assets below remains the natural path to bring the artifact back under the floor.
  - **Oversized image assets:** `assets/images/mosque_silhouette.png` (6.63 MB), `mktv_icon_large_transparent.png` (2.34 MB) and `mktv_icon_large.png` (1.47 MB) are uncompressed PNGs totalling 11.55 MB of the 41.24 MB APK — the largest addressable payload. Converting them to WebP/optimised PNG, or dropping the unused variants, would shrink the artifact substantially.
  - **Manual DI in `main.dart`:** all wiring lives in `_MiqotulKhoirAppState`; fine at current scale, revisit when the provider count grows.
  - **No CI pipeline checked in:** neither `.github/` nor any CI runner exists — `dart analyze` and the full test suite currently run locally only.
  - **Residual analyzer findings:** **0** (`dart analyze` reports `No issues found!` as of 2026-12-10 after resolving the remaining findings across `tools/replace_opacity.dart`, `slideshow_section.dart`, and `test/preview_test.dart`).
  - **Historical artifacts:** `spec/`, `plan/`, and `Product_Requirement_Document.md` predate several features; treat the code and `docs/ARCHITECTURE.md` as the source of truth.
- **Resolved Since the Previous Map (2026-10-15 → 2026-10-22):**
  - `docs/ARCHITECTURE_PATTERNS.md` no longer describes a 5-state machine — it was refreshed to v2.1.0 and now documents the verified 9-state model, schema v11, and the real priority chain.
  - `CONTEXT.md` glossary was bootstrapped — 19 domain terms across 3 groups with strict `_Avoid:_` synonym rules.
  - `docs/adr/` was created — `0001-kemenag-sihat-prayer-times.md` and `0002-pure-dart-astronomy-in-domain.md`, both Accepted.
  - The pragmatic `adhan`/`hijri` domain dependency is now formally recorded as ADR-0002 rather than merely flagged as a suggestion.
- **Resolved by the 2026-10-22 Remediation Pass:**
  - `docs/DEVELOPMENT_WORKFLOW.md` drift — the 5-state reference, the fictional `test/{unit,widget,integration}/` layout, the stale `.github/instructions/` memory path, the wrong `adb` applicationId path, and the broken unscoped `dart format .` command were all corrected; a canonical-map banner now points readers to `docs/ARCHITECTURE.md`.
  - `docs/SPECIFICATION_OVERVIEW.md` now flags that SPEC-04 still describes the obsolete 5-state model, so the historical spec cannot be mistaken for an implementation reference.
  - `EX-003` and `EX-004` closed (§8.5); analyzer findings reduced from 6 to 5 (warnings 2→1). `EX-002` was re-measured and reclassified as `EX-005` (§8.4) after an A/B release build proved that the linter's suggested fix costs +1.65 MB of native SQLite in every shipped APK.
  - Release APK size ratchet established at **41.24 MB** (arm64, unminified) — previously unbaselined (§8.3).
- **Recent Architecture Decisions:**
  - `if (isClosed) return;` guard convention for async Cubits after the `emit-after-close` crash — 31 guards across all 6 Cubits (recorded 2026-06-20 in `.agents/instructions/memory.instructions.md`).
  - **[ADR-0001](adr/0001-kemenag-sihat-prayer-times.md)** — Kemenag SIHAT calculation parameters (Subuh 20°, Isya 18°, ihtiyat +2 min) with elevation (DPL) correction.
  - **[ADR-0002](adr/0002-pure-dart-astronomy-in-domain.md)** — pure-Dart `adhan` / `hijri` are permitted inside `lib/domain/`; Flutter, SQLite, and Firebase imports remain forbidden there.
  - **[ADR-0003](adr/0003-sqflite-web-sqlite-wasm-blobs.md)** — `sqflite_common_ffi_web` (IndexedDB-backed SQLite WASM) + additive v12 `slideshow_image_blobs` table (`5 MB` cap per slot on Web).
  - **[ADR-0004](adr/0004-github-pages-canvaskit-local-release.md)** — CanvasKit JS build (`--pwa-strategy=none`, subpath `/miqotul-khoir-tv-masjid-web/`) + local clean-copy release to GitHub Pages.
  - **[ADR-0005](adr/0005-bootstrap-tier-and-memory-slideshow.md)** — Composition-root `lib/bootstrap/` tier + pure-memory `StoredSlideshowImage` keeping `lib/core/` pure and `lib/presentation/` at `0` `dart:io` imports.
  - **[ADR-0006](adr/0006-firebase-client-api-key-restrictions.md)** — Committed Firebase client options (`lib/firebase_options.dart`) secured via Google Cloud HTTP-referrer / Android-app & API restrictions rather than client-side secret hiding.
  - Firebase Analytics `logAppOpen` deferred until after the first frame (including 5 s offline-safe timeout on Web) to avoid startup stalls.
  - Offline-first mandate: Google Fonts runtime fetching disabled; Poppins font bundled in both APK and Web PWA assets.
- **Reference Documents:** `README.md` · `CONTEXT.md` · `docs/adr/` (`0001–0006`) · `docs/how-to/flutter-web-pwa-guide.md` · `docs/reviews/` · `docs/ARCHITECTURE_PATTERNS.md` (illustrative samples; banner flags the divergence from real APIs) · `docs/SPECIFICATION_OVERVIEW.md` · `docs/DEVELOPMENT_WORKFLOW.md` · `docs/EXECUTION_WORKFLOW.md` · `docs/UI_UX_GUIDE.md` · `docs/TESTING_GUIDE.md` · `spec/` · `plan/` · `Product_Requirement_Document.md`.
