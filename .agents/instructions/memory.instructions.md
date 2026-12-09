# Project Memory Log

> Active Location: `.agents/instructions/memory.instructions.md`
> This file is managed by the `to-memory` skill.
> It persists context across AI chat sessions to prevent knowledge loss.
> Do NOT manually edit this file unless necessary.

---

## 🧠 Knowledge Base

> This section accumulates cross-session knowledge that must survive compaction.
> Do NOT delete entries here.
> **Compacted 2026-10-23:** checkpoints from 2026-06-03 → 2026-10-22 (6 sessions) removed after promotion; their durable findings now live below.
> **Compacted 2026-12-08:** checkpoints from 2026-10-23 (`about-page-version-drift`, 2 sessions — already implemented) removed per owner request after promoting updated baselines & Web PWA architecture patterns below.
> **Compacted 2026-12-09:** stale planning checkpoint from 2026-12-08 (`flutter-web-pwa` Phase 0–2, 1 checkpoint) removed per owner request after promoting implementation, Iteration 2 re-audit (`GO`), and Diátaxis How-To Guide lessons below.

### Architecture & Patterns

- **Flutter-native version identity (no plugin required):** Flutter ≥ 3.41 ships `appBuildName` / `appBuildNumber` as public constants exported from `package:flutter/services.dart` (`flutter/lib/src/services/app_version.dart`). The Flutter tool injects `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` as compile-time dart-defines from `pubspec.yaml`'s `version:` field (`flutter_tools/lib/src/runner/flutter_command.dart:1506-1514` → `build_info.dart:364`). The value is baked into the compiled AOT binary, so it always describes the running code. Use this instead of `package_info_plus` for any in-app version display — zero new dependency, zero AGP change, synchronous `const`, trivially assertable in tests. `flutter test` injects the same define (`flutter_tools/lib/src/commands/test.dart:433`). [Source: Session 2026-10-22]
- **`appBuildName` / `appBuildNumber` are genuinely `null` when the define is absent:** the SDK accessor is `bool.hasEnvironment('FLUTTER_BUILD_NAME') ? String.fromEnvironment(...) : null` (`app_version.dart:17-19, 29-31`). Consequence: a null-manifest branch **cannot be instantiated** by any `flutter test` invocation (the guard is constant-folded), and `--dart-define=FLUTTER_BUILD_NAME=` yields the *empty string*, not `null`. [Verified 2026-10-23]
- **Prove an uninstantiable branch by exhaustion, not by mocking:** when an input state cannot exist in the test environment, assert that the output is a member of the *only two* possible values — e.g. `displayName ∈ {buildName, unavailable}` — plus the properties of the fallback (non-empty, non-numeric). This covers both branches without fabricating either, and a re-introduced hardcoded fallback fails immediately. A mocked source would test the mock, not the build. [Source: Session 2026-10-23]
- **Guard tests must use an EXTERNAL oracle:** when asserting that a value matches its source of truth, parse the source file from disk — never compare two app-internal constants. Comparing `AppVersion.buildName` to `appBuildName` is self-referential and would still pass if the toolchain stopped injecting the define (both sides become `null`). The `pubspec.yaml`-parsing pattern is the correct external oracle. [Source: Session 2026-10-22]
- **A quality gate must be MEASURED before it is written into a plan:** a gate that is red by construction manufactures Floor-Guard pressure — the implementer's only escapes are widening scope, lowering a floor, or adding a suppression, and all three are forbidden. Bind the exact command, run it at baseline, and record the number. [Source: Session 2026-10-23]
- **Analyzer gate scope is part of the gate:** `dart analyze` (whole package) reports **1 warning** from `tools/replace_opacity.dart` and exits 2; `dart analyze lib test` reports **0 warnings / 4 infos** and exits 0. Bind `dart analyze lib test` whenever the acceptance criterion is scoped to `lib`/`test`. [Measured 2026-10-23]
- **`dart format --set-exit-if-changed` is not a boolean gate on this repo:** it exits 1 at baseline because 15 pre-existing files are unformatted. The gate must **count the `Changed` lines** and compare against the measured baseline, plus assert the change-set files are absent from the list. [Measured 2026-10-23]
- **Markdown tables break on raw pipes, and the workaround breaks Dart:** a `|` inside a code span still splits a GFM cell, while escaping it as `\|` inside a Dart raw string becomes a literal-escape bug when copied. Express alternations as **two separate patterns** instead of one `a | b` alternation. [Source: Session 2026-10-23]
- **Version drift's root cause is an unenforced duplicate source of truth:** a version restated in N places diverges; this project shipped six consecutive releases (`1.2.4+7` → `1.4.4+15`) without updating the About literal (`1.2.2`/`5`). Fix the *structure* (single seam bound to the build) and add a guard; do not fix the literal. [Source: Session 2026-10-22]
- **Cubit async-lifecycle guard convention:** Every `await` inside a Cubit method must be followed by `if (isClosed) return;` before any `emit()`. Prevents the fatal `Bad state: Cannot emit new states after calling close`. 29 guards across 5 cubits; `PrayerTimeCubit` is the gold-standard reference. [Source: Session 2026-06-20]
- **Layer purity invariants (verified, must not regress):** `lib/domain/` imports only pure Dart (`equatable`, `intl`, `adhan`, `hijri`) — zero Flutter/SQLite/Firebase; `lib/presentation/` must not import `lib/data/`; `lib/data/` must not import `lib/presentation/`; `lib/core/` imports no other layer. [Source: Session 2026-10-15]
- **Documentation authority order:** `docs/ARCHITECTURE.md` is the canonical topology source; `CONTEXT.md` is the canonical ubiquitous-language glossary (**20 terms** as of 2026-10-23, strict `_Avoid_` synonyms — `Sholat` was added that day); `docs/adr/` holds irreversible decisions (`0001-kemenag-sihat-prayer-times`, `0002-pure-dart-astronomy-in-domain`). `docs/ARCHITECTURE_PATTERNS.md` is a pattern guide whose legacy samples are explicitly flagged illustrative. `spec/`, `plan/`, and `Product_Requirement_Document.md` predate several features — the code is the source of truth for runtime behavior. [Source: Session 2026-10-15, count corrected 2026-10-23]
- **Dart string constants are observable in the compiled AOT artifact:** `String.fromEnvironment` values and ordinary string literals are inlined into the Dart snapshot, so they are byte-searchable in the release `libapp.so`. The **uncompressed** AOT library is already in the build tree at `build/app/intermediates/stripped_native_libs/release/stripReleaseDebugSymbols/out/lib/<abi>/libapp.so` — no APK unzip required — so an artifact-level assertion can be written with `dart:io` alone and **zero new dependencies**. [Source: Session 2026-10-23]
- **Anti-regression guards should assert on the ABSENCE of members, not on a literal-shape regex:** a `<digits>.<digits>.<digits>` pattern matches a version but **cannot** match a bare build number, so it silently misses half of a coupled-literal defect. Asserting "no file declares a `version` / `buildNumber` display constant, and every marker-bearing surface imports the canonical holder" is strictly stronger and immune to the "is `'15'` a version or a build number?" ambiguity. [Source: Session 2026-10-23]
- **Recurring drift mode — "the table was updated, the prose qualifying it was not":** observed **five** times (seam count vs. table, assumption verification text vs. criterion, constraint precision vs. acceptance criterion, lead sentence counting rows beneath it, and change-set arithmetic "2 created, 3 modified" vs. a 3+2 reality). The remedy is a **re-audit pass that diffs prose against tables**, not a checklist review. [Source: Session 2026-10-23]
- **Adding a glossary term shifts every subsequent line citation:** inserting a term into `CONTEXT.md` moves every entry below it, silently invalidating the `CONTEXT.md:NN` anchors of every dependent document. After any glossary amendment, **re-resolve every anchor against the live file**. [Source: Session 2026-10-23]
- **Agent/Skill separation of powers (SDLC toolkit):** agent files are *personas*, skill files are *procedures*; `.opencode/` was the original master, mirrored into `.agents/` (Antigravity) and `.github/` (Copilot). Phases are session-locked: an Auditor records findings and hands remediation to the authoring phase — it never edits the artifact it audits. [Source: Session 2026-06-03]
- **Flutter Web Clean Architecture seam topology (`lib/bootstrap/` + `lib/core/platform/`):** Composition-root bootstrap (`lib/bootstrap/`) isolates `Platform.*`, SQLite factory (`sqflite_common_ffi` vs `sqflite_common_ffi_web`), orientation lock, and Firebase/Crashlytics (imported ONLY by `lib/main.dart`), keeping `lib/core/` strictly Flutter + `package:web` (`*_web.dart` only, `docs/ARCHITECTURE.md:215`). Reading slideshow bytes via `SlideshowFileStorageService.readImageBytes` + `StoredSlideshowImage` (`Image.memory`) keeps `lib/presentation/` at `0` `dart:io` and `0` conditional imports, enforced mechanically by `test/analysis/web_architecture_purity_test.dart`. [Source: Session 2026-12-08]
- **GitHub Pages static PWA constraints (no COOP/COEP):** Target standard CanvasKit JS (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`), IndexedDB-backed `sqflite_common_ffi_web`, relative `./` manifest/SW, `.nojekyll`, and silent background SW updates (`web/sw.js`: zero `skipWaiting()`/`clients.claim()`, fail-fast `CORE_PRECACHE_URLS` install, runtime cache restricted to `status === 200 && type === 'basic'`). Always bump `CACHE_VERSION` per Web release. [Source: Session 2026-12-08]
- **`StatefulWidget` Composition Root & `WebViewportFrame.syncScreenUtil`:** Keep global Cubits, repositories, and `AudioAlertServiceImpl` initialized once in `_MiqotulKhoirAppState.initState()` (`StatefulWidget` hoisted outside `ScreenUtilInit`) so `ScreenUtilInit.didChangeMetrics()` on Web resize/Fullscreen never leaks Cubits, `Timer.periodic`, or `AudioPlayer`. Call `WebViewportFrame.syncScreenUtil(context)` inside `ScreenUtilInit.builder` because `flutter_screenutil 5.9.3` reads `View.of(context)` instead of parent `MediaQuery`. Wrap `DisplayStateCubit.init()` `_loadConfig()` with `try/catch` + `if (isClosed) return` so blocked IndexedDB on cold start never crashes the tick loop before `SplashPage` retries. [Source: Session 2026-12-08]
- **Web Upload Atomicity, Audio Timeout & Input Ergonomics (`D-003`, `D-008`):** `SlideshowSectionCubit.replaceSlot()` must run `importImage` + `save` before `deleteStoredImage(old)` so rejected `> 5 MB` or corrupt files leave the active slot intact. Bound `AudioAlertServiceImpl._playOnce()` on Web with a `2s` timeout so pre-gesture suspended `AudioContext.resume()` triggers `onAutoplayBlocked` instead of hanging `_operationQueue`. In `PinInputWidget`, track `_lastProcessedHiddenText` + listen to `_hiddenFocusNode` (and put `skipTraversal: true` on `PinGatePage`/`SettingsMenuPage` outer `Focus`). [Source: Session 2026-12-08]

### Dead-Ends (Do NOT Repeat)

| # | Attempted | Why It Failed | Correct Solution |
|---|-----------|---------------|------------------|
| 1 | Adding `package_info_plus` to read the installed app version at runtime | Requires Android Gradle Plugin ≥ 8.12.1; the project is on AGP 8.11.1. It would force an AGP + Gradle + Kotlin toolchain upgrade (an XL change) to obtain runtime truth that a static read-only string does not need. Also adds APK bytes against the 41.24 MB ratchet floor. | Use Flutter's built-in `appBuildName` / `appBuildNumber` from `package:flutter/services.dart` — same outcome, zero dependency, zero toolchain change. |
| 2 | `dart format .` at the repository root | Crashes with `PathNotFoundException` while walking `build/` (Flutter plugin transform artifacts). | Always scope to `dart format lib test`. |
| 3 | `rm` / `tail` piped commands in the shell tool on Windows | The Windows shell wrapper does not provide these Unix utilities; `rm` fails with "not recognized as an internal or external command". Also: a `;` inside a `dart` invocation is parsed as a *command name* ("Could not find a command named `analyze;`"). | Use the PowerShell tool with `Remove-Item` / `Select-Object`; issue one command per invocation. |
| 4 | Treating the About page's "5 mode tampilan otomatis" claim as an intentional marketing simplification | It contradicted `CONTEXT.md` ("one of the **nine** automatic screen modes") and `docs/ARCHITECTURE.md` ("9-state automatic display machine"). The four extra states are fully reachable via user-facing settings toggles — not dead enum members. | Always validate user-facing copy against `CONTEXT.md` and the enum, not against assumption. |
| 5 | Verifying that a release/AOT build carries the manifest version by running `flutter build apk --debug` | `--debug` produces a **JIT** artifact (kernel snapshot), **not** an AOT build — the release path that actually ships was never observed. | Separate the claim: prove the injection is build-mode-agnostic by source inspection of `flutter_command.dart`; prove the artifact's value by byte-searching the **release** `libapp.so`. Never let a debug result stand in for an AOT one. |
| 6 | Guarding a version invariant by asserting one hard-coded filename imports the seam | True by construction and never examines a new surface — a tautology, not a guard. The exact regression it exists to catch (a second version-displaying surface using a literal) would pass silently. | Marker-based scan: strip comments, match the rendered markers (`RegExp(r'Versi ')` / `RegExp(r'Build ')`), require the seam import; plus an absence scan for `version`/`buildNumber` display members. Add the known consumer as a second layer only — a closed allowlist is brittle. |
| 7 | Binding a whole-package `dart analyze` and a `--set-exit-if-changed` formatter run as boolean gates | Both are red at baseline (1 pre-existing warning; 15 unformatted files, exit 1). A permanently red gate invites the three forbidden escapes: widen scope, lower a floor, add a suppression. | Measure first, then bind: `dart analyze lib test` (0 warnings / 4 infos) and count `Changed` lines of `dart format --output=none --set-exit-if-changed lib test` against the measured baseline. |
| 8 | Placing `PlatformBootstrap` in `lib/core/platform/` or wrapping `ScreenUtilInit`/`MaterialApp` in a single `WebViewportGuard` that renders banner text | Violates `docs/ARCHITECTURE.md:215` (`lib/core/` must have 0 `data`/`domain`/`presentation` imports) and crashes outside `MaterialApp` due to missing `Directionality`/`MediaQuery`/`Theme`. | Place `PlatformBootstrap` in Composition Root tier `lib/bootstrap/` (imported only by `main.dart`) and split viewport framing into outer `WebViewportFrame` (`MediaQueryData.fromView`, zero text) + inner `WebPortraitGuidanceOverlay` (inside `MaterialApp.builder`). |
| 9 | Relying solely on `WebViewportFrame`'s parent `MediaQuery` around `ScreenUtilInit` and instantiating Cubits inside `ScreenUtilInit.builder` | `flutter_screenutil 5.9.3` ignores parent `MediaQuery` and reads `View.of(context)` directly (3.85× `.h` overflow in portrait); browser resize/Fullscreen fires `didChangeMetrics()`, leaking Cubits, 1 s timers, and `AudioPlayer`s. | Call `WebViewportFrame.syncScreenUtil(context)` inside `ScreenUtilInit.builder`, and hoist global Cubits/repos into `StatefulWidget` (`MiqotulKhoirApp.initState`) above `ScreenUtilInit`. |
| 10 | Calling `skipWaiting()` / `clients.claim()` or wrapping all `PRECACHE_URLS` in a single `try/catch` inside `web/sw.js` | Hijacks active live signage mid-countdown (`D-005`) and wipes working offline cache if partial install drops critical `main.dart.js`/`sqlite3.wasm`. | Omit `skipWaiting()`/`clients.claim()`, fail `install` atomically on any `CORE_PRECACHE_URLS` non-OK fetch, isolate optional `chromium/` chunks, and restrict runtime cache to `status === 200 && type === 'basic'`. |
| 11 | Relying only on `Focus.onKeyEvent` for `PinInputWidget` on Web without deduplicating controller notifications | Web DOM `selection`/`composing` updates re-trigger `_hiddenController` listeners in the same frame (`112236` double-entry), and tapping steals wrapper highlight. | Track `_lastProcessedHiddenText` in `_onHiddenTextChanged()`, suppress `Focus` digit keys on Web while hidden `TextField` has focus, and listen to `_hiddenFocusNode` for `goldAmber` highlight. |

### Key Metrics & Baselines

- **Passing tests (baseline vs. current):** Historical `about-page-version-drift` floor `562 / 562` across 61 files; current Flutter Web PWA milestone **`626 / 626`** across 74 test files (`flutter test --reporter=expanded`, zero skips, includes `app_version_consistency_test.dart` & `web_architecture_purity_test.dart`). [Verified 2026-12-08]
- **Analyzer findings:** whole-package `dart analyze` = **0 errors / 1 pre-existing warning (`tools/replace_opacity.dart:6`) / 3 infos (`4 issues found`)**. Floors: errors `= 0`, warnings `≤ 1`, infos `≤ 4`. [Verified 2026-12-08]
- **Unformatted Dart files:** `10` pre-existing (`lib` + `test`) via `dart format --output=none --set-exit-if-changed lib test` (improved from `15` floor; `0` new files unformatted). [Verified 2026-12-08]
- **Release APK & Web bundle metrics:** Floor `41.24 MB` (`43,240,043` B; `EX-006` `43,240,139` B); current arm64 APK `44,395,761` bytes (`42.3 MB`, `0` native `.so` added by Web deps `sqflite_common_ffi_web`/`web`, contains pre-existing `libsqlite3.so` `1,731,512` B from `sqflite_common_ffi` in `dependencies` + uncommitted local `android/` AGP `9.3.1`). CanvasKit Web build `--base-href "/miqotul-khoir-tv-masjid-web/"` exits `0` with `37` `CORE_PRECACHE_URLS` + `2` `OPTIONAL_PRECACHE_URLS` verified in `build/web/` (`sw.js` `mkt-pwa-v1.4.4+15-r4`). [Verified 2026-12-08]
- **Database schema:** **v12**, 6 tables (`settings`, `cities`, `slideshow_images`, `imams`, `imam_schedules`, additive Web BLOB table `slideshow_image_blobs`). [Verified 2026-12-08]
- **Canonical ADRs:** `0001`–`0005` in `docs/adr/` (`0003` SQLite WASM + BLOBs, `0004` CanvasKit subpath PWA + local release, `0005` `lib/bootstrap/` + `StoredSlideshowImage`). [Verified 2026-12-08]
- **City dataset:** 514 cities across 34 provinces (`assets/data/cities.json`). [Verified 2026-10-22]
- **Display State model:** 9 sealed states with deterministic priority — prayer cycle (Pre-Adzan → Adzan → Iqomah → Sholat) → Midnight Standby → Slideshow Announcement → Imam Schedule → Wisdom Quote → Standby (fallback), on a 1 s tick. [Verified 2026-10-22]
- **Domain glossary:** `CONTEXT.md` holds **20 terms** across 3 groups (19 + `Sholat`, added 2026-10-23). [Verified 2026-10-23]
- **Flutter / Dart:** Flutter 3.47.6 stable, Dart 3.13.5, SDK constraint `^3.11.0`. [Verified 2026-10-22]
- **Android toolchain note:** `HEAD` used AGP 8.11.1 / Gradle 8.14 / Kotlin 2.2.20 (`compileSdk`/`targetSdk` 37); local working tree currently holds uncommitted AGP `9.3.1` / Gradle `9.5.0` / Kotlin `2.4.20` (`kotlin.incremental=false`) kept separate from Web commits. [Observed 2026-12-08]

---

## 📝 Session Checkpoint: 2026-12-09 (Flutter Web Offline-First PWA — Phases 1–4, Iteration 2 `GO` Re-Audit & How-To Guide Complete)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Phase 6 (`/to-docs`) — ✅ Complete (`Verdict: GO` in Iteration 2 Re-Audit; uncommitted working tree awaiting user's selective commit & GitHub Pages copy)
- **Active Artifacts:**
  - `docs/spec/flutter-web-pwa-spec.md` — Status: ✅ Finalized (`v1.4.0`, `100/100`)
  - `docs/plan/flutter-web-pwa-plan.md` — Status: ✅ Complete (`TASK-001`, `TASK-001b`, `TASK-002`–`TASK-020`, `VERIFY-P1`–`P4`, `APPROVAL-P1`–`P4` all `[x]`)
  - `docs/reviews/flutter-web-pwa-review.md` — Status: ✅ Approved (`Iteration 2 Verdict: GO`; 0 Critical/High blockers)
  - `docs/how-to/flutter-web-pwa-guide.md` — Status: ✅ Finalized (`How-To Guide`, `8/8` cross-links valid, `0` `CONTEXT.md` `_Avoid_` hits)
  - `docs/adr/0003..0005` & `docs/ARCHITECTURE.md` & `docs/DEVELOPMENT_WORKFLOW.md` (§4.5) — Status: ✅ Updated & synchronized
- **Achieved Milestones:**
  - Implemented full Flutter Web Offline-First PWA support across `lib/bootstrap/`, `lib/core/platform/`, `lib/domain/`, `lib/data/` (SQLite v12 `slideshow_image_blobs` + `5 MB` cap + 3-slot cache), `lib/presentation/` (`0` `dart:io`, `StoredSlideshowImage`, split `WebViewportFrame` + `WebPortraitGuidanceOverlay`, `WebAudioUnlockBanner`, `WebStorageNotice`, Web `Escape`/mouse/PIN ergonomics), and `web/` PWA host (`sw.js` `mkt-pwa-v1.4.4+15-r4`).
  - Executed `TASK-001b` (`flutterfire configure --project=mqotulkhoir7 --platforms=android,web --yes`) adding `DefaultFirebaseOptions.web` (`G-FD4QNM8YXS`) with `android` byte-identical, verified live post-first-frame in Chromium (`200`/`204`).
  - Remediated Iteration 1 audit findings (Stateful `MiqotulKhoirApp`, `DisplayStateCubit.init()` error absorption, `web/sw.js` silent update & core precache atomicity, Web `AudioAlertServiceImpl` 2s timeout, `replaceSlot()` validate-before-delete order, `PinInputWidget` focus highlight, `MainDisplayPage` `ExcludeFocus`, `48×48` portrait banner close target, `web_architecture_purity_test.dart`, and `serve_web_subpath.dart` path containment) and achieved Iteration 2 **`GO`** (`626/626` tests, `0` analyzer errors).
- **Dead-Ends (Do NOT Repeat):**
  - See KB Dead-Ends #8–#11 (`ScreenUtilInit` ignoring parent `MediaQuery` + Cubit creation inside `ScreenUtilInit.builder`, `skipWaiting()`/`clients.claim()` in `web/sw.js`, and `PinInputWidget` duplicate controller notifications on Web).
- **Updated Files (High-Level Uncommitted Scope):**
  - Core/Bootstrap/Domain/Data: `lib/bootstrap/*`, `lib/core/platform/*`, `lib/core/theme/islamic_typography.dart`, `lib/domain/{errors,services}/*`, `lib/data/{datasources/database_helper.dart,services/*}`, `lib/firebase_options.dart`, `lib/main.dart`
  - Presentation & Web Host: `lib/presentation/{cubits/display_state,cubits/slideshow_section,pages/*,widgets/*}`, `web/*`, `tools/serve_web_subpath.dart`, `pubspec.yaml`, `pubspec.lock`, `firebase.json`
  - Out-of-Spec Local Files (stage separately if kept): `android/*` (AGP `9.3.1` / Gradle `9.5.0` / Kotlin `2.4.20`; exclude `android/build/reports/problems/problems-report.html`)
  - Tests & Docs: `test/{analysis,bootstrap,core,data,presentation}/*`, `test/{widget_test,preview_test}.dart`, `docs/{ARCHITECTURE,DEVELOPMENT_WORKFLOW}.md`, `docs/adr/0003..0005`, `docs/how-to/flutter-web-pwa-guide.md`, `docs/reviews/flutter-web-pwa-review.md`, `docs/plan/flutter-web-pwa-plan.md`
- **Decisions Made (Key Outcomes):**
  - Retained `islamic_typography.dart` bundled `Poppins` (`fontFamily: 'Poppins'`) over `GoogleFonts.poppins()` to eliminate offline `FontLoader` widget-test races (non-blocking staging item).
  - Non-blocking `LOW` polish leftovers logged in `docs/reviews/flutter-web-pwa-review.md` §10.2: #6 rapid overlapping `enable→disable→enable` wake-lock epoch guard, and #9 rollback cleanup if `repo.save()` throws after `importImage()`.
- **Next Action / Pending (Working Tree Cleanly Uncommitted per `GEMINI.md`):**
  - Stage and commit Web PWA files selectively (`git add <specific-files>`) with user approval, keeping `android/*` separate and omitting `android/build/reports/problems/problems-report.html`.
  - Run one quick manual browser smoke check via `dart run tools/serve_web_subpath.dart` (DevTools **Offline** hard-reload on `mkt-pwa-v1.4.4+15-r4`, live slideshow image picker upload, and pre-gesture audio alarm).
  - Copy `build/web/` contents cleanly into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (`--base-href "/miqotul-khoir-tv-masjid-web/"`) preserving `.git/`, `.nojekyll`, `README.md`, `CNAME`, and push to publish.

<!-- checkpoint-tail: Flutter Web Offline-First PWA COMPLETE (Phases 1-4, Iteration 2 GO, 626/626 tests, 0 errors, How-To Guide docs/how-to/flutter-web-pwa-guide.md). Old checkpoints compacted; uncommitted changes ready for selective git staging, quick manual offline smoke check on sw.js -r4, and copy of build/web/ to GulajavaMinistudio/miqotul-khoir-tv-masjid-web. -->

---

## 📝 Session Checkpoint: 2026-12-09 (Header Overlay Quick-Fix & Smart TV Cursor-Mode Scroll Ergonomics — Iteration 2 `GO`)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Phase 4 (`/to-review`) — ✅ Complete (`Iteration 2 Verdict: GO`; all implementation & tests green, awaiting user's `APPROVAL-P4` sign-off / optional `/to-docs` / selective git staging & GitHub Pages copy)
- **Active Artifacts:**
  - `docs/spec/tv-cursor-scroll-ergonomics-spec.md` — Status: ✅ Finalized (`v1.1.0 Revised`, `100/100`)
  - `docs/audit/tv-cursor-scroll-ergonomics-spec-clarification.md` — Status: ✅ Resolved (`100/100`)
  - `docs/audit/tv-cursor-scroll-ergonomics-plan-clarification.md` — Status: ✅ Resolved (`100/100`)
  - `docs/plan/tv-cursor-scroll-ergonomics-plan.md` — Status: 🔄 In Progress (`TASK-001`–`TASK-009` & `VERIFY-P1`–`P4` `[x]`; `APPROVAL-P4` awaiting owner confirmation)
  - `docs/reviews/tv-cursor-scroll-ergonomics-review.md` — Status: ✅ Approved (`Iteration 2 Verdict: GO`, `12/12` items `RESOLVED`, `9/9` ACs `MET ✅`)
- **Achieved Milestones:**
  - **Header Overlay Quick-Fix (`/to-quick-fix`):** Fixed `HeaderWidget` (`lib/presentation/widgets/header_widget.dart`) to reserve `188.w` right `AnimatedPadding` when `FullscreenService.isSupported` is true (`2` circular `72.w` overlay buttons on Web) vs `100.w` on Android TV, with geometric non-overlap tests in `test/presentation/pages/main_display_page_test.dart` (`628/628` green).
  - **Smart TV Cursor-Mode Scroll Ergonomics (Option B, `tv-cursor-scroll-ergonomics`):**
    - Enabled global pointer/mouse click-drag (`AppScrollBehavior`) and interactive glassmorphism `ScrollbarThemeData` in `IslamicTheme.darkTheme()` wired into `MiqotulKhoirApp`.
    - Built reusable `TvScrollableArea` (`lib/presentation/widgets/tv_scrollable_area.dart`) with cross-platform `Scrollbar`, Web-only `▲`/`▼` cursor buttons (`isWebOverride ?? kIsWeb`, `Option B`), `ExcludeFocus` D-Pad isolation, `math.max(48.0, ...)` `720p` hit-target floor, `shrinkWrap` support for `Dialog`, `ScrollMetricsNotification` reactivity, `_scrollAnimationToken` rapid-tap accumulation, and safe controller swap/detach reset.
    - Upgraded `_DropdownPickerDialog` (`location_step.dart`: `maxWidth: 640.w` for 36-char `'Kabupaten Penukal Abab Lematang Ilir'`, `_rowHeight() => math.max(48.0, 64.h)`, auto-jump to selected city, explicit `Tutup`), `_ImamPickerDialog` (`imam_schedule_section.dart`: `itemExtent: 76.h`, auto-jump to `currentImamId`, `Batal`), `SettingsMenuPage` 15-category sidebar (`footerBar` + forwarding `isWebOverride` to all 15 sections), and all 15 Settings sections (`sideRail`, with `TvScrollableArea` placed outside `IgnorePointer` on `WisdomQuoteSection` & `MidnightModeSection`).
    - Passed Iteration 2 adversarial re-audit (`GO`) with `666/666` passing tests (`+38` new assertions), `0` analyzer errors, `0` formatting diffs across 27 touched files, `impeccable detect []`, Web release build (`√ Built build\web`), and Android debug APK build (`√ Built app-debug.apk`).
- **Dead-Ends (Do NOT Repeat):**
  - Wrapping `TvScrollableArea` inside `ExcludeFocus`/`IgnorePointer` on toggle-OFF Settings sections (`WisdomQuoteSection`, `MidnightModeSection`): renders visible `▲`/`▼` controls that swallow clicks — keep `TvScrollableArea` outside `IgnorePointer`.
  - Unclamped `.w`/`.h` sizes like `SizedBox(width: 60.w)` or `itemExtent: 64.h` on `720p` TVs (`1280×720` / `1600×720` letterbox): scale factor `0.6667` shrinks them below the `48×48` logical px floor — always wrap minimum hit targets with `math.max(48.0, ...)`.
  - Naive rapid-tap `animateTo` from live `pixels`: subsequent taps during animation read near-unchanged offsets or share stale `_pendingScrollTarget` — pair `_pendingScrollTarget` with a monotonic `_scrollAnimationToken` and reset both in `didUpdateWidget` on controller swaps.
  - Using `tester.ensureVisible()` or `find.text()` alone in scroll tests: masks broken scroll buttons (`cacheExtent` renders off-screen items) — assert `controller.offset` deltas, `InkWell.onTap == null` bounds, and actual target taps.
- **Updated Files:**
  - Theme & App Root: `lib/core/theme/app_scroll_behavior.dart`, `lib/core/theme/islamic_theme.dart`, `lib/main.dart`
  - Presentation Widgets & Pages: `lib/presentation/widgets/header_widget.dart`, `lib/presentation/widgets/tv_scrollable_area.dart`, `lib/presentation/pages/setup_wizard/steps/location_step.dart`, `lib/presentation/pages/settings/settings_menu_page.dart`, `lib/presentation/pages/settings/sections/*.dart` (all 15 sections)
  - Tests: `test/presentation/pages/main_display_page_test.dart`, `test/core/theme/app_scroll_behavior_test.dart`, `test/presentation/widgets/tv_scrollable_area_test.dart`, `test/presentation/pages/setup_wizard/location_step_picker_test.dart`, `test/presentation/pages/settings/settings_menu_scroll_test.dart`, `test/presentation/pages/settings/sections/imam_schedule_scroll_test.dart`, `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart`
  - SDLC Docs: `docs/spec/tv-cursor-scroll-ergonomics-spec.md`, `docs/audit/tv-cursor-scroll-ergonomics-{spec,plan}-clarification.md`, `docs/plan/tv-cursor-scroll-ergonomics-plan.md`, `docs/reviews/tv-cursor-scroll-ergonomics-review.md`
- **Decisions Made:**
  - Confirmed **Option B**: `▲`/`▼` cursor controls render only on Web (`widget.isWebOverride ?? kIsWeb`) when `maxScrollExtent > 1.0`, while `AppScrollBehavior` pointer-drag, interactive `Scrollbar`, picker auto-jump, widened `640.w` location picker, `76.h` imam picker `itemExtent`, `shrinkWrap`, and `Tutup`/`Batal` buttons work across both Web and Android TV.
- **Next Action / Pending:**
  - Owner final sign-off (`APPROVAL-P4` in `docs/plan/tv-cursor-scroll-ergonomics-plan.md`) and optional `/to-docs @docs/spec/tv-cursor-scroll-ergonomics-spec.md`.
  - Stage and commit changes selectively with user permission (`GEMINI.md`), keeping any local `android/*` toolchain files separate from app/Web changes.
  - Copy updated `build/web/` (`--base-href "/miqotul-khoir-tv-masjid-web/"`) to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web` for GitHub Pages deployment.

<!-- checkpoint-tail: HeaderWidget Web overlay clearance fixed (188.w, 628/628) + Smart TV Cursor-Mode Scroll Ergonomics COMPLETE (Spec v1.1.0, Plan v1.1.0, Iteration 2 Review GO, 666/666 tests, 0 analyzer errors, build/web & debug APK ready). Ready for APPROVAL-P4, optional /to-docs, selective commit, and GitHub Pages deploy. -->

---

## 📝 Session Checkpoint: 2026-12-09 (Zero-Issue `dart analyze` Quick-Fix Cleanup)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Bypass Mode (`/to-quick-fix`) — ✅ Complete (`dart analyze`: **`No issues found!`** across entire repository; `666/666` tests passing)
- **Active Artifacts:**
  - `docs/reviews/tv-cursor-scroll-ergonomics-review.md` — Status: ✅ Approved (`Iteration 2 Verdict: GO`, prior milestone)
  - `docs/plan/tv-cursor-scroll-ergonomics-plan.md` — Status: 🔄 In Progress (`APPROVAL-P4` pending owner sign-off)
- **Achieved Milestones:**
  - Cleared all 4 remaining repository-wide `dart analyze` diagnostics with zero suppressions:
    - `tools/replace_opacity.dart`: used `count` in `stdout.writeln('Updated $count file(s).');` (fixes `unused_local_variable` without triggering `avoid_print`).
    - `lib/presentation/pages/settings/sections/slideshow_section.dart`: imported `Settings` and explicitly typed `required Settings settings` on `_buildScheduleBlock` (fixes `strict_top_level_inference`).
    - `test/preview_test.dart`: migrated deprecated `Navigator.onPopPage` to `onDidRemovePage: (route) { didPop = true; }` and replaced `print('Did pop? $didPop');` with real assertion `expect(didPop, isTrue);` (fixes `deprecated_member_use` and `avoid_print`).
  - Verified clean post-edit gates: `dart format` (`0` changes across 3 modified files), whole-repo `dart analyze` (`No issues found!`), and full `flutter test --reporter=expanded` (**`666 / 666` passed**).
- **Dead-Ends (Do NOT Repeat):**
  - None (zero suppressions added; note `tools/replace_opacity.dart` was statically verified and formatted without executing against `lib/`).
- **Updated Files:**
  - `tools/replace_opacity.dart` — CLI summary output via `stdout.writeln`
  - `lib/presentation/pages/settings/sections/slideshow_section.dart` — explicit `Settings` parameter type annotation
  - `test/preview_test.dart` — `onDidRemovePage` migration + `expect(didPop, isTrue)` assertion
- **Decisions Made:**
  - Fixed all 3 independent 1-line diagnostics directly without creating multi-file planning overhead (*Pedantry vs. Mastery*), tightening repository lint baseline cleanly to **0 issues**.
- **Next Action / Pending:**
  - Rebuild `build/web/` (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`) if deploying the `slideshow_section.dart` edit to GitHub Pages, or review `APPROVAL-P4` / stage and commit selectively with user approval (`GEMINI.md`).

<!-- checkpoint-tail: Repo-wide dart analyze now reports 0 issues (tools/replace_opacity.dart, slideshow_section.dart, test/preview_test.dart cleaned) and full suite passes 666/666. Ready for final APPROVAL-P4, selective commit, and optional Web bundle rebuild/deploy. -->

---
