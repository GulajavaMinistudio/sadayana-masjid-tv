# 🔭 Project Discovery Draft: Flutter Web Offline-First PWA Support (GitHub Pages Target)

**Document Type:** Phase 0 Discovery Draft  
**Target Repository:** `miqotul_khoir_tv` (`sadayana-masjid-tv`)  
**Status:** **Draft — Ready for Review & Specification Handoff**  
**Architect:** Veteran Principal Fullstack Engineer  
**Date:** 2026-12-07

---
<!-- markdownlint-disable -->

## 1. Problem Statement & Business Opportunity (Getting Acquainted)

*Pólya Heuristic: Familiarity and Conception (Pólya, 1945, p. 33). Understand the problem as a whole, its primary purpose, and its overarching value.*

- **The Problem:** Miqotul Khoir TV (MKT) currently ships exclusively as an Android TV APK (`gulajava.mini.miqotul_khoir_tv`) with desktop FFI support for local development `[VERIFIED: docs/ARCHITECTURE.md:22]`. Mosques that already own non-Android hardware — such as mini-PCs, laptops, Raspberry Pi units, ChromeOS devices, or modern non-Android Smart TVs (LG WebOS / Samsung Tizen) — cannot run MKT without buying an Android TV set-top box. In addition, prospective DKM operators cannot preview the full signage experience directly in a browser.
- **Business Value & Why Now:** Because MKT already enforces strict Clean Architecture boundaries (`lib/domain/` is 100% pure Dart, `lib/presentation/cubits/` depends only on domain ports) `[VERIFIED: docs/ARCHITECTURE.md:124,155-156]`, roughly 75–80% of the codebase is already web-compatible. Shipping a standalone **Offline-First Progressive Web App (PWA)** hosted statically on **GitHub Pages** expands reach to any modern browser device at **$0 backend/hosting cost**, while preserving MKT's core offline-first identity.
- **Target Persona & Users:**
  - **DKM Administrators (Operators):** Configure mosque identity, location, Ihtiyat, Iqomah, Treasury, Imam Schedule, Wisdom Quote, and Slideshow Announcement directly in the local browser using keyboard, mouse, or touch.
  - **Congregation (Viewers):** Read the 9-state Display State signage fullscreen on a mosque TV/monitor connected to a mini-PC, laptop, Raspberry Pi, or modern TV browser.

### 1.1 Premise Critique & Failure Inversion ("Why Might This Fail?")

Before committing to implementation, four production failure modes unique to browser-hosted mosque signage must be explicitly accounted for:

1. **Browser Audio Autoplay Policy (`[HYPOTHESIS]` — High Operational Risk):** Modern browsers block audio playback until a user gesture occurs. On an unattended mosque mini-PC that auto-reboots into a browser tab, Pre-Adzan and Pre-Iqomah audio alerts via `audioplayers_web` will fail silently unless mitigated (e.g., an explicit first-interaction audio unlock prompt in Web UI + kiosk documentation for `--autoplay-policy=no-user-gesture-required`).
2. **Browser Persistence Volatility vs. Multi-Device Expectation (`[HYPOTHESIS]` — High UX Risk):** Client-side storage (IndexedDB via `sqflite_common_ffi_web`) is scoped to a single browser profile on a single device. Clearing browser site data or opening Incognito mode wipes all mosque settings, Imam Schedule, and Slideshow Announcement images. Users may also mistakenly expect web changes made on a phone to sync to a mosque TV; clear UX copy and optional settings export/import (deferred or scoped in spec) are needed to prevent data-loss surprises.
3. **First-Load Asset Weight on Mosque Networks (`[VERIFIED: docs/ARCHITECTURE.md:289,333]`):** Uncompressed PNG assets currently total **11.55 MB** (`mosque_silhouette.png` 6.63 MB, `mktv_icon_large_transparent.png` 2.34 MB, `mktv_icon_large.png` 1.47 MB, `gulajavas-scaled.png` 0.96 MB). Combined with Flutter Web runtime (~2–4 MB), Poppins fonts (~0.75 MB), and `sqlite3.wasm` (~1 MB), unoptimized first load reaches **~15–18 MB**. Optimizing PNG assets to WebP/compressed PNG is a high-leverage prerequisite that simultaneously improves the Android APK size ratchet.
4. **GitHub Pages Hosting Constraints (`[HYPOTHESIS]` — Requires Spike Verification):**
   - **No Custom HTTP Headers (No COOP/COEP):** GitHub Pages does not support `Cross-Origin-Opener-Policy` / `Cross-Origin-Embedder-Policy` headers, meaning `SharedArrayBuffer` (needed by multithreaded `--wasm` / Skwasm and OPFS-backed SQLite) is unavailable. The Web build must target standard CanvasKit JS and IndexedDB-backed `sqflite_common_ffi_web` (no COOP/COEP required).
   - **Project Site Subpath (`--base-href`) & Manual Copy Hygiene:** The target host is the dedicated GitHub Pages project-site repository `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (served at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`). Local release builds MUST therefore use `--base-href "/miqotul-khoir-tv-masjid-web/"`, with relative paths (`./`) in `manifest.json`, Service Worker scope, `sqlite3.wasm`, and `sqflite_sw.js`. Additionally, the output must include `.nojekyll` and the target repo folder should be cleared (preserving `.git/`, `CNAME` if ever added, and `.nojekyll`) before copying each new `build/web/` release so stale Service Worker manifests or old hashed JS/WASM chunks do not accumulate.

