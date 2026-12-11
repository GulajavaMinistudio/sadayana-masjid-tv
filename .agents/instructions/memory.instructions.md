# Project Memory Log

> Active Location: `.agents/instructions/memory.instructions.md`
> This file is managed by the `to-memory` skill.
> It persists context across AI chat sessions to prevent knowledge loss.
> Do NOT manually edit this file unless necessary.

---

## 🧠 Knowledge Base

> This section accumulates cross-session knowledge that must survive compaction.
> Do NOT delete entries here.
> **Compacted & Pruned 2026-12-10:** Reset session checkpoints (removed `2026-12-10` checkpoint), pruned obsolete `2026-06-03` & `2026-10-22/23` historical/superseded entries (`about-page-version-drift` details, `.opencode/` reference, old analyzer/format floors), and removed duplicate `.github/instructions/memory.instructions.md` per user request.

### Architecture & Patterns

- **Flutter-native version identity (`appBuildName` / `appBuildNumber`):** Read app version/build directly from Flutter SDK constants in `package:flutter/services.dart` (injected from `pubspec.yaml` via `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER`) instead of adding `package_info_plus`; avoids duplicate version literals and keeps zero new dependencies. [Source: Session 2026-10-22]
- **Cubit async-lifecycle guard convention:** Every `await` inside a Cubit method must be followed by `if (isClosed) return;` before any `emit()`. Prevents the fatal `Bad state: Cannot emit new states after calling close`. 29 guards across 5 cubits; `PrayerTimeCubit` is the gold-standard reference. [Source: Session 2026-06-20]
- **Layer purity invariants (verified, must not regress):** `lib/domain/` imports only pure Dart (`equatable`, `intl`, `adhan`, `hijri`) — zero Flutter/SQLite/Firebase; `lib/presentation/` must not import `lib/data/`; `lib/data/` must not import `lib/presentation/`; `lib/core/` imports no other layer. [Source: Session 2026-10-15]
- **Documentation authority order:** `docs/ARCHITECTURE.md` is the canonical topology source; `CONTEXT.md` is the canonical ubiquitous-language glossary (**20 terms**, strict `_Avoid_` synonyms); `docs/adr/` holds irreversible decisions (`0001`–`0006`). `docs/ARCHITECTURE_PATTERNS.md` is a pattern guide whose legacy samples are explicitly flagged illustrative. `spec/`, `plan/`, and `Product_Requirement_Document.md` predate several features — the code is the source of truth for runtime behavior. [Source: Session 2026-10-15, updated 2026-12-10]
- **Flutter Web Clean Architecture seam topology (`lib/bootstrap/` + `lib/core/platform/`):** Composition-root bootstrap (`lib/bootstrap/`) isolates `Platform.*`, SQLite factory (`sqflite_common_ffi` vs `sqflite_common_ffi_web`), orientation lock, and Firebase/Crashlytics (imported ONLY by `lib/main.dart`), keeping `lib/core/` strictly Flutter + `package:web` (`*_web.dart` only, `docs/ARCHITECTURE.md:215`). Reading slideshow bytes via `SlideshowFileStorageService.readImageBytes` + `StoredSlideshowImage` (`Image.memory`) keeps `lib/presentation/` at `0` `dart:io` and `0` conditional imports, enforced mechanically by `test/analysis/web_architecture_purity_test.dart`. [Source: Session 2026-12-08]
- **GitHub Pages static PWA constraints (no COOP/COEP):** Target standard CanvasKit JS (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`), IndexedDB-backed `sqflite_common_ffi_web`, relative `./` manifest/SW, `.nojekyll`, and silent background SW updates (`web/sw.js`: zero `skipWaiting()`/`clients.claim()`, fail-fast `CORE_PRECACHE_URLS` install, runtime cache restricted to `status === 200 && type === 'basic'`). Always bump `CACHE_VERSION` per Web release. [Source: Session 2026-12-08]
- **`StatefulWidget` Composition Root & `WebViewportFrame.syncScreenUtil`:** Keep global Cubits, repositories, and `AudioAlertServiceImpl` initialized once in `_MiqotulKhoirAppState.initState()` (`StatefulWidget` hoisted outside `ScreenUtilInit`) so `ScreenUtilInit.didChangeMetrics()` on Web resize/Fullscreen never leaks Cubits, `Timer.periodic`, or `AudioPlayer`. Call `WebViewportFrame.syncScreenUtil(context)` inside `ScreenUtilInit.builder` because `flutter_screenutil 5.9.3` reads `View.of(context)` instead of parent `MediaQuery`. Wrap `DisplayStateCubit.init()` `_loadConfig()` with `try/catch` + `if (isClosed) return` so blocked IndexedDB on cold start never crashes the tick loop before `SplashPage` retries. [Source: Session 2026-12-08]
- **Web Upload Atomicity, Audio Timeout & Input Ergonomics (`D-003`, `D-008`):** `SlideshowSectionCubit.replaceSlot()` must run `importImage` + `save` before `deleteStoredImage(old)` so rejected `> 5 MB` or corrupt files leave the active slot intact. Bound `AudioAlertServiceImpl._playOnce()` on Web with a `2s` timeout so pre-gesture suspended `AudioContext.resume()` triggers `onAutoplayBlocked` instead of hanging `_operationQueue`. In `PinInputWidget`, track `_lastProcessedHiddenText` + listen to `_hiddenFocusNode` (and put `skipTraversal: true` on `PinGatePage`/`SettingsMenuPage` outer `Focus`). [Source: Session 2026-12-08]
- **Smart TV Cursor-Mode & Web Scroll Ergonomics (`TvScrollableArea` + `AppScrollBehavior`, Option B):** Register `AppScrollBehavior` (`PointerDeviceKind.mouse`, `touch`, `stylus`, `invertedStylus`, `trackpad`) on `MaterialApp` and interactive glassmorphism `ScrollbarThemeData` in `IslamicTheme.darkTheme()`. Wrap vertical scrollables with `TvScrollableArea` (`lib/presentation/widgets/tv_scrollable_area.dart`) binding explicit `controller: controller` (preventing `PrimaryScrollController` collisions across `SettingsMenuPage`'s `IndexedStack`), showing Web-only `▲`/`▼` controls (`isWebOverride ?? kIsWeb`) wrapped in `ExcludeFocus(excluding: true)` (zero Android TV D-Pad hijacking), supporting `shrinkWrap: true` (`Flexible(fit: FlexFit.loose)`) for dialogs, and clamping `720p` hit targets with `math.max(48.0, ...)`. Guard rapid consecutive scroll taps with a monotonic `_scrollAnimationToken` + `_pendingScrollTarget` and reset both in `didUpdateWidget` on controller swaps. [Source: Session 2026-12-09]
- **Picker Dialog Determinism (`_DropdownPickerDialog` & `_ImamPickerDialog`):** Use fixed `itemExtent` (`math.max(48.0, 64.h)` with `maxWidth: 640.w` for 36-char city names; `76.h` for `_ImamPickerItem`) paired with post-frame `jumpTo((selectedIndex - 2) * rowHeight)` clamped to `maxScrollExtent`, distinct selected borders visible in pointer mode, and an explicit focusable dismiss button (`Tutup` / `Batal`). Also reserve `188.w` right `AnimatedPadding` on `HeaderWidget` when `FullscreenService.isSupported` is true (`100.w` otherwise). [Source: Session 2026-12-09]
- **Committed Firebase Client Config & Cloud Console Restrictions (`ADR-0006`):** Keep `lib/firebase_options.dart` and `android/app/google-services.json` committed for zero-flag local/release builds (client `apiKey`s always compile into public `main.dart.js` & APKs), enforce Google Cloud Console **HTTP referrer** (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/*`), **Android package (`gulajava.mini.miqotul_khoir_tv`) + SHA-1**, and **API restrictions** on project `mqotulkhoir7`, and only dismiss GitHub Secret Scanning alerts after verifying restrictions are active (never commit real secrets like `android/signing.properties`). [Source: Session 2026-12-10]

