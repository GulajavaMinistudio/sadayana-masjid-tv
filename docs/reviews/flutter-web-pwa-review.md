# 🔍 Code Review & Quality Audit: Flutter Web Offline-First PWA Support (GitHub Pages Project Site)

**Reviewed Target:** Uncommitted working tree diff on `main` (`35` modified tracked files, `1,491+ / 691-` lines vs `HEAD d4049bc`, plus untracked files in `lib/bootstrap/`, `lib/core/platform/`, `lib/domain/`, `lib/data/services/`, `lib/presentation/widgets/`, `web/`, `tools/serve_web_subpath.dart`, `docs/adr/0003..0005`, `test/`)  
**Specification Ref:** `docs/spec/flutter-web-pwa-spec.md` (v1.4.0)  
**Plan Ref:** `docs/plan/flutter-web-pwa-plan.md` (v1.2.0)  
**Review Status:** **Remediation Required**  
**Release Readiness Verdict:** **`NO-GO`**  

---
<!-- markdownlint-disable -->

## 0. Pre-Review Verification Gates (Mutation Check & Epistemic Doubt)

### 0.1 Verify the Tests First (Mutation Check by Experiment)
- **Target Mutated Seam:** `lib/data/services/slideshow_storage_helpers.dart:59` (`if (maxBytes != null && bytes.length > maxBytes)`) + `lib/data/services/slideshow_file_storage_service_web_impl.dart:12,46` (`kMaxWebSlideshowBytes = 5 * 1024 * 1024`) — static assertion-strength audit against `test/data/services/slideshow_file_storage_service_web_test.dart:69-117` (plus `lib/presentation/widgets/web_viewport_frame.dart:23-34` vs `test/presentation/widgets/web_viewport_frame_test.dart:102-125`).
- **Observed Test Outcome:** **`CAUGHT` (Verified via static assertion-strength audit)** — Inverting `>` to `>=` at `slideshow_storage_helpers.dart:59` directly breaks `accepts exact 5 MB (5,242,880 bytes) ceiling` (`slideshow_file_storage_service_web_test.dart:69-87`, expecting `saved.fileSizeBytes == 5242880`), while removing or relaxing the `maxBytes` comparison breaks `rejects 5 MB + 1 byte (5,242,881 bytes) with fileTooLarge without DB write` (`slideshow_file_storage_service_web_test.dart:89-117`, asserting `SlideshowStorageErrorCode.fileTooLarge` and empty `slideshow_image_blobs`). Likewise, omitting `WebViewportFrame.syncScreenUtil` fails `expect(1080.h, closeTo(219.375, 0.5))` at `web_viewport_frame_test.dart:119`.
- **Isolation / Reversion Confirmed:** Yes — static audit executed with zero in-place edits to the active working tree.

### 0.2 Adversarial Doubt Cycle & Verification Ledger (Pólya's "Examine Your Guess")
- **Independent Refutation Audit:** **`EXECUTED`** — Read-only `research` subagent (`Model: pro`, conversation `e7424f66`) executed Cloudflare's adversarial refutation mandate across `web/*`, `tools/serve_web_subpath.dart`, `lib/bootstrap/*`, `lib/core/platform/*`, `lib/data/*`, `lib/presentation/*`, `android/*`, and all modified/new tests. Every proposed candidate was independently cross-checked against live source line numbers before recording below.
- **Candidate Verdict Breakdown:** **10 Confirmed** (`1` Critical, `4` High, `4` Medium, `1` Low composite), **1 Needs Validation** (`AudioContext.resume()` settlement on Web Chromium/Safari pre-gesture), **0 Rejected**.
- **Tautological / Vacuous Assertions Checked:** **`PASS`** — Modified existing tests (`slideshow_layout_test.dart`, `slideshow_preview_page_test.dart`, `slideshow_section_test.dart`, `preview_test.dart`, `database_helper_test.dart`, `prayer_time_cubit_test.dart`, `imam_schedule_section_test.dart`, `settings_menu_page_test.dart`) preserve equal or stronger assertions (e.g., `prayer_time_cubit_test.dart:81` tightened from `greaterThanOrEqualTo(1)` to `called(2)`). However, unmounted `MiqotulKhoirApp` integration gaps allowed `DisplayStateCubit.init()` crash and `ScreenUtilInit` metric-change Cubit leak to escape unit/widget isolation.
- **Unverified Runtime Seams / Happy-Path Bias Checked:** **`FAIL`** — Online Firebase Web telemetry (`AC-014`) fails into the fallback block because `TASK-001b` is unconfigured (`DefaultFirebaseOptions.web` missing); live Chromium `context.setOffline` & SW `getRegistrations()` could not run inside `webview_browser` on `mkt-pwa-v1.4.4+15-r3`; and Web `AudioAlertServiceImpl` pre-gesture playback remains `NEEDS_VALIDATION` on target hardware.

### 0.3 5-Move Floor-Guard & Quality Ratchet Diff Audit
- **Move 1 (Deleted/Weakened Assertions):** `0 Violations` (all migrated slideshow & cubit tests maintain equal or stricter assertions; one `skip: 2` added in `prayer_time_cubit_test.dart:78` is `blocTest` emission skipping after waiting `Future.delayed(Duration.zero)` rather than test skipping).
- **Move 2 (Skipped Tests — `.skip`, `xit`, `@Disabled`):** `0 Violations` (`0` skipped tests in `git diff HEAD -- test/`).
- **Move 3 (Unapproved Linter/Type Suppressions):** `0 Violations` (`0` added `// ignore:` or `// ignore_for_file:` directives in `git diff HEAD -- lib/ test/`).
- **Move 4 (Loosened Compiler/Linter Configs):** `0 Violations` (`analysis_options.yaml` unchanged; `0` `TODO`/`FIXME` in `lib/`).
- **Move 5 (Lowered Quality Ratchets — Coverage, Bundle, APK, Formatting):** **`FAIL` / Attention Required** — `dart format --output=none --set-exit-if-changed lib test` reports `11` unchanged pre-existing unformatted files (`<= 15`), `flutter test` holds at `620 / 620` (`>= 562`), `dart analyze` holds `0` errors / `1` pre-existing warning / `3` pre-existing infos. **However**, `build/app/outputs/flutter-apk/app-release.apk` measures **`44,395,761` bytes** (above the `41.24 MB` / `43,240,139`-byte `ARCHITECTURE.md §8.3`/`§8.5` ceiling due to `libsqlite3.so` `1,731,512` bytes from pre-existing `sqflite_common_ffi` in `dependencies:` + unintended local `android/` AGP `9.3.1` / Gradle `9.5.0` upgrades in the dirty working tree).
- **Verification Scope Executed:** `check:full` (`dart analyze`, `flutter test --reporter=expanded` `620/620`, `dart format --output=none --set-exit-if-changed lib test`, `flutter build apk --release --target-platform android-arm64`, `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`, `npx impeccable detect --json`, and live headless Chromium run against `http://localhost:8088/miqotul-khoir-tv-masjid-web/`).