---

## 2. The Unknown, Known Data, and Operational Bounds

*Pólya Heuristic: Isolate the principal parts of the problem: What is the unknown? What are the data? What is the condition?*

| Element | Description |
| :--- | :--- |
| **The Unknown** | The Clean Architecture seams, conditional platform adapters, storage/media wiring, PWA offline strategy, and repeatable local Web build workflow (`build/web/` → dedicated GitHub Pages repo) required to run MKT as a standalone Offline-First Web PWA alongside Android TV from a single Flutter codebase. |
| **Known Data** | - Single Flutter repository (Dart SDK `^3.11.0`, Flutter `3.47.6`) `[VERIFIED: pubspec.yaml:22, docs/ARCHITECTURE.md:31]`<br>- Pure-Dart domain layer (13 entities, 2 use cases, 6 repository ports, 2 service ports) `[VERIFIED: docs/ARCHITECTURE.md:123-124]`<br>- SQLite v11 schema (5 tables: `settings`, `cities`, `slideshow_images`, `imams`, `imam_schedules`) `[VERIFIED: lib/data/datasources/database_helper.dart:23,391-568]`<br>- Resolved plugin web support: `audioplayers_web`, `firebase_core_web`, `firebase_analytics_web`, `image_picker_for_web` `[VERIFIED: .flutter-plugins-dependencies]`<br>- Existing `landingpage/` static promo directory `[VERIFIED: docs/ARCHITECTURE.md:221]` |
| **The Conditions & Invariants** | 1. **Zero Android TV Regression:** All existing §8.3 quality ratchets (562/562 tests, 0 analyzer errors, domain purity, unminified APK size floor) MUST NOT regress `[VERIFIED: docs/ARCHITECTURE.md:272-283]`.<br>2. **Dependency Rule Preserved (`INV-001`–`INV-004`):** `lib/domain/` remains pure Dart; `lib/presentation/` never imports `lib/data/` directly `[VERIFIED: docs/ARCHITECTURE.md:155-158]`.<br>3. **100% Static & Offline-First After Initial Load:** Zero backend servers; runs on GitHub Pages HTTPS (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) with PWA offline caching.<br>4. **Zero CI Overhead / Self-Contained Local Build:** No GitHub Actions workflow required; `flutter build web --release --base-href "/miqotul-khoir-tv-masjid-web/"` produces a self-contained `build/web/` bundle ready to copy directly into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.<br>5. **Zero SQLite Query Duplication:** Reuse all 6 SQLite local data sources and schema v11 migrations via `sqflite_common_ffi_web`.<br>6. **No `dart:io` Leak in Web Compilation Unit:** Every `dart:io`, `path_provider`, `sqflite_common_ffi`, and `firebase_crashlytics` reference must be isolated behind platform-safe conditional imports or `kIsWeb` guards. |

---

## 3. Codebase Exploration & Architectural Critique

*Pólya Heuristic: Decomposing and Recombining (p. 75) & Analogy (p. 37). Examine existing components, critique architectural debt, and look for analogous solutions.*

### 3.1 Existing Topography Analysis