### Dead-Ends (Do NOT Repeat)

| # | Attempted | Why It Failed | Correct Solution |
|---|-----------|---------------|------------------|
| 1 | `dart format .` at the repository root | Crashes with `PathNotFoundException` while walking `build/` (Flutter plugin transform artifacts). | Always scope to `dart format lib test`. |
| 2 | `rm` / `tail` piped commands in the shell tool on Windows | The Windows shell wrapper does not provide these Unix utilities; `rm` fails with "not recognized as an internal or external command". Also: a `;` inside a `dart` invocation is parsed as a *command name* ("Could not find a command named `analyze;`"). | Use the PowerShell tool with `Remove-Item` / `Select-Object`; issue one command per invocation. |
| 3 | Placing `PlatformBootstrap` in `lib/core/platform/` or wrapping `ScreenUtilInit`/`MaterialApp` in a single `WebViewportGuard` that renders banner text | Violates `docs/ARCHITECTURE.md:215` (`lib/core/` must have 0 `data`/`domain`/`presentation` imports) and crashes outside `MaterialApp` due to missing `Directionality`/`MediaQuery`/`Theme`. | Place `PlatformBootstrap` in Composition Root tier `lib/bootstrap/` (imported only by `main.dart`) and split viewport framing into outer `WebViewportFrame` (`MediaQueryData.fromView`, zero text) + inner `WebPortraitGuidanceOverlay` (inside `MaterialApp.builder`). |
| 4 | Relying solely on `WebViewportFrame`'s parent `MediaQuery` around `ScreenUtilInit` and instantiating Cubits inside `ScreenUtilInit.builder` | `flutter_screenutil 5.9.3` ignores parent `MediaQuery` and reads `View.of(context)` directly (3.85× `.h` overflow in portrait); browser resize/Fullscreen fires `didChangeMetrics()`, leaking Cubits, 1 s timers, and `AudioPlayer`s. | Call `WebViewportFrame.syncScreenUtil(context)` inside `ScreenUtilInit.builder`, and hoist global Cubits/repos into `StatefulWidget` (`MiqotulKhoirApp.initState`) above `ScreenUtilInit`. |
| 5 | Calling `skipWaiting()` / `clients.claim()` or wrapping all `PRECACHE_URLS` in a single `try/catch` inside `web/sw.js` | Hijacks active live signage mid-countdown (`D-005`) and wipes working offline cache if partial install drops critical `main.dart.js`/`sqlite3.wasm`. | Omit `skipWaiting()`/`clients.claim()`, fail `install` atomically on any `CORE_PRECACHE_URLS` non-OK fetch, isolate optional `chromium/` chunks, and restrict runtime cache to `status === 200 && type === 'basic'`. |
| 6 | Relying only on `Focus.onKeyEvent` for `PinInputWidget` on Web without deduplicating controller notifications | Web DOM `selection`/`composing` updates re-trigger `_hiddenController` listeners in the same frame (`112236` double-entry), and tapping steals wrapper highlight. | Track `_lastProcessedHiddenText` in `_onHiddenTextChanged()`, suppress `Focus` digit keys on Web while hidden `TextField` has focus, and listen to `_hiddenFocusNode` for `goldAmber` highlight. |
| 7 | Wrapping `TvScrollableArea` inside `ExcludeFocus`/`IgnorePointer` on toggle-OFF Settings sections (`WisdomQuoteSection`, `MidnightModeSection`) | Renders visible `▲`/`▼` controls that swallow clicks when disabled (`DEF-01`). | Place `TvScrollableArea` *outside* `IgnorePointer` so scrolling stays active while inner form controls remain dimmed and disabled. |
| 8 | Unclamped `.w`/`.h` dimensions (`60.w`, `64.h`) for scroll buttons and picker rows | At 720p (`1280×720` / letterboxed `1600×720`, `scale = 0.6667`), hit targets shrink to `40px`/`42.67px < 48px` (`CON-002`). | Clamp minimum interactive scroll targets and picker `itemExtent` with `math.max(48.0, ...)`. |
| 9 | Using `tester.ensureVisible()` or `find.text()` alone in scroll tests, or omitting `SettingsMenuPage.isWebOverride` forwarding | Masks broken scroll buttons (`cacheExtent` builds off-screen widgets) and leaves `IndexedStack` child rails untested (`MUT-04`/`MUT-05`). | Assert `ScrollController.offset` deltas, `InkWell.onTap == null` bounds, actual target taps, and forward `isWebOverride` to child sections. |
| 10 | Moving Firebase client `apiKey`s (`AIza...`) into `--dart-define` / `.gitignore` expecting runtime secrecy | Compiled values still ship publicly in `build/web/main.dart.js` & APKs while breaking zero-flag `flutter run`/build flows and leaving prior git commits intact. | Keep client options committed (`ADR-0006`) and enforce Google Cloud Console HTTP-referrer / Android package+SHA-1 / API restrictions before closing GitHub Secret Scanning alerts. |