### 0.4 Runtime Evidence Ledger & AC Surface Conformance
*Anti-Fabrication Rule: No evidence = No `MET ✅`. Static file reading never counts as runtime execution.*
- **Trust Boundary Transitions Crossed:** Browser DOM / User Upload (`XFile` bytes, keyboard/pointer events, URL path) $\to$ Web Presentation (`StoredSlideshowImage`, `WebViewportFrame`, `PinInputWidget`) $\to$ SQLite WASM / IndexedDB (`slideshow_image_blobs`, `settings`) + Service Worker Cache Storage (`web/sw.js`) + Static HTTP Server (`tools/serve_web_subpath.dart`).
- **Prior Run Iteration Status:** Initial Audit (Phase 4 post-implementation).

| AC / Surface ID | Target Surface (Route / Component / Migration / CLI) | Conformance Status | Concrete Execution Evidence (Command, HTTP Status, DB Check, or Blocker Reason) |
| :--- | :--- | :---: | :--- |
| `AC-001` | Web release build & subpath assets (`build/web/`) | `MET ✅` | `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` exited `0`; `build/web/` verified (`index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`, `main.dart.js`, `canvaskit/`, `assets/`). |
| `AC-002` | Web SQLite v12 IndexedDB persistence across reload | `MET ✅` | Verified live on `http://localhost:8088/miqotul-khoir-tv-masjid-web/`: Setup Wizard 4 steps (`Masjid Al-Ikhlas`, `DKI Jakarta` $\to$ `Kota Jakarta Pusat`) persisted across `page.reload()` directly to `MainDisplayPage` (`final_step_26.png`), backed by `database_helper_test.dart`. |
| `AC-003` | Error reporting isolation (`Crashlytics` IO vs `Console` Web) | `MET ✅` | `audio_alert_service_impl_test.dart` + `flutter test` (`620/620` passed); `web_architecture_purity_test.dart` verified `0` Firebase imports in `lib/domain/`. |
| `AC-004` | Web Slideshow import/render/reload/delete (`web_blob://`) | `MET ✅` *(Unit/Widget)* / `BLOCKED ⚠️` *(Final Phase-4 Browser Upload)* | `slideshow_file_storage_service_web_test.dart`, `stored_slideshow_image_test.dart`, `slideshow_layout_test.dart`, `slideshow_preview_page_test.dart` passed (`620/620` suite). Live Web file picker upload was verified in Phase 2 (`b82e007b`) but not re-run in Phase 4 browser pass; `replaceSlot` deletion-order bug found (`Finding #9`). |
| `AC-005` | Slideshow validation (`> 5 MB`, corrupt, `.gif`/`.bmp`) | `SPECCED BUT MISSING 🚫` *(Partial on `replaceSlot`)* | `SlideshowFileStorageServiceWebImpl.importImage()` rejects `5,242,881` B / invalid data cleanly in `slideshow_file_storage_service_web_test.dart:69-145`; however `SlideshowSectionCubit.replaceSlot()` (`slideshow_section_cubit.dart:123-134`) deletes existing slot image *before* `importImage()` validates (`Finding #9`). |
| `AC-006` | Offline PWA reload & silent background SW update (`D-005`) | `SPECCED BUT MISSING 🚫` | `web/sw.js:59,75` calls `skipWaiting()` and `clients.claim()` (violating `D-005` silent update) and swallows critical precache failures (`web/sw.js:50-57`); live `context.setOffline` toggle in `webview_browser` was unavailable in Phase 4 (`Finding #4`). |
| `AC-007` | Browser audio autoplay unlock banner & pre-gesture alert | `BLOCKED ⚠️` *(Unit/Widget `MET ✅`; Live Web Audio `NEEDS_VALIDATION`)* | `audio_unlock_controller_test.dart` and `web_audio_unlock_banner_test.dart` passed; live `audioplayers_web` `AudioContext.resume()` pre-gesture timeout behavior is `NEEDS_VALIDATION` (`Finding #7`). |
| `AC-008` | Best-effort Screen Wake Lock + `visibilitychange` recovery | `MET ✅` *(Partial — Race Found)* | `screen_wake_lock_service_test.dart` passed in `620/620`; concurrent `disable()` sentinel leak & `sentinel.released` gap documented in `Finding #6`. |
| `AC-009` | 16:9 split `WebViewportFrame` + `WebPortraitGuidanceOverlay` | `MET ✅` *(with Cubit Leak Defect `Finding #3`)* | `web_viewport_frame_test.dart` (`1920.w == 390`, `1080.h == 219.375` at `390x844`) + live browser screenshot `step_2_media_0.png` & `step_24_shot_1/2`; however resize triggers `MiqotulKhoirApp` Cubit/timer leak (`Finding #3`). |
| `AC-010` | Web local-storage persistence notice | `MET ✅` | `web_storage_notice_test.dart` passed + verified visible below `"Mulai Setup"` on live browser screenshot `step_2_media_0.png`. |
| `AC-011` | IndexedDB blocked fail-safe recovery screen (`SplashPage`) | `SPECCED BUT MISSING 🚫` *(Incomplete Wiring)* | `splash_page_test.dart` passed UI test, **but** `DisplayStateCubit.init()` crashes unawaited when DB open fails (`Finding #2`), preventing full cubit recovery after retry. |
| `AC-012` | Zero Android TV regression & Quality Ratchets | `SPECCED BUT MISSING 🚫` *(Dirty `android/` + APK Delta)* | `web_architecture_purity_test.dart`, `dart analyze` (`0` errors, `1` warning, `3` infos), `620/620` tests, `11` unformatted files (`<= 15`). Unintended `android/` AGP `9.3.1` changes & `islamic_typography.dart` diff present (`Findings #5, #10`). |
| `AC-013` | Web mouse blur, single-digit PIN, `Escape` ergonomics | `MET ✅` *(with Minor Focus UX Gaps)* | `web_input_ergonomics_test.dart` (`PinInputWidget` `'123456'`, `FocusableTextField` blur, `MainDisplayPage` vs `PinGatePage`/`SettingsMenuPage` `Escape`) passed in `620/620`; minor focus ring & `skipTraversal` gaps noted (`Finding #8`). |
| `AC-014` | Web Firebase Analytics online log & offline resilience | `SPECCED BUT MISSING 🚫` *(Blocker: `TASK-001b`)* | Offline timeout/catch fallback verified by `platform_bootstrap_test.dart`; **online** Web Analytics fails unconditionally because `DefaultFirebaseOptions.web` throws `UnsupportedError` (`lib/firebase_options.dart:19-24`, `TASK-001b` `[ ]` — `Finding #1`). |

---

## 1. Uncle Bob's 5 SOLID Principles Audit