#### Ready-Out-of-the-Box Modules (`[VERIFIED]`)
- **`lib/domain/**`**: Pure Dart (`equatable`, `intl`, `adhan`, `hijri`). Zero Flutter/SQLite/Firebase/`dart:io` imports `[VERIFIED: docs/ARCHITECTURE.md:124,155]`.
- **`lib/data/datasources/wisdom_quote_local_data_source.dart:18`**: Loads `assets/data/wisdom_quotes.json` via `rootBundle.loadString` — 100% web-safe.
- **`lib/presentation/cubits/slideshow_section/slideshow_section_cubit.dart:199-208`**: Already reads picked image bytes via `await image.readAsBytes()` (`XFile`) rather than `dart:io` `File` — already compatible with `image_picker_for_web`.
- **`lib/presentation/widgets/focusable_widget.dart:88-113`**: Wraps both keyboard `Focus` and pointer `GestureDetector(onTap: ...)` — works for keyboard, mouse, and touch.
- **`lib/presentation/pages/main_display_page.dart:97-99`**: Supports tap/click anywhere on display to reveal Settings icon.
- **`lib/presentation/widgets/glassmorphism_card.dart:48,95`**: Already exposes `useBlur` toggle to disable expensive `BackdropFilter` blur on low-GPU browsers if needed.

#### Hard Blockers & Seam Vulnerabilities (`[VERIFIED]`)
1. **Composition Root Coupling (`lib/main.dart`)**:
   - Imports `dart:io` (`L10`), `package:sqflite_common_ffi/sqflite_ffi.dart` (`L11`), and `package:firebase_crashlytics/firebase_crashlytics.dart` (`L3`) unconditionally.
   - Calls `Platform.isWindows || Platform.isLinux || Platform.isMacOS` (`L66`) and `Platform.operatingSystem` (`L103`) — throws `UnsupportedError` on Web.
   - Calls `SystemChrome.setPreferredOrientations(...)` (`L79-82`) — no-op/unsupported on desktop browsers.
   - Registers `FirebaseCrashlytics.instance` in `FlutterError.onError` and `PlatformDispatcher.instance.onError` (`L86-93`) — `firebase_crashlytics` has **zero Web support** `[VERIFIED: .flutter-plugins-dependencies]`.
2. **SQLite Initialization Coupling (`lib/data/datasources/database_helper.dart`)**:
   - Calls `getDatabasesPath()` (`L56`) and `openDatabase(...)` (`L59`) assuming native `sqflite` or desktop `databaseFactoryFfi`. On Web, `databaseFactory` must be set to `databaseFactoryFfiWeb` (and `openDatabase` path semantics differ: web uses a virtual database name rather than filesystem `getDatabasesPath()`).
   - *NOTICED BUT NOT TOUCHING:* `pubspec.yaml:57` currently lists `sqflite_common_ffi: ^2.4.7` under `dependencies:` despite the comment at `pubspec.yaml:68-76` and `docs/ARCHITECTURE.md:41,297` describing it as a `dev_dependency`. This discrepancy should be audited during `/to-spec` so APK size (`EX-005`) is protected when introducing `sqflite_common_ffi_web`.
3. **Filesystem & `Image.file` Leak into Presentation Layer (Clean Architecture Seam Leak!)**:
   - `lib/data/services/slideshow_file_storage_service_impl.dart:1,6,67-75,91-94` relies on `dart:io` (`File`, `Directory`) and `path_provider` (`getApplicationDocumentsDirectory()`), neither of which exists on Web `[VERIFIED: .flutter-plugins-dependencies]`.
   - **Critical Seam Leak:** Three presentation files directly import `dart:io` and construct `Image.file(File(image.storedPath))`:
     - `lib/presentation/pages/main_display/layouts/slideshow_layout.dart:1,77-78`
     - `lib/presentation/pages/slideshow_preview_page.dart:1,58-59`
     - `lib/presentation/pages/settings/sections/slideshow_section.dart:1,624-625`
   - *Critique:* `SlideshowImage.storedPath` (`lib/domain/entities/slideshow_image.dart:18`) leaks a filesystem-path assumption directly into UI widgets. Replacing direct `Image.file(File(...))` calls with a dedicated platform-abstracted widget/provider seam (e.g., `StoredSlideshowImage` backed by conditional import: `Image.file` on IO vs. `Image.memory` / IndexedDB blob lookup on Web) fixes both the Web blocker and the Clean Architecture leak cleanly.
4. **Crashlytics Hard Dependency in Audio Service (`lib/data/services/audio_alert_service_impl.dart`)**:
   - Directly imports and calls `FirebaseCrashlytics.instance` at `L4, L66-72, L170-188`.
   - *Critique:* Mixing telemetry directly into the audio service violates DIP/SRP and breaks Web compilation/runtime. Extracting a lightweight `ErrorReportingService` port (with `CrashlyticsErrorReporter` on IO and `ConsoleErrorReporter` on Web) decouples both `main.dart` and `AudioAlertServiceImpl`.