### Key Metrics & Baselines

- **Passing tests:** **`666 / 666`** across **80** test files (`flutter test --reporter=expanded`, zero skips, includes `app_version_consistency_test.dart`, `web_architecture_purity_test.dart`, and `preview_test.dart`). [Verified 2026-12-09]
- **Analyzer findings:** whole-package `dart analyze` = **`0` errors / `0` warnings / `0` infos (`No issues found!`)**. [Verified 2026-12-09]
- **Unformatted Dart files:** `10` pre-existing (`lib` + `test`) via `dart format --output=none --set-exit-if-changed lib test` (`0` modified/new files unformatted). [Verified 2026-12-09]
- **Release APK & Web bundle metrics:** Arm64 APK `44,395,761` bytes (`42.3 MB`, `0` native `.so` added by Web deps `sqflite_common_ffi_web`/`web`, includes `libsqlite3.so` `1,731,512` B from `sqflite_common_ffi`). CanvasKit Web build `--base-href "/miqotul-khoir-tv-masjid-web/"` exits `0` with `37` `CORE_PRECACHE_URLS` + `2` `OPTIONAL_PRECACHE_URLS` verified in `build/web/` (`sw.js` `mkt-pwa-v1.4.4+15-r4`; rebuild `build/web/` before deploying). [Verified 2026-12-08/09]
- **Database schema:** **v12**, 6 tables (`settings`, `cities`, `slideshow_images`, `imams`, `imam_schedules`, additive Web BLOB table `slideshow_image_blobs`). [Verified 2026-12-08]
- **Canonical ADRs:** `0001`–`0006` in `docs/adr/` (`0001` Kemenag Sihat, `0002` pure-Dart astronomy, `0003` SQLite WASM + BLOBs, `0004` CanvasKit subpath PWA + local release, `0005` `lib/bootstrap/` + `StoredSlideshowImage`, `0006` Firebase client API key restrictions & committed config policy). [Verified 2026-12-10]
- **City dataset:** 514 cities across 34 provinces (`assets/data/cities.json`). [Verified 2026-10-22]
- **Display State model:** 9 sealed states with deterministic priority — prayer cycle (Pre-Adzan → Adzan → Iqomah → Sholat) → Midnight Standby → Slideshow Announcement → Imam Schedule → Wisdom Quote → Standby (fallback), on a 1 s tick. [Verified 2026-10-22]
- **Domain glossary:** `CONTEXT.md` holds **20 terms** across 3 groups. [Verified 2026-10-23]
- **Toolchains:** Flutter 3.47.6 stable, Dart 3.13.5, SDK constraint `^3.11.0`; Android AGP `9.3.1` / Gradle `9.5.0` / Kotlin `2.4.20`. [Verified 2026-12-10]