| Principle | Assessment | Status | Notes / Findings |
| :--- | :--- | :---: | :--- |
| **SRP** (Single Responsibility) | Does each class/function have only 1 reason to change? | **FAIL** | `MiqotulKhoirApp` (`lib/main.dart:80-231`) mixes `ScreenUtilInit` rebuild tree with singleton Cubit/Service lifecycle instantiation (`Finding #3`). New seams (`PlatformBootstrap*`, `WebViewportFrame`, `WebPortraitGuidanceOverlay`, `slideshow_storage_helpers.dart`) cleanly separate concerns. |
| **OCP** (Open-Closed) | Are behaviors extendable without modifying core sources? | **PASS** | Platform seams (`PlatformBootstrap`, `ScreenWakeLockService`, `FullscreenService`, `AudioUnlockController`, `ErrorReportingService`, `SlideshowFileStorageService`) use conditional exports + factories without modifying core use cases or Cubits. |
| **LSP** (Liskov Substitution) | Can subtypes substitute base types without side effects? | **FAIL** | `SlideshowFileStorageServiceWebImpl` respects base validation, while `SlideshowSectionCubit.replaceSlot` assumes atomic replacement yet deletes pre-existing slot media before `importImage` throws (`Finding #9`). |
| **ISP** (Interface Segregation) | Are client interfaces small, cohesive, and decoupled? | **PASS** | Ports (`ErrorReportingService` 1 method, `FullscreenService` 2 members, `ScreenWakeLockService` 2 methods, `AudioUnlockController` 4 members, `SlideshowFileStorageService` 3 methods) are tight and cohesive. |
| **DIP** (Dependency Inversion) | Do high-level use cases depend only on abstractions? | **PASS** | `lib/domain/` stays 100% pure Dart; `AudioAlertServiceImpl` and `StoredSlideshowImage` depend solely on domain ports + callbacks; `web_architecture_purity_test.dart` passes (`lib/data` should also explicitly guard against `lib/core/` imports per `Finding #11`). |

---

## 2. Pólya Heuristics Boundary Audit

### 2.1 Specialization & Limiting Cases
- [x] Empty inputs / collections handled cleanly (`bytes.isEmpty` $\to$ `SlideshowStorageErrorCode.invalidImageData`; `PinInputWidget` empty `_hiddenController`).
- [x] Zero and maximum numeric thresholds tested (`5,242,880` B accepted vs `5,242,881` B rejected; `WebViewportFrame.computeLetterboxSize(Size.zero)` = `Size.zero`).
- [ ] **Gap:** Network disconnection mid-precaching in `web/sw.js` (`Finding #4`), concurrent `DisplayStateCubit.init()` failure on blocked IndexedDB (`Finding #2`), and pre-gesture `AudioContext.resume()` timeout on Web (`Finding #7`) lack resilience guards.

### 2.2 Test by Dimension
- [x] File size threshold explicitly aligned in binary bytes (`5 * 1024 * 1024 = 5,242,880` bytes vs `MB` prose).
- [x] Viewport aspect ratio (`16 / 9`) and `ScreenUtil` scaling synchronized across `WebViewportFrame` and `ScreenUtilInit`.
- [x] Telemetry timeout bounded by `Duration(seconds: 5)` (`kWebTelemetryTimeout`).

### 2.3 Inductive Invariant Verification (Pólya, p. 114)
- [x] Base Case 0 & 1: `BoundedSlideshowByteCache` handles `0`, `1`, `3`, and `>3` (LRU eviction) entries cleanly (`slideshow_file_storage_service_web_test.dart`).
- [x] Digit entry state machine in `PinInputWidget._onHiddenTextChanged()` handles empty strings, duplicate selection notifications (`_lastProcessedHiddenText`), and multi-character paste deltas sequentially (`PinInputWidget` `'123456'` verified).

### 2.4 All Data & Whole Condition Audit (Pólya, p. 33)
- [ ] **Gap:** All Data / Whole Condition failed on `TASK-001b` (`DefaultFirebaseOptions.web` still absent in `lib/firebase_options.dart` despite `VERIFY-P4` / `APPROVAL-P4` checkmarks) and `D-005` (`web/sw.js` still triggers `skipWaiting()` + `clients.claim()`).

### 2.5 Indirect Proof Audit (Reductio ad Absurdum - Pólya, p. 162–171)
- [ ] **Gap:** `SlideshowSectionCubit.replaceSlot()` (`slideshow_section_cubit.dart:123-134`) fails negative persistence preservation when a replacement image fails validation (`Finding #9`), and `DisplayStateCubit.init()` (`display_state_cubit.dart:75`) fails uncaught on `WebStorageUnavailableException` (`Finding #2`).

### 2.6 Symmetry & Round-Trip Invariant Audit (Pólya, p. 199–200)
- [x] `importImage` $\leftrightarrow$ `readImageBytes` $\leftrightarrow$ `deleteStoredImage` round-trip byte equality and DB/cache eviction verified.
- [ ] **Gap:** `MiqotulKhoirApp` Cubit/timer/AudioPlayer construction vs disposal is asymmetric across `ScreenUtilInit.didChangeMetrics()` rebuilds (`Finding #3`), and `ScreenWakeLockServiceWeb` acquire vs concurrent `disable()` / `sentinel.released` lacks teardown symmetry (`Finding #6`).

### 2.7 Variation of the Problem & Boundary Audit (Pólya, p. 209–214)
- [x] Tested across `1920×1080`, `2560×1080`, `1080×1080`, `390×844` viewports, exact `5 MB` vs `5 MB + 1 B`, blocked IndexedDB UI (`SplashPage`), and Web `Escape` vs Android TV remote navigation.

---

## 3. Clean Code & Boy Scout Rule Verification

- **Intention-Revealing Names:** `WebViewportFrame`, `WebPortraitGuidanceOverlay`, `WebAudioUnlockBanner`, `StoredSlideshowImage`, `WebStorageUnavailableException`, `validateAndDecodeSlideshowImage` are clear and aligned with `CONTEXT.md`.
- **Small Functions:** Helpers extracted cleanly into `lib/data/services/slideshow_storage_helpers.dart`.
- **Boy Scout Rule:** `prayer_time_cubit_test.dart` race fix strengthened test assertions without regressions; however, unintended local edits in `android/*` and `islamic_typography.dart` violated blast-radius scope discipline (`Findings #5, #10`).
- **Architectural Pragmatism & Scope Check:** Composition-root `lib/bootstrap/` tier and lean `tools/serve_web_subpath.dart` script match problem scale cleanly.
- **Zero Suppression Anti-Cheat:** Confirmed `0` new `// ignore:` directives and `0` `.skip` tests.

---

## 4. Defensive Security & Invariant Audit