5. **Missing Web Host & Firebase Web Configuration**:
   - No `web/` directory exists in the repository root `[VERIFIED: root directory scan]`.
   - `lib/firebase_options.dart:19-24` explicitly throws `UnsupportedError` when `kIsWeb` is true, and `firebase.json` only configures Android `[VERIFIED: firebase.json:1]`.

### 3.2 Analogous Solutions & Prior Art
- **Internal Analogies:**
  - Desktop SQLite FFI bootstrapping (`lib/main.dart:66-69`) already demonstrates swapping `databaseFactory` at startup while leaving all 6 SQLite data sources untouched. Web follows the exact same pattern via conditional import (`databaseFactory = databaseFactoryFfiWeb`).
  - `GlassmorphismCard.useBlur` (`lib/presentation/widgets/glassmorphism_card.dart:48`) already shows graceful GPU degradation without altering widget layout contracts.
- **External Analogies:**
  - Standard Flutter multi-platform Clean Architecture uses **Dart conditional imports** (`import 'foo_stub.dart' if (dart.library.io) 'foo_io.dart' if (dart.library.js_interop) 'foo_web.dart';`) at the Composition Root and Infrastructure Services only — keeping 100% of domain/use-cases/cubits platform-agnostic.
  - Local static build + dedicated Pages repository workflow: running `flutter build web --release --base-href "/miqotul-khoir-tv-masjid-web/"` produces a self-contained `build/web/` directory (including `sqlite3.wasm`, `sqflite_sw.js`, `manifest.json`, Service Worker, and `.nojekyll`) that can be copied cleanly into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web` without adding CI pipelines or polluting the source repo's git history.

---

## 4. Candidate Architectures & Trade-Off Matrix

*Pólya Heuristic: The Inventor's Paradox (p. 121) — Evaluate whether a more general architectural abstraction provides a cleaner, more maintainable solution than narrow ad-hoc modifications.*

### 4.1 Product & Architecture Options

| Dimension | Option A: Lightweight Read-Only Demo | Option B: Standalone Offline-First Web PWA (`sqflite_common_ffi_web`) `[SELECTED / RECOMMENDED]` | Option C: Cloud-Synced Web Display + Remote DKM Admin |
| :--- | :--- | :--- | :--- |
| **Summary** | Stripped-down browser preview on landing page with in-memory defaults; no persistence or slideshow uploads. | Full MKT feature parity in browser; SQLite v11 runs via `sqflite_common_ffi_web` (WASM + IndexedDB); Slideshow images stored in IndexedDB; offline-first PWA hosted statically on GitHub Pages. | Full backend (Firebase Firestore + Cloud Storage + Auth + Multi-tenant masjid accounts) enabling phone-to-TV remote management. |
| **Clean Architecture Seams** | Introduces feature flags/stubs that diverge Web UX from Android TV. | **Reuses 100% of Domain, Cubits, and 6 SQLite Data Sources.** Isolates IO vs. Web cleanly via conditional imports at 4 narrow seams (Bootstrap/DB, ErrorReporter, SlideshowFileStorage, SlideshowImageView). | Requires new Cloud Repository adapters, auth flows, sync conflict resolution, and offline write queues. |
| **Hosting & Cost** | Free (GitHub Pages). | **Free (GitHub Pages + automatic HTTPS).** Zero backend cost. | Ongoing cloud costs, Firebase Security Rules, account support, privacy compliance. |
| **Complexity & Risk** | Low effort, but limited operational utility. | **Moderate effort, high long-term maintainability.** Risks (autoplay, SW cache updates, COOP/COEP absence) are well-bounded and testable via spikes. | Very high effort — effectively a separate SaaS product. |
| **Reversibility (Two-Way Door?)** | Easy to discard. | **High reversibility:** Web adapters live cleanly beside IO adapters; can later move from GitHub Pages to Cloudflare Pages or add Cloud Sync (Option C) behind existing repository ports. | Low reversibility (locks in backend schema, auth, and cloud billing). |
| **Recommendation** | Alternative (Promo only) | **[RECOMMENDED — User Selected]** | Deferred (Future Phase / v2 SaaS) |

### 4.2 Web Storage Sub-Option Decision (Option B)

- **Selected Storage Strategy — `sqflite_common_ffi_web` (SQLite WASM + IndexedDB):** Preserves single-source SQLite v11 schema and all 6 data sources (`settings`, `cities`, `slideshow_images`, `imams`, `imam_schedules`) with zero duplicate repository maintenance.
- **Rejected Alternative — Native Web Storage Adapters (`sembast_web` / `idb_shim`):** Rejected for now because duplicating 6 repository implementations creates ongoing drift risk whenever schema v12+ features are added to Android TV.

---

## 5. Technical Feasibility Spikes & Open Risks

*Pólya Heuristic: Auxiliary Problem (p. 50). Can we introduce an easier, temporary stepping stone or prototype to resolve high-risk unknowns?*

Before locking the final implementation plan, the following 4 high-risk unknowns must be verified (either during `/to-spec` validation or as disposable `// SPIKE` tasks):

