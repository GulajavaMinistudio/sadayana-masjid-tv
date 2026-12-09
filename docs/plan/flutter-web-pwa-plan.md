---
goal: "Flutter Web Offline-First PWA Support (GitHub Pages Project Site)"
version: "1.2.0"
date_created: "2026-12-08"
last_updated: "2026-12-08"
status: "Planned"
spec_ref: "docs/spec/flutter-web-pwa-spec.md"
clarification_ref: "docs/audit/flutter-web-pwa-plan-clarification.md"
decisions_ref: "docs/audit/flutter-web-pwa-plan-decisions.md"
tags: ["polya", "plan", "tracer-bullets", "vertical-slicing", "clean-architecture", "flutter-web", "pwa", "github-pages"]
---
<!-- markdownlint-disable -->

# Implementation Plan: Flutter Web Offline-First PWA Support (GitHub Pages Project Site)

> [!IMPORTANT]
> **THE PAUSE RULE & VERTICAL SLICING MANDATE:**  
> All tasks in this plan are organized into **Vertical Feature Slices (Tracer Bullets)** spanning from Domain/Data seams to Presentation and executable tests. Horizontal layer-by-layer slicing is strictly prohibited.  
> After each phase is verified, execution MUST halt for explicit user approval before proceeding to the next phase. **Functional code MUST NOT be written until this plan is explicitly approved.**

---

## 1. Overview & High-Level Mental Model