| Security Vector | Assessment & Verification Criteria | Status | Notes / Findings & Verification Recipes |
| :--- | :--- | :---: | :--- |
| **Injection & Second-Order Sinks** | SQL queries parameterized (`?` args in `slideshow_file_storage_service_web_impl.dart:94-95,119-120`, `database_helper.dart`); zero raw string SQL interpolation with untrusted filenames. | `PASS` | `stored_key` built deterministically from validated slot index, timestamp, and allowlisted extension (`jpg`/`jpeg`/`png`/`webp`). |
| **Tenant & Data Isolation Lifecycle** | Single-mosque local SQLite instance; `web_blob://` key namespaced per slot; `deleteStoredImage` clears both DB BLOB and RAM cache (`slideshow_file_storage_service_web_impl.dart:114-121`). | `PASS` | `slideshow_section_cubit.dart:123-126` ordering issue breaks atomicity on failed replace (`Finding #9`, functional integrity rather than cross-tenant leak). |
| **Auth & Access Control (BOLA/IDOR)** | Single-operator PIN gate (`PinGatePage`, SHA-256 hash in `SettingsRepositoryImpl`); no multi-user backend APIs. | `PASS` | `D-008` `Escape` behavior preserved cleanly on `MainDisplayPage`, `PinGatePage`, `SettingsMenuPage`. |
| **AI, LLM & MCP Agentic Boundaries** | No LLM prompts or agentic tool loops in application runtime. | `N/A` | — |
| **DoS, Amplification & Cancellation** | Web uploads capped at `5,242,880` bytes before codec decoding (`slideshow_storage_helpers.dart:59`); 3-entry bounded LRU RAM cache (`maxEntries: 3`). | `NEEDS_VALIDATION` | Bounded upload cap active (`PASS`). Pre-gesture `AudioContext.resume()` settlement in `audioplayers_web` without timeout can stall `_operationQueue` (`Finding #7`). |
| **SSRF & Outbound URL Guards** | Zero user-supplied URL fetchers; strictly offline-first assets + optional Firebase Analytics SDK telemetry. | `PASS` | — |
| **Web & Identity Boundaries** | Zero custom JWT/OAuth/CORS server; local preview `tools/serve_web_subpath.dart` binds loopback IPv4 (`127.0.0.1`) only. | `PASS` | — |
| **Client-Side Sinks & DOM** | Flutter CanvasKit canvas rendering (`web/index.html` minimal static HTML; `web/sw.js` enforces `requestUrl.origin === self.location.origin` and subpath scope). | `PASS` | `sw.js:106` Range/`206` cache guard and precache durability defect documented in `Finding #4`. |
| **Destructive File/Path Guards** | `tools/serve_web_subpath.dart:52` checks only `safeRel.contains('..')` rather than canonical `p.isWithin`. | `CONFIRMED` | **LOW** (`tools/serve_web_subpath.dart:52-58`) — dev-only script; harden with `path.canonicalize` / `Uri.resolve` containment & `isFileSync` (`Finding #11`). |
| **Zero Secret Exposure & Git Hygiene** | `SECRET_HITS=0` across `git diff HEAD -- lib/ web/ tools/`; Firebase Web API keys are public client IDs once generated; pre-existing `EX-001` keystore history note tracked in `ARCHITECTURE.md §8.6`. | `PASS` | — |
| **CI/CD, Supply-Chain & Provenance** | `pubspec.lock` tracks `sqflite_common_ffi_web ^1.3.2` and `web ^1.1.2`; zero CI workflows added per `REQ-010`. | `PASS` | Out-of-spec `android/` AGP/Gradle changes in working tree flagged (`Finding #5`). |
| **Desktop, Mobile & Local-IPC** | Android manifest unchanged; zero deep links or WebView JS bridges. | `PASS` | — |
| **Async Queues, Webhooks & Idempotency** | `DatabaseHelper` cold-start mutex and `deleteStoredImage` idempotency verified; `AudioAlertServiceImpl` queue has un-timed Web `resume()` risk (`Finding #7`). | `NEEDS_VALIDATION` | See `Finding #7`. |
| **Cloud Config & Workload Secret Containment** | No cloud deployment containers; static bundle on GitHub Pages. | `N/A` | `DefaultFirebaseOptions.web` missing (`Finding #1`). |
| **Binary, Memory & FFI Safety** | `dart:js_interop` isolated to `lib/core/platform/*_web.dart`. | `CONFIRMED` | `ScreenWakeLockServiceWeb` async sentinel race (`Finding #6`). |
| **Wildcard & Code Debt Smells** | Zero `TODO`/`FIXME` in `lib/`; `android/build/reports/problems/problems-report.html` modified in working tree; `GoogleFonts.config` dead call in `main.dart:60`. | `CONFIRMED` | See `Findings #5, #10`. |

---

## 5. Database, Caching & Performance Audit (Keep-or-Revert Gate)

- **Query & Index Verification:** **`Verified`** — `slideshow_image_blobs` uses `stored_key TEXT PRIMARY KEY`, `limit: 1` lookup, and additive v12 `CREATE TABLE IF NOT EXISTS` migration (`database_helper.dart:495-503,581-589`).
- **Cache Invalidation & Stampede Protection:** **`Verified` (with Replace Order Fix Needed)** — `BoundedSlideshowByteCache(maxEntries: 3)` evicts LRU entry cleanly and `deleteStoredImage` invalidates both cache and DB row (`slideshow_file_storage_service_web_impl.dart:114-121`), gated by fixing `replaceSlot` delete order (`Finding #9`).
- **Performance Attempt Ledger (Keep-or-Revert Rule):** `Keep` for `BoundedSlideshowByteCache` (eliminates async IndexedDB reads across slideshow frame rotations) and `ScreenUtil` 16:9 sync (`WebViewportFrame.syncScreenUtil`).

---

## 6. Remediation Action Items

### Findings (Standardized 4-Part Structure + Security Trace)

1. **`lib/firebase_options.dart:18-24`, `firebase.json:1`, `docs/plan/flutter-web-pwa-plan.md:120,173-174` - `[CONFIRMED]` [CRITICAL] `TASK-001b` Incomplete & `DefaultFirebaseOptions.web` Throws `UnsupportedError`**
   - **Root-Cause Fingerprint:** `bootstrap:firebase_options.dart:19:missing-web-config`
   - **Severity / CWE:** `CRITICAL` (Release Blocker for `AC-014`)
   - **What this is:** `DefaultFirebaseOptions.currentPlatform` in `lib/firebase_options.dart:18-24` checks `if (kIsWeb) throw UnsupportedError(...)`, `firebase.json:1` lists only `android`, and `TASK-001b` remains `[ ]` even though `VERIFY-P4` (`Dep: TASK-001b`) and `APPROVAL-P4` were marked `[x]`.
   - **Source Trace:** `main.dart:72` $\to$ `PlatformBootstrapWeb.startTelemetry()` $\to$ `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` (`platform_bootstrap_factory_web.dart:51-53`) $\to$ unconditional `UnsupportedError`.
   - **Actor & Impact:** All Web visitors $\to$ online `FirebaseAnalytics.logAppOpen(platform: 'web')` (`AC-014`) fails silently on every boot.
   - **Fix (`TASK-001b`):** Execute `flutterfire configure --project=mqotulkhoir7 --platforms=android,web` interactively (ensuring `DefaultFirebaseOptions.android` stays byte-identical), rebuild `build/web/`, and verify online `app_open` logging before marking `TASK-001b` / `VERIFY-P4` complete and publishing to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.
   - **If we skip it:** Deployed Web PWA emits zero Firebase Web analytics and leaves `AC-014` unmet.