---


## 📝 Session Checkpoint: 2026-12-10

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Phase 2: Plan (Finalized & Clarified at 100/100 — Ready for Phase 3: Implement `/to-code`)
- **Active Artifacts:**
  - `docs/spec/landingpage-web-pwa-update-spec.md` — Status: ✅ Finalized (v1.3.0, `D-001`–`D-004` closed)
  - `docs/plan/landingpage-web-pwa-update-plan.md` — Status: ✅ Finalized (v1.1.1, Readiness Score: 100/100)
  - `docs/audit/landingpage-web-pwa-update-plan-clarification.md` — Status: ✅ Finalized (Iterations 1–2, `REMEDIATION STATUS: RESOLVED`, Projected Score: 100/100)
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Status: ⏳ Pending
- **Achieved Milestones:**
  - Authored canonical implementation plan `docs/plan/landingpage-web-pwa-update-plan.md` decomposed into 3 phases and 9 granular Size S (1-file) vertical slices across `landingpage/index.html` (`TASK-001`–`TASK-002`) and `landingpage/panduan.html` (`TASK-005`–`TASK-008`, `TASK-011`–`TASK-013`), with explicit `VERIFY` (`check:task` / `check:full`) and `APPROVAL` pause gates (`TASK-003`–`004`, `TASK-009`–`010`, `TASK-014`–`015`).
  - Strengthened plan consistency (`v1.1.0`) with canonical constants/verbatim copy block, verified live line anchors, strict `APPROVAL` DAG dependencies, accessibility/CLS/terminology mechanical checks, and explicit `CON-001` waiver for `flutter build apk --debug`.
  - Executed `/to-clarify` audit + live HTML reality check against `landingpage/index.html` and `landingpage/panduan.html` (initial score `98/100`), conducted 2-question Grill Me refinement, and remediated plan to `v1.1.1` (**100/100**).