1. **Spike 1 — `sqflite_common_ffi_web` + IndexedDB on GitHub Pages (No COOP/COEP Headers):**
   - **Unknown:** Does `sqflite_common_ffi_web` with Flutter `3.47.6` (standard CanvasKit JS build) cleanly initialize schema v11, seed 514 cities (`cities.json`), run `PRAGMA foreign_keys = ON`, and persist across reloads under the exact project-site subpath `--base-href "/miqotul-khoir-tv-masjid-web/"` **without** `Cross-Origin-Opener-Policy` / `Cross-Origin-Embedder-Policy` headers?
   - **Spike Check:** Minimal web build serving `sqlite3.wasm` and `sqflite_sw.js` via local static HTTP server mounted under `/miqotul-khoir-tv-masjid-web/` (simulating `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` headers).
2. **Spike 2 — Flutter 3.47.6 PWA Service Worker Strategy & Cache Invalidation:**
   - **Unknown:** Since Flutter's built-in `flutter_service_worker.js` is deprecated in recent SDK versions, what offline caching mechanism works cleanly in Flutter `3.47.6` (custom lightweight Service Worker / Workbox) to cache `index.html`, JS/CanvasKit, `sqlite3.wasm`, `sqflite_sw.js`, `assets/fonts/`, `assets/data/`, `assets/sound/`, and `assets/images/` for 100% offline reload after initial visit?
   - **Spike Check:** Build release web bundle, load once, toggle DevTools "Offline", hard-reload, and verify full app boot + prayer calculation + audio playback.
3. **Spike 3 — Slideshow Announcement Image Storage & Rendering on Web:**
   - **Unknown:** What is the cleanest web storage backing for `SlideshowFileStorageService` (storing raw bytes in a dedicated IndexedDB object store or SQLite BLOB column/table vs. Data URL) so 3 slots of 1–3 MB images load reliably in `SlideshowLayout`, `SlideshowPreviewPage`, and `SlideshowSection` without exhausting memory or breaking `SlideshowImage` domain invariants?
   - **Spike Check:** Import 3 high-res PNG/JPG images via `image_picker_for_web`, reload browser tab, and confirm all 3 slots render via `Image.memory` and clean up properly on deletion.
4. **Spike 4 — Browser Autoplay Unlock, Screen Wake Lock & Viewport Scaling:**
   - **Unknown:** How should Web handle (a) browser autoplay restrictions on `AudioAlertServiceImpl` (e.g., unobtrusive "Aktifkan Suara Alarm" banner or gesture-unlock state), (b) `navigator.wakeLock.request('screen')` so mosque monitors do not sleep, and (c) non-16:9 browser windows (e.g., letterboxing or responsive warning when opened in portrait mode)?
   - **Spike Check:** Verify `audioplayers_web` behavior on cold reload vs. post-click in Chromium/Edge and confirm `ScreenUtilInit(designSize: Size(1920, 1080))` behavior at 1280×720, 1920×1080, 1366×768, and portrait viewports.

### 5.1 Pre-Existing Tech Debt Impacting Web
- **Uncompressed PNG Assets (`assets/images/`, 11.55 MB total):** Strongly recommended to optimize/convert to WebP (or compressed PNG) either as a prerequisite or Phase 1 task of the Web rollout so GitHub Pages first load drops dramatically and Android APK size gains headroom under the 41.24 MB ratchet.
- **No CI Pipeline Checked In (`docs/ARCHITECTURE.md:235`):** Aligned with the maintainer's preference — **no GitHub Actions workflow is needed**. Web release artifacts will be built locally (`flutter build web --release`) and copied manually to a separate dedicated GitHub Pages repository, keeping this source repository clean and CI-free.
- **Firebase Web Config Decision:** Decide during `/to-spec` whether Web should initialize Firebase Analytics (requires registering a Web App in Firebase project `mqotulkhoir7` via `flutterfire configure`) or disable Firebase entirely on Web (`kIsWeb`) to keep the Web bundle smaller and strictly privacy-minimal.