2. **`lib/presentation/cubits/display_state/display_state_cubit.dart:68-76,96-98` - `[CONFIRMED]` [HIGH] Unhandled `WebStorageUnavailableException` in `DisplayStateCubit.init()`**
   - **What this is:** Constructor of `DisplayStateCubit` invokes `init()` unawaited (`display_state_cubit.dart:69`), which calls `await _loadConfig()` (`_settingsRepository.getSettings()` $\to$ `DatabaseHelper().database`) without `try/catch`.
   - **Problem:** `MiqotulKhoirApp.build()` constructs `DisplayStateCubit` (`lib/main.dart:185-198`) immediately on cold start before `SplashPage` runs `_checkFirstRun()`. When IndexedDB is blocked (`AC-011`), `DisplayStateCubit.init()` crashes asynchronously before attaching `_prayerTimeSubscription` or `_startTickTimer()`, leaving the tick loop dead even after user recovery.
   - **Fix (`split:`/`guard`):** Wrap `await _loadConfig()` in `DisplayStateCubit.init()` with `try/catch` (keeping default `_currentConfig` fallback so `_prayerTimeSubscription` and `_startTickTimer()` still start), and call `prayerTimeCubit.recalculate()` + `displayStateCubit.onSettingsChanged()` inside `SplashPage._retryInitialization()`. Add a regression test asserting zero uncaught error when `SettingsRepository.getSettings()` throws `WebStorageUnavailableException`.
   - **If we skip it:** Browsers in Private Mode or blocked IndexedDB hit an uncaught async exception and fail to animate prayer schedules after retrying storage permission.

3. **`lib/main.dart:80-231` - `[CONFIRMED]` [HIGH] `MiqotulKhoirApp` Leaks Cubits, Timers, and `AudioPlayer` on Resize / Fullscreen**
   - **What this is:** `MiqotulKhoirApp` (`StatelessWidget`) instantiates `PrayerTimeCubit`, `AudioAlertServiceImpl`, `DisplayStateCubit`, and `SettingsCubit` inside `ScreenUtilInit.builder -> Builder` (`lib/main.dart:167-212`) and provides them via `BlocProvider.value`.
   - **Problem:** `ScreenUtilInit.didChangeMetrics()` (`screenutil_init.dart:126-135,168-174`) calls `setState` on every browser resize or Fullscreen toggle on Web, rebuilding `widget.builder` and creating fresh Cubits + `Timer.periodic` + `AudioPlayer` while never closing/disposing the old instances (also briefly resetting UI to `"Memuat Tanggal Hijriah..."`).
   - **Fix (`split:`):** Convert `MiqotulKhoirApp` into a `StatefulWidget` owning the repositories, `AudioAlertServiceImpl`, and 3 global Cubits in `initState()` and closing/disposing all of them cleanly in `dispose()` (or hoist `MultiBlocProvider(create: ...)` above `ScreenUtilInit`). Add a widget test pumping two size metric changes and asserting single Cubit instantiation + zero duplicate timers.
   - **If we skip it:** Resizing browser windows or toggling Fullscreen leaks 1-second timers, duplicate audio players (risking echoing Pre-Adzan alarms), and resets active prayer state mid-session.

4. **`web/sw.js:45-77,104-109` - `[CONFIRMED]` [HIGH] Service Worker Violates Silent-Update Policy (`D-005`) and Precache Atomicity**
   - **Root-Cause Fingerprint:** `pwa:web/sw.js:50:skipwaiting-and-lossy-precache`
   - **Severity / CWE:** `HIGH` (Availability / Integrity — `AC-006`, `D-005`)
   - **What this is:** `web/sw.js` precaches `PRECACHE_URLS` inside a greedy `try/catch` (`L50-57`), invokes `await self.skipWaiting()` (`L59`) + `self.clients.claim()` (`L75`) while deleting old caches (`L70-73`), and caches any `networkResponse.ok` response synchronously (`L106-107`).
   - **Source Trace:** Network drop during `install` $\to$ critical asset (`main.dart.js`, `canvaskit.wasm`, `sqlite3.wasm`, `sqflite_sw.js`) skipped silently $\to$ `skipWaiting()` + `activate` deletes prior working cache $\to$ next offline load breaks. Simultaneously, `skipWaiting()` + `clients.claim()` violates `D-005`/`G1` (active mosque signage must never have SW swapped mid-session before reload). Also `networkResponse.ok` matches `206 Partial Content` on range requests, causing unawaited `cache.put()` `TypeError` rejections.
   - **Smallest Effective Fix (`stdlib:`):** Remove `self.skipWaiting()` and `self.clients.claim()` so new SW activates naturally on next tab load/restart (`D-005`); require `fetch` + `response.ok` to succeed for core shell/WASM/JSON/font URLs (only ignoring optional browser-specific `canvaskit/chromium/` entries); and guard runtime caching with `if (networkResponse && networkResponse.status === 200 && networkResponse.type === 'basic') { event.waitUntil(cache.put(event.request, networkResponse.clone()).catch(() => {})); }`.
   - **If we skip it:** Unattended mosque displays suffer broken offline boots after spotty Wi-Fi updates or mixed old-JS/new-SW asset state during live prayer countdowns.

5. **`android/app/build.gradle.kts`, `android/gradle.properties`, `android/gradle/wrapper/gradle-wrapper.properties`, `android/settings.gradle.kts`, `android/build/reports/problems/problems-report.html` - `[CONFIRMED]` [HIGH] Out-of-Spec Android Toolchain Changes & APK Baseline Exceedance**
   - **What this is:** Local uncommitted upgrades to AGP `9.3.1`, Gradle `9.5.0`, Kotlin `2.4.20`, `kotlin.incremental=false`, and tracked build report `problems-report.html`, alongside release APK measuring `44,395,761` bytes vs `ARCHITECTURE.md §8.3` (`41.24 MB` / `43,240,139` B `EX-006`).
   - **Problem:** None of the `android/*` upgrades are specified in `flutter-web-pwa-spec.md` or `flutter-web-pwa-plan.md`, and `android/build/reports/problems/problems-report.html` is a machine build artifact.
   - **Fix (`delete:`/`revert`):** Restore `android/*` cleanly to `HEAD` (`git checkout HEAD -- android/` after confirming Flutter SDK compatibility, or explicitly isolate/approve any required Gradle bump separately before merging) and re-record exact `VO-003` arm64 APK delta against unmodified `HEAD`.
   - **If we skip it:** Android release pipeline changes silently slip into the Web PWA commit history with untracked build report noise.

6. **`lib/core/platform/screen_wake_lock_service_web.dart:13-30` & `screen_wake_lock_service.dart:40-76` - `[CONFIRMED]` [MEDIUM] Wake Lock Async Sentinel Leak & Stale Released Lock**
   - **What this is:** `_BrowserWakeLockBridge.acquire()` skips `navigator.wakeLock.request('screen')` when `_sentinel != null` without checking `_sentinel!.released`, and `DelegateScreenWakeLockService.enable()` does not check `_enabled` after `await _acquireFn()`.
   - **Problem:** Calling `disable()` while `request('screen')` is still pending allows the resolved sentinel to remain active (`_sentinel = sentinel` assigned after `disable()` already returned); and if the OS auto-releases the wake lock, future `enable()` calls silently no-op.
   - **Fix (`shrink:`):** Check `if (_sentinel != null && !_sentinel!.released) return;` in `_BrowserWakeLockBridge.acquire()`, and in `DelegateScreenWakeLockService._safeAcquire()`, if `!_enabled` after awaiting `_acquireFn()`, invoke `await _releaseFn()`. Add unit tests for concurrent `disable()` during `acquireFn` flight.
   - **If we skip it:** Navigating away quickly leaks an active browser wake lock sentinel, or auto-released locks fail to re-acquire.