- **Dead-Ends (Do NOT Repeat):**
  - **Attempted:** Naive literal raw-HTML grep for `"1.2.2 (build 5)"` in `landingpage/panduan.html:3254`.
  - **Reason:** Live markup splits the text with `</strong>` (`<strong class="mkt-text-primary">1.2.2</strong> (build 5)`), making a literal substring check tautological (returns 0 even before editing).
  - **Note:** Use split-regex (`1\.2\.2` and `\(build 5\)` = 0 matches) plus positive assertion of the replacement copy in `#menu-tentang-aplikasi`.
- **Updated Files:**
  - `docs/plan/landingpage-web-pwa-update-plan.md` — Created and refined through v1.1.1 (9 Size S vertical slices, 100% Spec v1.3.0 traceability).
  - `docs/audit/landingpage-web-pwa-update-plan-clarification.md` — Created Iteration 1 (`98/100`) & Iteration 2 (`100/100`, `REMEDIATION STATUS: RESOLVED`).
- **Decisions Made:**
  - **Plan Verification Q1 (Option A):** `TASK-014` asserts zero raw-HTML matches for `1\.2\.2` and `\(build 5\)` plus positive presence of `contoh: 1.4.4 · Build 15` & `Lisensi GPL v3` in `#menu-tentang-aplikasi`.
  - **Plan Verification Q2 (Option A):** `TASK-003`, `TASK-009`, and `TASK-014` enforce non-`docs/` `git diff --name-only` scope isolation strictly to `landingpage/index.html` and `landingpage/panduan.html` (permitting SDLC updates under `docs/` per `CON-001`).
- **Next Action / Pending:**
  - Begin Phase 3 Implementation via `/to-code @docs/plan/landingpage-web-pwa-update-plan.md` (interactive) or `/to-code auto @docs/plan/landingpage-web-pwa-update-plan.md` (autonomous), starting at `TASK-001`.
  - Zero blockers or open questions remaining.

<!-- checkpoint-tail: Plan v1.1.1 for landingpage Web PWA update passed /to-clarify at 100/100 (9 Size S slices across index.html & panduan.html); ready to start /to-code at TASK-001. -->

---


## 📝 Session Checkpoint: 2026-12-10 (Landing Page Web PWA Complete)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Phase 4: Review Complete & Owner-Verified (Ready for selective git commit / deployment)
- **Active Artifacts:**
  - `docs/spec/landingpage-web-pwa-update-spec.md` — Status: ✅ Implemented (`v1.3.0`, `AC-001`–`AC-009` `MET ✅`)
  - `docs/plan/landingpage-web-pwa-update-plan.md` — Status: ✅ Completed (`v1.1.1`, `TASK-001`–`TASK-015` `[x]`)
  - `docs/audit/landingpage-web-pwa-update-plan-clarification.md` — Status: ✅ Finalized (`100/100`)
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Status: ✅ Reviewed (Iteration 2 — **GO**, owner browser-verified)
- **Achieved Milestones:**
  - Executed Phases 1–3 (`TASK-001`–`TASK-014`) across `landingpage/index.html` and `landingpage/panduan.html` with zero changes to `styles.css`, `main.js`, `lib/`, `test/`, `web/`, `android/`, or `pubspec.yaml`.
  - Conducted Iteration 1 & Iteration 2 `/to-review` adversarial subagent audits (`docs/reviews/landingpage-web-pwa-update-review.md`), resolved all 3 actionable HTML findings (`F-002`: `width="2560" height="1600"` on 6 guide `<img>`s; `F-003`: Plan B `px-lg-2 px-xl-3 text-nowrap` + `flex-shrink-0` on navbars; `F-004`: TOC Card 1 subtitle updated for 3 modes), and obtained owner live-browser verification (`F-005`).
  - Verified full baseline health: static HTML integrity audit (`0` errors, `0` missing `<img>` dimensions, `0` broken `#anchor`s, `0` missing `rel="noopener noreferrer"`), `dart analyze` (`No issues found!`), and `flutter test --reporter=expanded` (`666 / 666` passing).