This plan implements **Miqotul Khoir TV (MKT)** as a **100% client-side, Offline-First Progressive Web App (PWA)** built locally (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`) for manual copy into the dedicated GitHub Pages project-site repository `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`), strictly conforming to **`docs/spec/flutter-web-pwa-spec.md` v1.4.0** (Readiness Score **100/100**, all 8 decisions `D-001`–`D-008` locked).

Execution follows **Land → Core Experience → Expand → Final Gate** across **4 phases and 21 focused tasks** (`TASK-001`, `TASK-001b`, `TASK-002`–`TASK-020`), preserving every Clean Architecture invariant (`INV-001`–`INV-009`, `docs/ARCHITECTURE.md:215`) and leaving Android TV + Windows desktop builds completely intact:
- **Composition Root Tier (`lib/bootstrap/` + `lib/main.dart`)** isolates `Platform.*`, `sqflite_common_ffi` vs. `sqflite_common_ffi_web`, `SystemChrome`, and Firebase/Crashlytics (with Web Firebase Analytics running strictly post-first-frame inside a 5s offline-safe `try/catch` per `D-002`).
- **Domain Core (`lib/domain/`)** stays 100% pure Dart (adds `ErrorReportingService`, `WebStorageUnavailableException`, and `SlideshowFileStorageService.readImageBytes`).
- **Core Platform (`lib/core/platform/`)** stays Flutter + `package:web` only (zero `domain`/`data`/`presentation` imports), housing `ScreenWakeLockService`, `FullscreenService`, and `AudioUnlockController`.
- **Data Adapters (`lib/data/`)** share all 6 SQLite local data sources and repositories across Android TV and Web via `sqflite_common_ffi_web` + additive schema v12 (`slideshow_image_blobs`, 5 MB Web cap per `D-003`).
- **Presentation (`lib/presentation/`)** achieves **0 `dart:io` imports, 0 conditional imports, and 0 `lib/data/` imports** via `StoredSlideshowImage` (`Image.memory`), split `WebViewportFrame` + `WebPortraitGuidanceOverlay`, `WebAudioUnlockBanner`, and Web keyboard/mouse/`Escape` ergonomics (`D-008`).

### Topological Data Flow Diagram

```text
[ Local Build: flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/" ]
                                              │
                                              ▼
[ web/ Host: index.html · manifest.json (./) · sw.js (silent update) · .nojekyll · sqlite3.wasm · sqflite_sw.js ]
                                              │
                                              ▼
[ Composition Root: lib/main.dart + lib/bootstrap/platform_bootstrap_{stub,io,web} ]
    ├── initialize() (critical path, 100% offline) → databaseFactoryFfiWeb / IO FFI + services
    └── post-first-frame unawaited startTelemetry() → Firebase Analytics Web (5s timeout, D-002)
                                              │
        ┌─────────────────────────────────────┴─────────────────────────────────────┐
        ▼                                                                           ▼
[ lib/presentation/ (0 dart:io, 0 lib/data) ]                     [ lib/core/platform/ (Flutter + web) ]
  WebViewportFrame → ScreenUtilInit → MaterialApp                   ScreenWakeLockService (+onBecameVisible)
    └── builder: WebPortraitGuidanceOverlay                         FullscreenService · AudioUnlockController
  SplashPage (WebStorageUnavailableException retry)
  MainDisplayPage (WebAudioUnlockBanner, Fullscreen, Esc guard)
  StoredSlideshowImage (Image.memory via domain port)
  FocusableTextField · PinInputWidget · PinGatePage · SettingsMenuPage
        │ depends on abstract ports (DIP)
        ▼
[ lib/domain/ (100% Pure Dart — INV-001) ]
  13 Entities · 2 Use Cases · 6 Repo Ports (UNCHANGED)
  ErrorReportingService · SlideshowFileStorageService (+readImageBytes) · WebStorageUnavailableException
        ▲ implements ports (DIP)
        │
[ lib/data/ (imports lib/domain only) ]
  DatabaseHelper v12 (+slideshow_image_blobs) · 6 SQLite DataSources & Repo Impls (SHARED IO + Web)
  error_reporting_service_factory_{stub,io,web} · slideshow_file_storage_service_factory_{stub,io,web}
  AudioAlertServiceImpl(errorReporter, onAutoplayBlocked)
```

---

## 2. 📏 Task Sizing Matrix & File Change-Set Summary

Every task is sized to complete cleanly in a single focused session with `check:task` green at every commit. **Zero forward-referenced types** exist between phases (`PlatformBootstrapContext` is expanded cleanly in `TASK-015` only after `TASK-012`–`014` create the 3 `lib/core/platform/` seams).

| Size   | Files Impacted | Scope                                           | Count in Plan |
| :----- | :------------: | :---------------------------------------------- | :-----------: |
| **XS** |       1        | Single pure function or config change           |       0       |
| **S**  |      1–3       | Small focused vertical interaction              |       3 (`TASK-001b`, `TASK-008`, `TASK-019`) |
| **M**  |      3–6       | Standard Vertical Feature Slice (Tracer Bullet) |      16       |
| **L**  |      5–8       | Multi-component vertical flow (used sparingly)  |       2 (`TASK-002`, `TASK-011` — 7 files each) |
| **XL** |       8+       | **Strictly Prohibited (Too Large)**             |       0       |

### Planned File Change-Set Summary (1-to-1 with Spec v1.4.0 §5)

| Layer / Scope | Created | Modified |
| :--- | :---: | :---: |
| **Composition Root (`lib/main.dart`, `lib/bootstrap/`)** | 5 (`platform_bootstrap*`) | 1 (`lib/main.dart`) |
| **Domain (`lib/domain/`, 100% Pure Dart)** | 2 (`error_reporting_service.dart`, `web_storage_unavailable_exception.dart`) | 1 (`slideshow_file_storage_service.dart`) |
| **Core Platform (`lib/core/platform/`, Flutter + `package:web`)** | 12 (`audio_unlock_controller*`, `screen_wake_lock_service*`, `fullscreen_service*`) | 0 |
| **Data Adapters (`lib/data/`)** | 9 (`error_reporting_service_factory*`, `slideshow_file_storage_service_factory*`, `slideshow_file_storage_service_web_impl.dart`) | 3 (`database_helper.dart`, `audio_alert_service_impl.dart`, `slideshow_file_storage_service_impl.dart`) |
| **Presentation (`lib/presentation/`, 0 `dart:io`)** | 4 (`stored_slideshow_image.dart`, `web_audio_unlock_banner.dart`, `web_viewport_frame.dart`, `web_portrait_guidance_overlay.dart`) | 11 (`splash_page`, `main_display_page`, `slideshow_layout`, `slideshow_preview_page`, `slideshow_section`, `pin_gate_page`, `settings_menu_page`, `welcome_step`, `reset_section`, `focusable_text_field`, `pin_input_widget`) |
| **Web Host, Tooling & Config (`web/`, `tools/`, root config)** | 11 (`index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`, 4× `icons/*`, `tools/serve_web_subpath.dart`) | 4 (`pubspec.yaml`, `pubspec.lock`, `lib/firebase_options.dart`, `firebase.json`) |
| **Tests & Docs (`test/`, `docs/`)** | 13 (10 new test files + 3 ADRs) | 7 (4 slideshow tests + `database_helper_test.dart` + `docs/ARCHITECTURE.md` + `docs/DEVELOPMENT_WORKFLOW.md`) |

---

## 3. Phased Implementation Sequence (Vertical Tracer Bullets)

> **EXECUTION DIRECTIVE FOR AI AGENTS (`/to-code` & `/to-code auto`):**  
> - **Interactive Mode (`/to-code`):** Execute ticket by ticket. Run `check:task` (`dart analyze` + `flutter test <scoped> --reporter=expanded`) after every slice, then pause for user confirmation at each `APPROVAL` gate.  
> - **Autonomous Mode (`/to-code auto`):** Advance automatically through verified green tickets (`check:task` passing) until all phases complete or one of the **4 Circuit Breakers** triggers (*Ambiguous Spec*, *3x Verification Failure*, *Ratchet Regression*, or *Untracked Dependency/Architecture Change*).  
> - **TDD Order & Atomic Commits:** Write/extend failing assertions first (RED), implement minimally (GREEN), simplify/refactor, verify `check:task`, and stage **only** the task's files (never `git add -A` or `git add .`). Always ask user permission before committing/pushing per `GEMINI.md`.

> [!IMPORTANT]
> **STEP-0 — Pre-Flight Baseline Capture (Before `TASK-001`, Zero Code Mutation, Satisfies `VO-003` Start):**  
> Run and record exact numbers on current `HEAD` before modifying any file:
> 1. `dart analyze` (must confirm `0` errors, `<= 1` warning, `<= 4` infos).
> 2. `flutter test --reporter=expanded` (must confirm `>= 562` passing tests).
> 3. `flutter build apk --release --target-platform android-arm64` → record exact byte size of `build/app/outputs/flutter-apk/app-release.apk` as `HEAD_APK_BASELINE_BYTES` (per `D-004` / `G3`, `pubspec.yaml:57` `sqflite_common_ffi` stays untouched).

---

### Implementation Phase 1: Land — Foundations, Error Seam, SQLite v12 & First Web Boot

*Goal: Land the minimal end-to-end vertical tracer bullet proving the app compiles to Web, initializes SQLite v12 on IndexedDB under subpath `/miqotul-khoir-tv-masjid-web/` without COOP/COEP headers (`VO-001`), handles blocked browser storage (`AC-011`), runs offline-safe Firebase Web telemetry (`AC-014`), and adds zero native APK bloat (`VO-003`).*

| Task | Description (Vertical Slice & Exact Files) | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `TASK-001` | **Web Dependencies & SQLite Worker Setup (`VO-003`, 100% Local — `PG-1`):** Add `sqflite_common_ffi_web` and `web` to `pubspec.yaml` (leaving `pubspec.yaml:57` `sqflite_common_ffi` untouched per `D-004`/`G3`); run `dart run sqflite_common_ffi_web:setup` generating `web/sqlite3.wasm` & `web/sqflite_sw.js`. Re-measure arm64 APK delta (`<= 0` added native-library bytes vs. `HEAD_APK_BASELINE_BYTES`). Zero external auth required. | `REQ-002`, `REQ-010`, `CON-001`, `D-004`, `VO-003` | `AC-001`, `AC-012` | STEP-0 | 4 (M) | [x] | 2026-12-08 |
| `TASK-001b` | **`[INTERACTIVE AUTH]` Firebase Web App Registration (`D-002`, Non-Blocking — `PG-1`):** Run `flutterfire configure --project=mqotulkhoir7 --platforms=android,web` (or apply Firebase Console Web App config) updating `lib/firebase_options.dart` (`DefaultFirebaseOptions.web`) & `firebase.json` while keeping `DefaultFirebaseOptions.android` byte-identical. Does NOT block `TASK-003`–`TASK-019`; required before `VERIFY-P4` online `AC-014` check. | `REQ-001`, `REQ-010`, `D-002` | `AC-014` | STEP-0 | 2 (S) | [x] | 2026-12-08 |
| `TASK-002` | **`ErrorReportingService` Port & `AudioAlertServiceImpl` Decoupling (Expand):** Create pure-Dart `lib/domain/services/error_reporting_service.dart`; create `lib/data/services/error_reporting_service_factory{,_stub,_io,_web}.dart` (`CrashlyticsErrorReporter` IO / `ConsoleErrorReporter` Web); update `lib/data/services/audio_alert_service_impl.dart` to remove `firebase_crashlytics` import and accept optional `errorReporter` (contracted to `required` in `TASK-005`) + `onAutoplayBlocked` callback; add `test/data/services/audio_alert_service_impl_test.dart`. | `REQ-003`, `CON-005` | `AC-003` | STEP-0 | 7 (L) | [x] | 2026-12-08 |
| `TASK-003` | **SQLite Schema v12 & `SplashPage` Storage Fail-Safe Slice:** Create pure-Dart `lib/domain/errors/web_storage_unavailable_exception.dart`; update `lib/data/datasources/database_helper.dart` (version `11 → 12`, additive `slideshow_image_blobs` table, platform DB path `kIsWeb ? _databaseName : join(...)`, concurrent open guard, wrap IndexedDB open failure as `WebStorageUnavailableException`, keep `resetSettings()` parity); update `lib/presentation/pages/splash_page.dart` with focusable Indonesian error/retry UI; add migration & fail-safe tests (`test/data/datasources/database_helper_test.dart`, `test/presentation/pages/splash_page_test.dart`). | `REQ-002`, `CON-002`, `CON-005` | `AC-002`, `AC-011` | `TASK-001` | 5 (M) | [x] | 2026-12-08 |
| `TASK-004` | **Composition-Root `lib/bootstrap/` Seam & Offline Telemetry Slice (Expand):** Create `lib/bootstrap/platform_bootstrap.dart`, `platform_bootstrap_contract.dart` (`PlatformBootstrap`, `PlatformBootstrapContext` with `platformName`, `isWeb`, `errorReporter` — expanded in `TASK-015` once Phase 3 `lib/core/platform/` services exist so zero forward references occur, plus `BootstrapResult` and `kWebTelemetryTimeout = 5s`), and `platform_bootstrap_factory_{stub,io,web}.dart` (IO: desktop FFI, orientation lock, Firebase Android + Crashlytics hooks, `logAppOpen`; Web: `databaseFactoryFfiWeb`, Firebase Analytics strictly inside `startTelemetry` with 5s timeout + error swallow per `D-002`); add `test/bootstrap/platform_bootstrap_test.dart`. | `REQ-001`, `CON-005`, `CON-007`, `D-002` | `AC-001`, `AC-014` | `TASK-001`, `TASK-002` | 6 (M) | [x] | 2026-12-08 |
| `TASK-005` | **`main.dart` Bootstrap Wiring & Minimal Web Host Scaffold (Contract — `PL-2`):** Contract `AudioAlertServiceImpl` constructor (`required ErrorReportingService errorReporter`); refactor `lib/main.dart` to remove `dart:io`, `sqflite_common_ffi`, and `firebase_*` imports, wire `createPlatformBootstrap().initialize()` + post-first-frame `unawaited(bootstrap.startTelemetry(ctx))`, and keep `MiqotulKhoirApp({super.key, this.bootstrapContext})` with an **optional** `PlatformBootstrapContext?` (defaulting cleanly to IO/no-op services when `null`) so `test/widget_test.dart:21` (`const MiqotulKhoirApp()`) keeps compiling and passing untouched; create minimal `web/index.html` (`<base href="$FLUTTER_BASE_HREF">`) and `web/.nojekyll`. Verify all VM tests and `dart analyze` stay green (`main.dart` now has 0 `dart:io` imports; first full `flutter build web` runs in `TASK-010` once the final 3 `dart:io` imports leave `lib/presentation/`). | `REQ-001`, `REQ-005`, `CON-003`, `CON-005` | `AC-001`, `AC-014` | `TASK-002`, `TASK-003`, `TASK-004` | 4 (M) | [x] | 2026-12-08 |
| `VERIFY-P1` | **VERIFY (`check:task`):** Run `dart analyze` + `flutter test test/data/datasources/database_helper_test.dart test/data/services/audio_alert_service_impl_test.dart test/bootstrap/platform_bootstrap_test.dart test/presentation/pages/splash_page_test.dart --reporter=expanded` + `VO-003` APK baseline check. *(Full `flutter build web` runs immediately after `TASK-010` removes the last 3 `dart:io` imports in `lib/presentation/`).* | `CON-001`, `VO-003` | `AC-003`, `AC-011`, `AC-012`, `AC-014` | `TASK-005` | - | [x] | 2026-12-08 |
| `APPROVAL-P1` | **APPROVAL:** 🛑 Halt and wait for explicit user confirmation to proceed to Phase 2 (unless `/to-code auto`). | - | - | `VERIFY-P1` | - | [x] | 2026-12-08 |

---

### Implementation Phase 2: Core Experience — Cross-Platform Slideshow & Offline-First PWA

*Goal: Eliminate all remaining `dart:io` / `Image.file` leaks from `lib/presentation/`, deliver full Slideshow Announcement persistence on Web (SQLite BLOB + 5 MB guard + 3-slot cache), pass the first full `flutter build web` & `VO-001` subpath boot, and ship the offline-first PWA (`manifest.json`, icons, silent-update `web/sw.js` proving `VO-002`).*

| Task | Description (Vertical Slice & Exact Files) | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `TASK-006` | **`SlideshowFileStorageService` Port Extension & Web BLOB Adapter:** Extend `lib/domain/services/slideshow_file_storage_service.dart` (+ `readImageBytes`, `SlideshowStorageException`, `SlideshowStorageErrorCode`); update IO `lib/data/services/slideshow_file_storage_service_impl.dart` (+ `readImageBytes` via `File.readAsBytes` + 3-slot RAM cache); create `lib/data/services/slideshow_file_storage_service_web_impl.dart` (`slideshow_image_blobs` BLOB storage + 3-slot cache + exact `5,242,880`-byte cap per `D-003`); add `test/data/services/slideshow_file_storage_service_web_test.dart` (round-trip, 5 MB exact boundary, empty/corrupt/extension rejection, idempotent delete). | `REQ-004`, `CON-004`, `D-003` | `AC-004`, `AC-005` | `TASK-003` | 4 (M) | [x] | 2026-12-08 |
| `TASK-007` | **Slideshow Storage Factory Triad & Composition-Root Wiring:** Create `lib/data/services/slideshow_file_storage_service_factory{,_stub,_io,_web}.dart` exposing `SlideshowFileStorageService createSlideshowFileStorageService(DatabaseHelper dbHelper)` (§4.1 #6); wire `createSlideshowFileStorageService(dbHelper)` in `lib/main.dart`. | `REQ-004`, `CON-005` | `AC-001`, `AC-004` | `TASK-005`, `TASK-006` | 5 (M) | [x] | 2026-12-08 |
| `TASK-008` | **Platform-Agnostic `StoredSlideshowImage` Widget (Expand):** Create single file `lib/presentation/widgets/stored_slideshow_image.dart` (zero `dart:io`, zero conditional imports; reads via `SlideshowFileStorageService.readImageBytes`, renders `Image.memory` with `gaplessPlayback: true`, black loading placeholder, `errorBuilder` on `null`/error); add `test/presentation/widgets/stored_slideshow_image_test.dart`. | `REQ-004`, `CON-005` | `AC-004` | `TASK-006` | 2 (S) | [x] | 2026-12-08 |
| `TASK-009` | **Migrate `SlideshowLayout` & `SlideshowSection` off `dart:io` (Migrate Batch 1):** Replace `Image.file(File(...))` and remove `import 'dart:io'` in `lib/presentation/pages/main_display/layouts/slideshow_layout.dart` and `lib/presentation/pages/settings/sections/slideshow_section.dart`; update `test/presentation/pages/main_display/layouts/slideshow_layout_test.dart` and `test/presentation/pages/settings/sections/slideshow_section_test.dart` (provide mock `SlideshowFileStorageService`, preserve equal-strength assertions per Floor-Guard Rule 9). | `REQ-004`, `CON-005` | `AC-004`, `AC-012` | `TASK-008` | 4 (M) | [x] | 2026-12-08 |
| `TASK-010` | **Migrate `SlideshowPreviewPage`, Add Subpath Server Helper & Prove First Full Web Build (`VO-001`, `PG-2`):** Replace `Image.file(File(...))` and remove `import 'dart:io'` in `lib/presentation/pages/slideshow_preview_page.dart`; update `test/presentation/pages/slideshow_preview_page_test.dart` and `test/preview_test.dart` (register `RepositoryProvider<SlideshowFileStorageService>`, equal-strength assertions); create lean pure-Dart helper `tools/serve_web_subpath.dart` (~40 lines, `0` analyzer warnings, serving `build/web/` at `http://localhost:8080/miqotul-khoir-tv-masjid-web/` with zero COOP/COEP headers). Run `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` + `dart run tools/serve_web_subpath.dart` and verify `VO-001` (SQLite v12 + 514 cities + slideshow persistence across reload). | `REQ-002`, `REQ-004`, `CON-002`, `CON-005`, `VO-001` | `AC-001`, `AC-002`, `AC-004` | `TASK-007`, `TASK-008`, `TASK-009` | 4 (M) | [x] | 2026-12-08 |
| `TASK-011` | **Offline-First PWA Manifest, Icons & Silent-Update Service Worker (`VO-002`, `PL-3`):** Create `web/manifest.json` (`start_url: "./"`, `scope: "./"`, `display: "standalone"`, `orientation: "landscape"`), generate 4 PWA icons (`web/icons/Icon-{192,512}.png`, `Icon-maskable-{192,512}.png`), create subpath-safe `web/sw.js` (precaching `CON-003` `assets/assets/...` layout + `sqlite3.wasm` + `sqflite_sw.js` + `swCacheVersion` cleanup on `activate`, silent background update with **zero** `window.location.reload()` per `D-005`/`G1`), and register `./sw.js` in `web/index.html`. Verify `VO-002` via `dart run tools/serve_web_subpath.dart` (load once → DevTools Offline → hard reload → full offline boot). | `REQ-005`, `REQ-010`, `CON-003`, `D-005`, `VO-002` | `AC-006` | `TASK-010` | 7 (L) | [x] | 2026-12-08 |
| `VERIFY-P2` | **VERIFY (`check:task` + `VO-001` + `VO-002`):** Run `dart analyze` + `flutter test test/data/services/slideshow_file_storage_service_web_test.dart test/presentation/widgets/stored_slideshow_image_test.dart test/presentation/pages/main_display/layouts/slideshow_layout_test.dart test/presentation/pages/slideshow_preview_page_test.dart test/presentation/pages/settings/sections/slideshow_section_test.dart test/preview_test.dart --reporter=expanded` + `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` + subpath offline reload check (`VO-001`, `VO-002`). | `CON-001`, `CON-002`, `CON-003`, `VO-001`, `VO-002` | `AC-001`, `AC-002`, `AC-004`, `AC-005`, `AC-006` | `TASK-011` | - | [x] | 2026-12-08 |
| `APPROVAL-P2` | **APPROVAL:** 🛑 Halt and wait for explicit user confirmation to proceed to Phase 3 (unless `/to-code auto`). | - | - | `VERIFY-P2` | - | [x] | 2026-12-08 |

---

### Implementation Phase 3: Expand — Browser Kiosk Ergonomics, Split Viewport & Web Input

*Goal: Deliver production-ready browser signage ergonomics: audio autoplay unlock banner (`REQ-006`), best-effort Wake Lock + tab-visibility `onAppResumed()` recovery (`REQ-007`), Fullscreen toggle + crash-free split 16:9 viewport framing (`REQ-008`), Web local-storage volatility notices (`REQ-009`), and Web mouse/keyboard/`Escape` input fixes (`REQ-011`, `D-008`).*

| Task | Description (Vertical Slice & Exact Files) | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `TASK-012` | **`AudioUnlockController` Platform Seam (`lib/core/platform/`):** Create `lib/core/platform/audio_unlock_controller{,_stub,_io,_web}.dart` (`WebAudioUnlockStatus`: IO always `notRequired`; Web starts `locked`, idempotent `markUserGesture()` → `unlocked`, `markBlockedByAutoplay()` → `locked`); add `test/core/platform/audio_unlock_controller_test.dart`. Zero `domain`/`data`/`presentation` imports (`docs/ARCHITECTURE.md:215`). | `REQ-006`, `CON-005`, `CON-006` | `AC-007` | `TASK-004` | 5 (M) | [x] | 2026-12-08 |
| `TASK-013` | **`ScreenWakeLockService` Platform Seam (`lib/core/platform/`):** Create `lib/core/platform/screen_wake_lock_service{,_stub,_io,_web}.dart` (IO no-op; Web calls `navigator.wakeLock.request('screen')` via `package:web`, listens to `document.visibilitychange → 'visible'` to re-acquire sentinel + invoke `onBecameVisible` callback, idempotent `enable`/`disable`, catches all JS errors cleanly); add `test/core/platform/screen_wake_lock_service_test.dart`. | `REQ-007`, `CON-005`, `CON-006` | `AC-008` | `TASK-004` | 5 (M) | [x] | 2026-12-08 |
| `TASK-014` | **`FullscreenService` Platform Seam (`lib/core/platform/`):** Create `lib/core/platform/fullscreen_service{,_stub,_io,_web}.dart` (IO `isSupported = false`, no-op; Web `document.fullscreenEnabled` + `requestFullscreen()`/`exitFullscreen()` with error swallow); add `test/core/platform/fullscreen_service_test.dart`. Zero `domain`/`data`/`presentation` imports (`docs/ARCHITECTURE.md:215`). | `REQ-008`, `CON-005` | `AC-009` | `TASK-004` | 5 (M) | [x] | 2026-12-08 |
| `TASK-015` | **Expand `PlatformBootstrapContext` with Core Platform Services:** Update `lib/bootstrap/platform_bootstrap_contract.dart` and `platform_bootstrap_factory_{io,web}.dart` to instantiate and expose `wakeLockService`, `fullscreenService`, and `audioUnlockController`; update `test/bootstrap/platform_bootstrap_test.dart`. | `REQ-001`, `REQ-006`, `REQ-007`, `REQ-008`, `CON-005` | `AC-007`, `AC-008`, `AC-009` | `TASK-012`, `TASK-013`, `TASK-014` | 4 (M) | [x] | 2026-12-08 |
| `TASK-016` | **`WebAudioUnlockBanner`, Wake Lock Hook & Fullscreen Icon in `MainDisplayPage` (`PL-1`):** Create `lib/presentation/widgets/web_audio_unlock_banner.dart`; update `lib/main.dart` (register `RepositoryProvider`s for `ScreenWakeLockService`, `FullscreenService`, `AudioUnlockController`, wire `onAutoplayBlocked: ctx.audioUnlockController.markBlockedByAutoplay`); update `lib/presentation/pages/main_display_page.dart` (resolve the 3 Web platform services via **optional safe lookup** falling back to IO no-op implementations when omitted in isolated widget tests such as `main_display_page_test.dart:67-85`; enable Wake Lock with `onBecameVisible: displayStateCubit.onAppResumed`, disable in `dispose()`, mount `WebAudioUnlockBanner`, forward clicks/keys to `markUserGesture()`, show Fullscreen toggle icon when `FullscreenService.isSupported`); add `test/presentation/widgets/web_audio_unlock_banner_test.dart`. | `REQ-006`, `REQ-007`, `REQ-008`, `CON-006` | `AC-007`, `AC-008`, `AC-009` | `TASK-015` | 4 (M) | [x] | 2026-12-08 |
| `TASK-017` | **Split `WebViewportFrame` + `WebPortraitGuidanceOverlay` Slice (`E3`):** Create `lib/presentation/widgets/web_viewport_frame.dart` (outer 16:9 letterbox using `MediaQueryData.fromView(View.of(context))` + `Directionality(ltr)` + scoped `MediaQuery`, zero UI text; transparent pass-through on IO); create `lib/presentation/widgets/web_portrait_guidance_overlay.dart` (mounted inside `MaterialApp.builder`, inspects `View.of(context).physicalSize`, dismissible Indonesian landscape banner when `width < height`); wire both in `lib/main.dart`; add `test/presentation/widgets/web_viewport_frame_test.dart` (`1920×1080`, `2560×1080`, `390×844`, zero `Directionality` crash / zero `RenderFlex` overflow). | `REQ-008`, `D-007` | `AC-009` | `TASK-005` | 4 (M) | [x] | 2026-12-08 |
| `TASK-018` | **Web Mouse, PIN Single-Digit & `Escape` Key Ergonomics (`D-008` / `G2`):** Update `lib/presentation/widgets/focusable_text_field.dart` (prevent mouse-blur focus theft on Web while keeping Android TV D-Pad container return); update `lib/presentation/widgets/pin_input_widget.dart` (prevent desktop keyboard double-digit entry on Web + `mounted` guard); update `lib/presentation/pages/main_display_page.dart` (`kIsWeb` excludes `Escape` from `_openSettings()`); update `lib/presentation/pages/settings/pin_gate_page.dart` & `settings_menu_page.dart` (`kIsWeb` `Escape` calls `Navigator.maybePop()`); add `test/presentation/widgets/web_input_ergonomics_test.dart`. | `REQ-011`, `D-008` | `AC-013` | `TASK-016` | 6 (M) | [x] | 2026-12-08 |
| `TASK-019` | **Web Local-Storage Persistence Notice Slice:** Add conditional Web-only (`kIsWeb`) informational banner in `lib/presentation/pages/setup_wizard/steps/welcome_step.dart` and `lib/presentation/pages/settings/sections/reset_section.dart` informing DKM that settings and Slideshow Announcement images persist locally in the browser profile; add `test/presentation/pages/web_storage_notice_test.dart` (shown on Web, absent on IO). | `REQ-009` | `AC-010` | `TASK-005` | 3 (S) | [x] | 2026-12-08 |
| `VERIFY-P3` | **VERIFY (`check:task`):** Run `dart analyze` + `flutter test --reporter=expanded` (verifying all `>= 562` existing tests + all new Phase 1–3 tests pass with zero regressions). | `CON-001`, `CON-006` | `AC-007`, `AC-008`, `AC-009`, `AC-010`, `AC-013` | `TASK-016`, `TASK-017`, `TASK-018`, `TASK-019` | - | [x] | 2026-12-08 |
| `APPROVAL-P3` | **APPROVAL:** 🛑 Halt and wait for explicit user confirmation to proceed to Phase 4 (unless `/to-code auto`). | - | - | `VERIFY-P3` | - | [x] | 2026-12-08 |

---

### Implementation Phase 4: Architecture Guards, ADRs & Final Release Gate

*Goal: Install mechanical architectural import-purity guard tests (`CON-005`), update canonical documentation (`docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_WORKFLOW.md` local release & kiosk runbook, and `ADR-0003`–`0005`), and execute the complete `check:full` + GitHub Pages subpath offline/online verification gate.*

| Task | Description (Vertical Slice & Exact Files) | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `TASK-020` | **Import-Purity Guard Test, Runbook, `ARCHITECTURE.md` Sync & ADRs (`ADR-0003`–`0005`, `PG-2`):** Create `test/analysis/web_architecture_purity_test.dart` (mechanically asserting: `lib/domain/` 0 Flutter/SQLite/Firebase/`dart:io`/`js_interop`/`web`; `lib/core/` 0 `domain`/`data`/`presentation`; `lib/presentation/` 0 `dart:io`, 0 conditional imports, 0 `lib/data/`; `lib/data/` 0 `lib/presentation/`; only `lib/main.dart` imports `lib/bootstrap/`); update `docs/ARCHITECTURE.md` (§4.1 & §6.2 `lib/bootstrap/` tier) and `docs/DEVELOPMENT_WORKFLOW.md` (add §4.5 local build, `dart run tools/serve_web_subpath.dart` preview, manual clean-copy to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`, and Chromium kiosk `--autoplay-policy=no-user-gesture-required` runbook); create `docs/adr/0003-sqflite-web-sqlite-wasm-blobs.md`, `docs/adr/0004-github-pages-canvaskit-local-release.md`, and `docs/adr/0005-bootstrap-tier-and-memory-slideshow.md`. | `CON-001`, `CON-005`, `REQ-010` | `AC-012` | `VERIFY-P2`, `VERIFY-P3` | 6 (M) | [x] | 2026-12-08 |
| `VERIFY-P4` | **VERIFY (`check:full` + Final Web & APK Release Gate):** Run: (1) `dart analyze` (`0` errors, `<= 1` warning, `<= 4` infos); (2) `flutter test --reporter=expanded` (all existing `562+` incl. `app_version_consistency_test.dart` `D-006` + all new Web/purity tests pass); (3) `dart format --output=none --set-exit-if-changed lib test` (unformatted count `<= 15`, 0 newly unformatted files); (4) `flutter build apk --release --target-platform android-arm64` verifying `<= 0` added native-library bytes vs. `HEAD_APK_BASELINE_BYTES` (`VO-003`, `D-004`); (5) `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` exiting `0` with all required files in `build/web/`; (6) `dart run tools/serve_web_subpath.dart` verification at `http://localhost:8080/miqotul-khoir-tv-masjid-web/` (no COOP/COEP): Setup Wizard → Slideshow upload → reload → DevTools Offline → hard reload → verify offline boot + silent SW update + online Firebase Analytics (`TASK-001b`, `VO-001`, `VO-002`, `AC-001`–`AC-014`). | `REQ-010`, `CON-001`, `CON-002`, `CON-003`, `CON-005`, `D-006`, `VO-001`, `VO-002`, `VO-003` | `AC-001`–`AC-014` | `TASK-001b`, `TASK-020` | - | [x] | 2026-12-08 |
| `APPROVAL-P4` | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to declare implementation complete and proceed to `/to-review` (and manual copy of `build/web/` to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`). | - | - | `VERIFY-P4` | - | [x] | 2026-12-08 |

### 3.1 Per-Task `check:task` Verification Bindings (Deterministic `/to-code` Commands)

Every ticket runs `dart analyze` PLUS its scoped test command below before advancing:

| Task(s) | Exact Scoped Verification Command |
| :--- | :--- |
| `TASK-001` | `flutter pub get && dart analyze && flutter build apk --release --target-platform android-arm64` (compare byte size vs. `HEAD_APK_BASELINE_BYTES`) |
| `TASK-001b` | `dart analyze` + verify `DefaultFirebaseOptions.web` added and `DefaultFirebaseOptions.android` byte-identical in `git diff lib/firebase_options.dart` |
| `TASK-002` | `dart analyze && flutter test test/data/services/audio_alert_service_impl_test.dart --reporter=expanded` |
| `TASK-003` | `dart analyze && flutter test test/data/datasources/database_helper_test.dart test/presentation/pages/splash_page_test.dart --reporter=expanded` |
| `TASK-004` | `dart analyze && flutter test test/bootstrap/platform_bootstrap_test.dart --reporter=expanded` |
| `TASK-005` | `dart analyze && flutter test test/widget_test.dart test/bootstrap/platform_bootstrap_test.dart --reporter=expanded` |
| `TASK-006`–`007` | `dart analyze && flutter test test/data/services/slideshow_file_storage_service_web_test.dart --reporter=expanded` |
| `TASK-008` | `dart analyze && flutter test test/presentation/widgets/stored_slideshow_image_test.dart --reporter=expanded` |
| `TASK-009` | `dart analyze && flutter test test/presentation/pages/main_display/layouts/slideshow_layout_test.dart test/presentation/pages/settings/sections/slideshow_section_test.dart --reporter=expanded` |
| `TASK-010` | `dart analyze && flutter test test/presentation/pages/slideshow_preview_page_test.dart test/preview_test.dart --reporter=expanded && flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` + `dart run tools/serve_web_subpath.dart` (`VO-001`) |
| `TASK-011` | `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` + `dart run tools/serve_web_subpath.dart` offline hard-reload (`VO-002`) |
| `TASK-012`–`015` | `dart analyze && flutter test test/core/platform/ test/bootstrap/platform_bootstrap_test.dart --reporter=expanded` |
| `TASK-016` | `dart analyze && flutter test test/presentation/widgets/web_audio_unlock_banner_test.dart test/presentation/pages/main_display_page_test.dart --reporter=expanded` |
| `TASK-017` | `dart analyze && flutter test test/presentation/widgets/web_viewport_frame_test.dart test/widget_test.dart --reporter=expanded` |
| `TASK-018` | `dart analyze && flutter test test/presentation/widgets/web_input_ergonomics_test.dart test/presentation/widgets/pin_input_widget_test.dart test/presentation/pages/main_display_page_test.dart test/presentation/pages/settings/pin_gate_page_test.dart test/presentation/pages/settings/settings_menu_page_test.dart --reporter=expanded` |
| `TASK-019` | `dart analyze && flutter test test/presentation/pages/web_storage_notice_test.dart --reporter=expanded` |
| `TASK-020` | `dart analyze && flutter test test/analysis/web_architecture_purity_test.dart test/analysis/app_version_consistency_test.dart --reporter=expanded` |

---

## 4. Contingency Plan B (Have Two Strings to Your Bow)

*Pólya Heuristic (p. 199): Prepare concrete, pre-evaluated fallback paths with explicit pivot triggers for the 4 highest-risk technical seams.*

### Plan B-1: `sqflite_common_ffi_web` Subpath Worker Resolution (`VO-001`)
- **Risk / Failure Point:** `sqflite_sw.js` or `sqlite3.wasm` fails to load under subpath `/miqotul-khoir-tv-masjid-web/` or fails `PRAGMA foreign_keys = ON` in IndexedDB mode without COOP/COEP headers.
- **Primary Strategy (Plan A):** Default `databaseFactoryFfiWeb` with `web/sqlite3.wasm` and `web/sqflite_sw.js` generated via `dart run sqflite_common_ffi_web:setup` resolved relative to `<base href="/miqotul-khoir-tv-masjid-web/">`.
- **Contingency Strategy (Plan B):** Explicitly pass `SqfliteFfiWebOptions(sqlite3WasmUri: Uri.parse('./sqlite3.wasm'), sharedWorkerUri: Uri.parse('./sqflite_sw.js'))` (or fallback to `databaseFactoryFfiWebNoWebWorker` if a target browser blocks Web Workers in a subpath). Only if SQLite WASM itself fails fundamentally would we pivot to Web-native `idb_shim` repository adapters behind the 6 existing domain ports.
- **Trigger Condition:** `VO-001` subpath verification in `TASK-010` fails with HTTP 404 on worker/WASM or IndexedDB lock error after 2 diagnostic attempts.

### Plan B-2: Custom `web/sw.js` Precache Manifest Drift (`VO-002`)
- **Risk / Failure Point:** Flutter `3.47.6`'s CanvasKit or deferred JS chunk filenames change across SDK builds, causing manual precache entries in `web/sw.js` to miss a runtime file during offline reload.
- **Primary Strategy (Plan A):** Custom `web/sw.js` precaching the explicit core shell + `CON-003` `assets/assets/...` paths + runtime cache-first fallback for `./canvaskit/*` and `./*.js` within scope `./`.
- **Contingency Strategy (Plan B):** Add a lean, standalone Dart helper script `tools/generate_sw_precache.dart` (run right after `flutter build web`) that walks `build/web/` and injects the exact file list into `build/web/sw.js` with zero manual path maintenance.
- **Trigger Condition:** DevTools Offline hard-reload in `TASK-011` (`VO-002`) logs any failed fetch for a CanvasKit or JS chunk inside `/miqotul-khoir-tv-masjid-web/`.

### Plan B-3: Unexpected Android APK Size Regression from Web Dependencies (`VO-003`)
- **Risk / Failure Point:** Adding `sqflite_common_ffi_web` or `web` to `pubspec.yaml` transitively pulls native code assets into `app-release.apk` (`> HEAD_APK_BASELINE_BYTES`).
- **Primary Strategy (Plan A):** Add `sqflite_common_ffi_web` and `web` under `dependencies:` (leaving `pubspec.yaml:57` untouched per `D-004`/`G3`) and verify `<= 0` net native-library delta via `VO-003`.
- **Contingency Strategy (Plan B):** Inspect `build/app/outputs/flutter-apk/app-release.apk` (`unzip -l`) to isolate the exact added native library; pin compatible transitive versions or swap `sqflite_common_ffi_web` version constraint so zero native Android `.so` files are pulled.
- **Trigger Condition:** `TASK-001` post-dependency arm64 release APK exceeds `HEAD_APK_BASELINE_BYTES` by more than pure Dart/metadata noise or adds any `.so` binary.

### Plan B-4: Firebase Web SDK Offline Cold-Boot Stall (`AC-014`)
- **Risk / Failure Point:** Calling `Firebase.initializeApp(options: DefaultFirebaseOptions.web)` while offline causes unhandled console promise rejections or stalls browser worker threads despite `kWebTelemetryTimeout = 5s`.
- **Primary Strategy (Plan A):** Defer `Firebase.initializeApp(web)` + `logAppOpen(platform: 'web')` into post-first-frame `unawaited(bootstrap.startTelemetry(ctx))` wrapped in `.timeout(kWebTelemetryTimeout)` and full `try/catch` → `ConsoleErrorReporter`.
- **Contingency Strategy (Plan B):** Guard `startTelemetry` on Web with `web.window.navigator.onLine == true` before invoking `Firebase.initializeApp`, skipping Firebase Web initialization altogether on offline cold starts while keeping online Analytics 100% active.
- **Trigger Condition:** Offline reload test (`VO-001` / `AC-014`) emits uncaught browser console errors or delays `SplashPage` startup.

---

## 5. Symmetry, Invariants & Problem Variation (Pólya, p. 199–214)

- **Symmetric Operations & Round-Trip Invertibility ($f^{-1}(f(x)) = x$):**
  - `SlideshowFileStorageServiceWebImpl.importImage(bytes)` $\leftrightarrow$ `readImageBytes(storedPath)` returns byte-identical `Uint8List`; `deleteStoredImage(storedPath)` evicts both SQLite BLOB row and 3-slot RAM cache idempotently.
  - `ScreenWakeLockService.enable()` $\leftrightarrow$ `disable()` acquires and releases wake lock sentinel + `visibilitychange` listener symmetrically (zero leaked browser listeners).
  - `AudioUnlockController`: `locked` $\rightarrow$ `unlocked` on gesture; `markBlockedByAutoplay()` restores `locked` if browser rejects playback.
  - `DatabaseHelper.open` $\leftrightarrow$ `close()` + concurrent-init mutex symmetry.
  - `WebViewportFrame` scoped `MediaQuery` box calculation preserves exact `width / height == 16 / 9` across both landscape and portrait constraints.
- **Variation of the Problem (Boundary & Edge-Case Test Matrix):**
  - *Upload bytes:* `0` bytes (rejected), `5,242,880` bytes (accepted), `5,242,881` bytes (`fileTooLarge`), corrupt JPEG header (`invalidImageData`), `.gif`/`.bmp` (`unsupportedExtension`).
  - *Viewport sizes:* `1920×1080` (exact 16:9), `1366×768` (laptop), `2560×1080` (ultrawide letterbox), `1080×1080` (square), `390×844` (portrait letterbox + dismissible banner).
  - *Keyboard & focus:* Web `Escape` on `MainDisplayPage` (ignored) vs. `PinGatePage`/`SettingsMenuPage` (pops) vs. Android TV (unchanged); 6 desktop keypresses on `PinInputWidget` = exact 6 digits; mouse click field A → field B without focus theft.
  - *Network state:* Online vs. Offline cold boot (Firebase Web `5s` timeout swallowed, zero uncaught errors).
- **SOLID Checks at Blueprint Stage:**
  - *Single Responsibility (SRP):* Bootstrap wiring (`lib/bootstrap/`), browser APIs (`lib/core/platform/`), storage adapters (`lib/data/services/`), and UI framing (`WebViewportFrame` vs. `WebPortraitGuidanceOverlay`) each have one reason to change.
  - *Dependency Inversion (DIP):* `AudioAlertServiceImpl`, `StoredSlideshowImage`, and all 6 Cubits depend strictly on abstract domain ports (`ErrorReportingService`, `SlideshowFileStorageService`, 6 repository ports).

---

## 6. Risks, Locked Decisions & Verification Obligations

*Zero open `[ASSUMPTION-XXX]` tags remain in Spec v1.4.0. All 8 locked decisions (`D-001`–`D-008`) and 3 empirical Verification Obligations (`VO-001`–`VO-003`) are mapped to explicit plan controls:*

- **`[VO-001 / RISK-001]` SQLite WASM under Subpath without COOP/COEP (`D-002`, `REQ-002`):** Verified early in `TASK-010` / `VERIFY-P2` at `http://localhost:<port>/miqotul-khoir-tv-masjid-web/` with Plan B-1 ready.
- **`[VO-002 / RISK-002]` Flutter `3.47.6` Custom Service Worker Offline Reload (`D-005` / `G1`):** Verified in `TASK-011` / `VERIFY-P2` (both offline hard-reload and silent background update without forced tab refresh) with Plan B-2 ready.
- **`[VO-003 / RISK-003]` Android Arm64 Release APK Delta (`D-004` / `G3`):** Baseline recorded in `STEP-0` and re-measured in `TASK-001` and `VERIFY-P4` (keeping `pubspec.yaml:57` untouched for Windows release builds) with Plan B-3 ready.
- **`[RISK-004]` Firebase CLI Interactive Auth for `flutterfire configure` (`D-002`, `PG-1`):** Mitigated by isolating `flutterfire configure` into non-blocking `TASK-001b` `[INTERACTIVE AUTH]` (required before `VERIFY-P4`, does not stall `TASK-001`–`020`). Must keep `DefaultFirebaseOptions.android` byte-identical.
- **`[RISK-005]` Existing Slideshow Widget Tests Breaking on `StoredSlideshowImage` Migration (`E2`):** Mitigated via Expand-Migrate-Contract across `TASK-008` → `TASK-009` → `TASK-010` so every single commit keeps `check:task` 100% green while honoring Floor-Guard Rule 9 (zero weakened assertions).

---

## 7. Rollback & Recovery Strategy

If execution encounters an unrecoverable blocker:
1. **Revert atomic vertical-slice commits:** `git revert <commit-range>` (each `TASK-001`–`TASK-020` is an independent, bisectable green commit).
2. **Database schema v12 safety:** `slideshow_image_blobs` is strictly additive (`CREATE TABLE IF NOT EXISTS`) and unused by Android TV (`0` rows). Existing Android TV v11 databases remain 100% unaffected; reverting `DatabaseHelper._databaseVersion` back to `11` on fresh dev DBs requires only deleting the local dev/browser IndexedDB database.
3. **Web host & Firebase config rollback:** Delete generated `web/` directory and revert `lib/firebase_options.dart`, `firebase.json`, and `pubspec.yaml` (`flutter pub get`) to return cleanly to Android TV + Desktop baseline.
4. **GitHub Pages target repo safety:** Because deployment is manual copy into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`, any faulty Web release can be rolled back immediately in that repo via `git revert HEAD && git push` without touching the source repository.

---

## 8. 🚩 Pre-Flight Self-Correction Checklist (Anti-Patterns)

- [x] **No Horizontal Slicing:** Every phase and task (`TASK-001`, `TASK-001b`, `TASK-002`–`TASK-020`) delivers a runnable, test-verified vertical capability; Phase 1 (`Land`) proves end-to-end bootstrap + DB v12 + error seam, and Phase 2 delivers full Web build + Slideshow + Offline PWA.
- [x] **No Bloated Tasks (XL):** Zero tasks touch `>= 8` files (3 Size S, 16 Size M, 2 Size L at 7 files each).
- [x] **Strict Traceability:** Every task carries explicit `Ref ID` (`REQ-001`–`REQ-011`, `CON-001`–`CON-007`, `D-001`–`D-008`, `VO-001`–`VO-003`) and `AC Ref` (`AC-001`–`AC-014`). Zero orphaned tasks.
- [x] **Deterministic Dependencies:** Every `Dep` entry points strictly bottom-up to previously scheduled tasks; Expand-Migrate-Contract keeps `check:task` green at every commit.
- [x] **Mandatory Verification & Approval:** Every phase (1–4) ends with explicit `VERIFY` (`check:task` / `check:full`) and `APPROVAL` (`🛑`) pause gates.