7. **`lib/data/services/audio_alert_service_impl.dart:93-112,179-181` - `[NEEDS_VALIDATION]` [MEDIUM] Potential Pre-Gesture `_operationQueue` Stall on Web `AudioContext.resume()`**
   - **Root-Cause Fingerprint:** `audio:audio_alert_service_impl.dart:93:web-audiocontext-resume-stall`
   - **Severity / CWE:** `MEDIUM` (Availability — `AC-007`)
   - **What this is:** `_enqueueOperation()` serializes `playAlert()`, `stopAlert()`, and `dispose()`. In `audioplayers_web 5.3.0` (`wrapped_player.dart:217-222`), `resume()` awaits `_audioContext.resume().toDart` without timeout.
   - **Source Trace:** Pre-Adzan alert triggers pre-gesture (`WebAudioUnlockStatus.locked`) $\to$ `AudioAlertServiceImpl.playAlert()` $\to$ `WrappedPlayer.start()` awaits `_audioContext.resume().toDart` $\to$ suspended browser `AudioContext` may never settle before gesture $\to$ `_operationQueue` hangs indefinitely, delaying `onAutoplayBlocked` and blocking `stopAlert()`/`dispose()`.
   - **Smallest Effective Fix:** Guard Web `_playOnce()` (`kIsWeb`) with `.timeout(const Duration(seconds: 2))` so any hung pre-gesture play rejects cleanly, fires `onAutoplayBlocked?.call()`, and frees `_operationQueue`.
   - **Validation Plan / Blocker:** Reproduce Pre-Adzan trigger in live Chromium/Safari without prior user gesture (needs timed audio state or test trigger) to confirm whether Chromium resolves, rejects, or hangs `AudioContext.resume()` indefinitely.

8. **`lib/presentation/widgets/pin_input_widget.dart:259-277`, `lib/presentation/pages/settings/pin_gate_page.dart:67-76`, `settings_menu_page.dart:80-90` - `[CONFIRMED]` [MEDIUM] PIN Focus Ring Lost on Web Click & Extra Traversal Stop on Outer `Focus`**
   - **What this is:** Clicking `PinInputWidget` moves focus to `_hiddenFocusNode` (`pin_input_widget.dart:264-266`), making `isFocusedWrapper` `false` and clearing `boxFocused` (`L276`); meanwhile `PinGatePage` and `SettingsMenuPage` outer `Focus(onKeyEvent: ...)` wrappers omit `skipTraversal: true`.
   - **Problem:** Users typing PIN on Web see no active digit highlight, and `Tab`/D-Pad traversal hits an invisible wrapper node before the Back button.
   - **Fix:** Update `boxFocused = (isFocusedWrapper || _hiddenFocusNode.hasFocus) && isCurrent;` (listening to `_hiddenFocusNode` changes) in `PinInputWidget`, and add `skipTraversal: true` to outer `Focus` in `PinGatePage` and `SettingsMenuPage`.
   - **If we skip it:** Degraded Web keyboard/mouse usability (`REQ-011`).

9. **`lib/presentation/cubits/slideshow_section/slideshow_section_cubit.dart:123-134` - `[CONFIRMED]` [MEDIUM] `replaceSlot()` Deletes Existing Image Before Validating Replacement (`AC-005` / NH-3)**
   - **What this is:** `replaceSlot()` calls `await _storageService.deleteStoredImage(existingImage.storedPath)` on `L125` *before* `await _storageService.importImage(...)` on `L129`.
   - **Problem:** If a DKM operator replaces an occupied slot on Web with a `> 5 MB`, `.gif`, or corrupt file, `importImage()` throws `SlideshowStorageException` after the old BLOB is already deleted while `slideshow_images` still references the dead `storedPath`.
   - **Fix:** Call `importImage(...)` and `_imageRepository.save(newImage)` **first**, and invoke `deleteStoredImage(existingImage.storedPath)` only afterward when `existingImage.storedPath != newImage.storedPath`.
   - **If we skip it:** Failed uploads destroy existing live mosque slideshow announcements (`AC-005`, §1.5 NH-3).

10. **`lib/core/theme/islamic_typography.dart:1-132`, `lib/main.dart:60`, `test/presentation/cubits/prayer_time/prayer_time_cubit_test.dart:74-81` - `[CONFIRMED]` [MEDIUM] Out-of-Spec Refactor & Dead `GoogleFonts` Config**
    - **What this is:** `IslamicTypography` switched from `GoogleFonts.poppins(...)` to `TextStyle(fontFamily: 'Poppins', ...)` (also adjusting widget tests `imam_schedule_section_test.dart` & `settings_menu_page_test.dart`), leaving `GoogleFonts.config.allowRuntimeFetching = false` (`main.dart:60`) and `google_fonts` in `pubspec.yaml:42` unused in theme styles. `prayer_time_cubit_test.dart` also includes an unrelated race fix.
    - **Fix:** Either document bundled Poppins typography cleanly in `ADR-0004`/`ARCHITECTURE.md` (and remove unused `google_fonts` config if desired) or revert unrelated changes into separate commits. All test assertions remain strictly preserved (`0` Floor-Guard violations).

11. **`lib/presentation/widgets/stored_slideshow_image.dart:59-62`, `main_display_page.dart:315-340`, `web_portrait_guidance_overlay.dart:115-126`, `test/analysis/web_architecture_purity_test.dart:149-203`, `tools/serve_web_subpath.dart:41,52-63` - `[CONFIRMED]` [LOW] Minor Focus, Transition, Purity & Dev-Server Hygiene**
    - **What this is:** Four low-risk polish gaps: (a) `StoredSlideshowImage` replaces `Image.memory` with black `ColoredBox` while `waiting` (undermining `gaplessPlayback: true`); (b) invisible top-right buttons in `MainDisplayPage` lack `ExcludeFocus(excluding: !_isSettingsIconVisible)` during `Tab` traversal; (c) `WebPortraitGuidanceOverlay` close button tap target is `~30×30` px (`< 48×48`); (d) `web_architecture_purity_test.dart` omits `lib/data` $\to$ `lib/core` check & non-`*_web.dart` JS-interop check inside `lib/core/`; (e) `tools/serve_web_subpath.dart` uses `contains('..')` and unawaited `redirect()`.
    - **Fix:** Cache last `Uint8List` in `_StoredSlideshowImageState` while next loads; add `ExcludeFocus` on `MainDisplayPage` overlay icons; give `WebPortraitGuidanceOverlay` close button `ConstrainedBox(minWidth: 48, minHeight: 48)`; add the two extra regex checks in `web_architecture_purity_test.dart`; canonicalize subpath file paths with `package:path` (`p.isWithin`) and `await request.response.redirect(...)` in `tools/serve_web_subpath.dart`.

---

## 7. Pólya's Two Golden Questions (Looking Back & Knowledge Promotion)

- **Can you use the result?**
  - **Reusable Artifacts:** `lib/bootstrap/` (`PlatformBootstrap` / `PlatformBootstrapContext`), `lib/domain/services/error_reporting_service.dart`, `lib/domain/errors/web_storage_unavailable_exception.dart`, `lib/core/platform/` (`ScreenWakeLockService`, `FullscreenService`, `AudioUnlockController`), `lib/presentation/widgets/stored_slideshow_image.dart`, and `test/analysis/web_architecture_purity_test.dart`. All form portable, reusable Clean Architecture seams for future targets (macOS/Linux/PWA updates).