---

## 6. Strategic Recommendation & Handoff to Specification

- **Selected Architectural Path:** **Option B (Standalone Offline-First Web PWA)** using **`sqflite_common_ffi_web`** (SQLite WASM + IndexedDB), built locally with `--base-href "/miqotul-khoir-tv-masjid-web/"` into a self-contained `build/web/` bundle and deployed manually to the dedicated GitHub Pages project-site repo (`https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web`, served at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`).
- **Target Architecture Seams to Introduce in `/to-spec`:**
  1. `PlatformBootstrap` seam (conditional import: IO vs. Web) — isolates `Platform.*`, `sqflite_common_ffi` vs. `sqflite_common_ffi_web`, `SystemChrome`, and `Firebase` initialization.
  2. `ErrorReportingService` port in `lib/domain/services/` (or `lib/core/`) — decouples `main.dart` and `AudioAlertServiceImpl` from `firebase_crashlytics`.
  3. `SlideshowFileStorageService` Web adapter + `SlideshowImageProvider` / `StoredSlideshowImage` UI seam — eliminates all 3 `Image.file(File(...))` leaks in `lib/presentation/` and `path_provider`/`dart:io` usage on Web.
  4. `WebHost` & PWA layer (`web/index.html`, `web/manifest.json`, `web/.nojekyll`, Service Worker, `sqlite3.wasm`, `sqflite_sw.js`, Wake Lock / Autoplay UX guard, configurable `--base-href`) producing a drop-in `build/web/` bundle for manual copy to the dedicated GitHub Pages repo.
- **High-Impact Decisions (ADR Candidates — Triple-Gate Compliant):**
  - **ADR-0003 (Candidate):** *Adopt `sqflite_common_ffi_web` (IndexedDB-backed SQLite WASM) over Parallel Web-Native Storage Adapters* — hard to reverse once deployed to user browsers, involves non-obvious GitHub Pages COOP/COEP trade-off.
  - **ADR-0004 (Candidate):** *Static PWA Deployment on GitHub Pages (CanvasKit JS + Subpath-Safe Custom Service Worker)* — documents why Skwasm multithreading is deferred due to GitHub Pages header limits and preserves easy migration to Cloudflare Pages if ever needed.
- **Domain Vocabulary Candidates (`CONTEXT.md`):**
  - No new mosque domain terms are needed; all 20 existing terms in `CONTEXT.md` apply identically on Web. Optional platform-level term if desired later: **Web Kiosk Mode** (running the PWA fullscreen on a dedicated browser host).

### 6.1 Downstream Readiness Checklist (for `/to-prd` or `/to-spec`)
- [x] **The Unknown:** Target architecture (Offline-First Web PWA on GitHub Pages via `sqflite_common_ffi_web`) is clearly defined.
- [x] **The Data:** All 5 hard blockers, exact file locations, plugin support matrix, and asset weights are verified from source.
- [x] **The Condition:** Zero Android TV regression, Clean Architecture invariants (`INV-001`–`INV-009`), GitHub Pages constraints (HTTPS, no COOP/COEP, `--base-href`), and offline-first PWA bounds are documented.
- [x] **Clean Architecture Seams:** Four surgical platform-abstraction seams are identified without breaking domain purity.
- [x] **Risks & Spikes:** Four concrete feasibility spikes (SQLite WASM on GitHub Pages subpath, Flutter 3.47.6 SW caching, Slideshow Web storage, Autoplay/Wake Lock) are scoped for validation.

### 6.2 Forking Handoff Actions (`/to-prd` or `/to-spec`)
Choose the downstream path matching your project's workflow:

- **Path A (Optional Product Requirements — User Stories & SMART AC for Web/PWA UX, Audio Prompt, Responsive Viewport):**
  ```text
  /to-prd @docs/discovery/flutter-web-pwa-discovery.md Formulate Product Requirements Document (PRD) detailing user stories and acceptance criteria for the Offline-First Flutter Web PWA on GitHub Pages.
  ```

- **Path B (Direct Technical Specification — Fast-Track Architectural Blueprint & Seam Contracts):**
  ```text
  /to-spec @docs/discovery/flutter-web-pwa-discovery.md Formulate formal technical specification, conditional-import contracts, Clean Architecture seams, and GitHub Pages deployment blueprint directly from this Discovery Draft.
  ```