- **Dead-Ends (Do NOT Repeat):**
  - **Attempted:** Matching `edit_file` targets with LF (`\n`) against CRLF (`\r\n`) HTML files (`landingpage/index.html`, `landingpage/panduan.html`), and running `rg` / `python -m http.server` inside Windows sandbox.
  - **Reason:** `landingpage/*.html` files use CRLF (`\r\n`) causing exact-target failures; `rg` is unavailable in PowerShell (use `Select-String`, see KB Dead-End #2); sandbox blocks socket binding (`WinError 10013`) and `dart analyze` pub cache access (run local HTTP probes and `dart`/`flutter` checks with `BypassSandbox: true`).
  - **Note:** When scripting HTML audits on `panduan.html`, remember `#faq6` also links to `WEB_PWA_URL`, making **6** total Web PWA links in `panduan.html` (and **5** in `index.html`).
- **Updated Files:**
  - `landingpage/index.html` — Option A dual-platform SEO, Navbar `Versi Web`, Hero `Versi Web (PWA)` badge + `Buka Versi Web` CTA, `#kenapa`/`#fitur`/`#cara-kerja` multi-device onboarding, Bottom CTA, Footer, and Plan B navbar spacing (`F-003`).
  - `landingpage/panduan.html` — 3-mode chrome/intro, 7-card TOC (`#versi-web` slot 6 → `#faq` slot 7), dedicated `#versi-web` section, `#akses-settings` Web `Escape` warning, `#navigasi-menu` cursor/keyboard card, `#setup-awal` & `#keamanan-pin` Web notes, menu reference callouts (5 MB / 3-slot Slideshow, Reset vs Site Data), version drift fix (`contoh: 1.4.4 · Build 15 · Lisensi GPL v3`), FAQ 1/3/6/7 updates, and `F-002`–`F-004` fixes.
  - `docs/plan/landingpage-web-pwa-update-plan.md` — Marked `TASK-001`–`TASK-015` `[x]` and status `Completed`.
  - `docs/spec/landingpage-web-pwa-update-spec.md` — Updated status to `Implemented`.
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Finalized Iteration 2 **GO** review report with owner browser verification.
- **Decisions Made:**
  - Confirmed `GO` verdict after owner live-browser verification (`F-005`); deferred 3 pre-existing bare `1920x1080` screenshot dimension attrs (`OBS-001` in `panduan.html:3037,3170,3187`) as low-priority non-blocking cleanup.
- **Next Action / Pending:**
  - Stage selectively (`git add landingpage/index.html landingpage/panduan.html docs/... .agents/instructions/memory.instructions.md`, keeping pre-existing `README.md` separate per `F-001`) and commit/push upon explicit user approval, then publish `landingpage/` updates to GitHub Pages.

<!-- checkpoint-tail: Landing page Web PWA update (index.html & panduan.html) is implemented, Iteration 2 /to-review GO, owner browser-verified, and ready for selective git commit & publish. -->

---


## 📝 Session Checkpoint: 2026-12-11

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Post-Release / Idle (Landing Page Web PWA Update Committed, Pushed & Published)
- **Active Artifacts:**
  - `docs/spec/landingpage-web-pwa-update-spec.md` — Status: ✅ Implemented (`v1.3.0`)
  - `docs/plan/landingpage-web-pwa-update-plan.md` — Status: ✅ Completed (`v1.1.1`)
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Status: ✅ Reviewed (Iteration 2 — **GO**, owner browser-verified)
- **Achieved Milestones:**
  - Verified selective commit (`a8f574d`) and clean git working tree.
  - Owner confirmed push and GitHub Pages publication of `landingpage/` updates are complete.
- **Dead-Ends (Do NOT Repeat):**
  - None new in this session (see KB Dead-Ends #1–#10).
- **Updated Files:**
  - `.agents/instructions/memory.instructions.md` — Recorded post-publish checkpoint (`2026-12-11`).
- **Decisions Made:**
  - Closed out the `landingpage-web-pwa-update` release cycle; `OBS-001` (`landingpage/panduan.html:3037,3170,3187` pre-existing `1920x1080` attrs) remains optional low-priority cleanup.
- **Next Action / Pending:**
  - Ready for the next feature/task (or optional cleanup of `OBS-001` and `build/web/` rebuild on next Web PWA release).
  - Zero blockers or pending release actions.

<!-- checkpoint-tail: Landing page Web PWA update (commit a8f574d) is pushed and published to GitHub Pages; working tree is clean and ready for the next task. -->

---