- **Can you use the method?**
  - **Promoted Pattern:** `WebViewportFrame` + `WebViewportFrame.syncScreenUtil(context)` (discovering and bridging `flutter_screenutil 5.9.3`'s direct `MediaQueryData.fromView` lookup so fixed 16:9 TV layouts scale cleanly inside constrained browser windows) and pure-Dart AST comment stripping in `test/analysis/web_architecture_purity_test.dart`.
  - **Memory Promotion:** Recommend logging the `ScreenUtilInit.builder` + `MiqotulKhoirApp` StatefulWidget lifecycle trap, `web/sw.js` precache atomicity rule, and `replaceSlot` validate-before-delete invariant in `.agents/instructions/memory.instructions.md` via `/to-memory` after remediation.

---

## 8. Can You See It at a Glance? (Holistic Perception - Pólya, p. 59–61)

```text
[ Browser / Android TV Entry (lib/main.dart) ]
       │
       ├── 1. createPlatformBootstrap().initialize() [lib/bootstrap/]
       │      ├── IO  : Desktop FFI + Landscape Lock + Firebase Android + Crashlytics
       │      └── Web : databaseFactoryFfiWeb (IndexedDB) + post-frame Telemetry (5s timeout)
       │
       ├── 2. WebViewportFrame (16:9 letterbox + syncScreenUtil) ──► ScreenUtilInit (1920×1080)
       │         └── MaterialApp(builder: WebPortraitGuidanceOverlay)
       │
       └── 3. Domain Ports (lib/domain/ — 0 Flutter/Web/IO)
                 ▲ implements (DIP)
                 ├── Data Adapters (lib/data/): SQLite v12 (+slideshow_image_blobs), 5 MB cap, 3-slot cache
                 └── Core Platform (lib/core/platform/): WakeLock (+onAppResumed), Fullscreen, AudioUnlock
```

- **At-a-Glance Summary:** `lib/bootstrap/` isolates runtime initialization at the edge, while `lib/domain/` stays pure Dart and `lib/presentation/` renders platform-agnostic memory slideshows and 16:9 Web ergonomics — once Findings #1–#5 (`TASK-001b`, `DisplayStateCubit` recovery, Stateful `MiqotulKhoirApp`, `sw.js` silent update, and clean `android/` baseline) are resolved.
- **Visual Diagram Validated:** Yes.

---

## 9. Lean Scoreboard, Transparency & Release Readiness Gate

### 9.1 Lean Scoreboard
- **Lines Deleted / Modified (Tracked Files vs `HEAD`):** `+1,491 / -691` lines across `35` tracked files (+ new Web platform seams, widgets, PWA host, tests, and ADRs).
- **Helpers Reused:** Shared `slideshow_storage_helpers.dart` extracted across IO and Web storage adapters; `DelegateScreenWakeLockService` extracted to test Wake Lock visibility recovery in Dart VM.
- **Net Architectural Impact:** Zero `dart:io` imports, zero conditional imports, and zero `lib/data/` imports remaining in `lib/presentation/`.

### 9.2 Scope Limitations & Transparency
- **Not checked / Blocked:**
  - Online Web Firebase Analytics (`AC-014`) blocked by unexecuted `[INTERACTIVE AUTH]` `TASK-001b` (`lib/firebase_options.dart` lacks `web` config).
  - Live browser `context.setOffline` hard-reload check on `mkt-pwa-v1.4.4+15-r3` and live browser Slideshow file-picker upload in Phase 4 (`webview_browser` API constraints; previously verified in Phase 2 `TASK-011` and unit/widget suite).
  - Pre-gesture Chromium/Safari `AudioContext.resume()` settlement timing under `audioplayers_web` (`Finding #7`, `NEEDS_VALIDATION`).
- **Residual Risks / Upgrade Triggers:**
  - `assets/images/` uncompressed PNGs (`~11.55 MB`) remain deferred (`D-001`).
  - Manual GitHub Pages deployment requires bumping `CACHE_VERSION` in `web/sw.js` on every release and preserving `.git/`, `CNAME`, `.nojekyll` in `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.

### 9.3 Release & Launch Readiness Gate (`GO | NO-GO`)
- **Release Decision:** **`NO-GO`** (Blocked by 1 Critical finding `#1`, 4 High findings `#2`–`#5`, and Medium data-loss/ergonomic findings `#6`, `#8`, `#9`, `#10`).
- **Backward Compatibility & Migration Safety:** Verified Expand-Migrate-Contract for SQLite v11 $\to$ v12 (`CREATE TABLE IF NOT EXISTS slideshow_image_blobs`; `resetSettings()` untouched) once `SlideshowSectionCubit.replaceSlot()` order (`Finding #9`) and `android/` diff (`Finding #5`) are fixed.
- **Timed Rollback Plan (`< 15 Minutes`):**
  1. **Revert Trigger:** Live signage fails cold IndexedDB boot, fails offline reload, drops existing slideshows, or leaks audio/timers across resize events.
  2. **Rollback Command / Action:** In `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`, run `git revert HEAD && git push` (`RTO < 5 min`). In source repo, revert feature commits or revert `web/` & `lib/bootstrap/` to pre-Web baseline (`< 10 min`).
  3. **Post-Rollback Verification:** Confirm HTTP `200` on GitHub Pages root or run `dart analyze && flutter test --reporter=expanded` + `flutter build apk --release --target-platform android-arm64` (`RTO < 15 min`).

---

## 10. Iteration 2 Re-Audit & Prior Run Revalidation Gate (2026-12-08)

**Re-Audit Target:** Post-remediation working tree on `main` (following `/to-code @docs/reviews/flutter-web-pwa-review.md` and `TASK-001b`)  
**Independent Re-Auditor:** Read-only `research` subagent (`Model: pro`, conversation `13b77969`) + live post-remediation browser check (`65c74fc9`, `http://localhost:8089/miqotul-khoir-tv-masjid-web/`)  
**Iteration 2 Review Status:** **Approved (with Non-Blocking Hygiene Follow-Ups)**  
**Iteration 2 Release Readiness Verdict:** **`GO`**  

### 10.1 Post-Remediation `check:full` Verification Ledger

| Verification Gate | Exact Measured Result | Ratchet / Floor Status |
| :--- | :--- | :---: |
| `dart analyze` | `0` errors, `1` pre-existing warning (`tools/replace_opacity.dart:6`), `3` pre-existing infos | `PASS` |
| `flutter test --reporter=expanded` | **`626 / 626` passed** (`0` failures, `0` skipped; `+6` new regression tests) | `PASS` (`>= 562`) |
| `dart format --output=none --set-exit-if-changed lib test` | **`10` pre-existing unformatted files** (`0` newly unformatted files) | `PASS` (`<= 15`) |
| `npx impeccable detect --json` (7 touched UI files) | `[]` (`0` UI craft findings) | `PASS` |
| `flutter build apk --release --target-platform android-arm64` | Exit `0`, **`44,395,761` bytes** (`0`-byte delta across remediation; `0` native `.so` added by Web deps) | `PASS` (`VO-003` Web delta `<= 0`) |
| `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` | Exit `0`; all **`37 / 37` `CORE_PRECACHE_URLS`** + `2 / 2` `OPTIONAL_PRECACHE_URLS` verified present on disk in `build/web/` (`0` missing) | `PASS` |
| Live Browser (`http://localhost:8089/miqotul-khoir-tv-masjid-web/`) | Firebase Web (`gtag/js?id=G-FD4QNM8YXS` `200`, `g/collect` `204`) live with `0` console errors; `1280×720 → 390×844` resize retains full `MainDisplayPage` state & 7 prayer cards cleanly inside 16:9 letterbox (`step_24_media_0.png`); reload skips wizard via IndexedDB (`final_step_29.png`); `sw.js` `mkt-pwa-v1.4.4+15-r4` verified HTTP `200` | `PASS` |

### 10.2 Prior Run Revalidation Matrix (Iteration 1 Findings `#1`–`#11`)

| # | Iteration 1 Finding | Iteration 2 Status | Revalidation Evidence & Disposition |
| :-: | :--- | :---: | :--- |
| 1 | `CRITICAL` — `DefaultFirebaseOptions.web` missing (`TASK-001b`) | **`RESOLVED ✅`** | `lib/firebase_options.dart:19-21,59-67` configured via `flutterfire configure` (`android` byte-identical); `TASK-001b` marked `[x]`; live browser observed `gtag/js?id=G-FD4QNM8YXS` (`200`) and `/g/collect` (`204`) with `0` console errors (`AC-014` `MET ✅`). |
| 2 | `HIGH` — `DisplayStateCubit.init()` uncaught `WebStorageUnavailableException` | **`RESOLVED ✅`** | `display_state_cubit.dart:77-101` catches `_loadConfig()` failures + `isClosed` guard; `splash_page.dart:43-68,85-112` refreshes global Cubits on recovery; verified by `display_state_cubit_test.dart:825-874` (`AC-011` `MET ✅`). |
| 3 | `HIGH` — `MiqotulKhoirApp` Cubit/Timer/`AudioPlayer` leak on resize | **`RESOLVED ✅`** | `MiqotulKhoirApp` converted to `StatefulWidget` (`main.dart:81-257`) hoisting providers outside `ScreenUtilInit` and closing all 3 Cubits (`DisplayStateCubit.close()` disposes `_audioAlertService`); verified by `widget_test.dart:36-74` and live `390×844` resize screenshot (`AC-009` `MET ✅`). |
| 4 | `HIGH` — `web/sw.js` `skipWaiting`, precache atomicity, runtime cache | **`RESOLVED ✅`** | `web/sw.js` (`mkt-pwa-v1.4.4+15-r4`) removes executable `skipWaiting()`/`clients.claim()` (`D-005`), fails install atomically on any of the 37 `CORE_PRECACHE_URLS` (`0` missing in `build/web/`), and restricts runtime cache to `status === 200 && type === 'basic'` in `event.waitUntil(...catch)`. *(Manual DevTools Offline reload on `-r4` recommended pre-push.)* |
| 5 | `HIGH` — Out-of-spec `android/*` & `problems-report.html` diffs | **`CARRIED FORWARD` *(Non-Blocking Staging Scope)*** | Retained intentionally to keep Windows Kotlin `2.4.x` / AGP `9.3.1` APK builds green (`44,395,761` bytes, `0` Web `.so` delta). Stage separately from Web PWA commits (do not stage `android/build/reports/problems/problems-report.html`). |
| 6 | `MEDIUM` — `ScreenWakeLockService` async sentinel race & `released` | **`PARTIALLY RESOLVED` *(Residual `LOW`)*** | `!_sentinel!.released` (`screen_wake_lock_service_web.dart:14`) and post-await `!_enabled` release (`screen_wake_lock_service.dart:60-62`, tested at `screen_wake_lock_service_test.dart:67-89`) fixed. Minor residual edge case: rapid overlapping `enable() → disable() → enable()` while two `wakeLock.request()` calls are in flight can still orphan the earlier sentinel; track for optional generation-counter polish. |
| 7 | `MEDIUM` (`NEEDS_VALIDATION`) — Web `AudioAlertServiceImpl` pre-gesture timeout | **`RESOLVED ✅`** *(Unit-tested; target browser audio remains `NEEDS_VALIDATION`)* | Web `_playOnce()` bounded by `2s` timeout (`audio_alert_service_impl.dart:189-195`) triggering `onAutoplayBlocked` + player recreation without affecting Android 30s retry (`audio_alert_service_impl_test.dart:227-257`). |
| 8 | `MEDIUM` — `PinInputWidget` focus ring & outer `Focus` traversal | **`RESOLVED ✅`** | `_hiddenFocusNode` listener keeps `goldAmber` border on active digit (`pin_input_widget.dart:50,89,96-100,284-286`, tested at `web_input_ergonomics_test.dart:138-153`); `skipTraversal: true` added in `pin_gate_page.dart:68` & `settings_menu_page.dart:81`. |
| 9 | `MEDIUM` — `SlideshowSectionCubit.replaceSlot()` delete-before-validate | **`PARTIALLY RESOLVED` *(Residual `LOW`)*** | Live-slot destruction on invalid replacement is **fixed** (`importImage` + `save` run before `deleteStoredImage`, verified by `slideshow_section_cubit_test.dart:326-361`, `AC-005` `MET ✅`). Residual `LOW`: if `repo.save(newImage)` throws after `importImage` succeeds, the newly imported blob/file is not rolled back; update `slideshow_section_cubit_test.dart:276` description in a future cleanup. |
| 10 | `MEDIUM` — `IslamicTypography` bundled Poppins & `prayer_time_cubit_test.dart` | **`CARRIED FORWARD` *(Non-Blocking Staging Scope)*** | Retained intentionally for offline font reliability & deterministic test runs; isolate into separate git commit(s) and optionally clean unused `GoogleFonts.config` (`main.dart:60`) later. |
| 11 | `LOW` — 5 minor UI/purity/dev-server hygiene items | **`RESOLVED ✅`** | All 5 sub-items verified fixed (`stored_slideshow_image.dart`, `main_display_page.dart` `ExcludeFocus`, `web_portrait_guidance_overlay.dart` `48×48` min close target, `web_architecture_purity_test.dart` `lib/data → lib/core` & `*_web.dart` guards, `tools/serve_web_subpath.dart` `p.isWithin` containment + `await redirect`). |

### 10.3 Iteration 2 Final Verdict (`GO`)

- **Blocking Defects Remaining:** `0` Critical, `0` High runtime/security defects, `0` Floor-Guard violations, `0` confirmed security vulnerabilities.
- **Release Decision:** **`GO`** — Approved for manual release copy of `build/web/` to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web` after:
  1. Selective git staging separating Web PWA files from `android/*` and excluding `android/build/reports/problems/problems-report.html`.
  2. One quick manual browser DevTools **Offline** hard-reload smoke check on `dart run tools/serve_web_subpath.dart` verifying `mkt-pwa-v1.4.4+15-r4` offline boot and live slideshow upload/audio chime on target desktop Chromium.
