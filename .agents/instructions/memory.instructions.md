# Project Memory Log

> Active Location: `.agents/instructions/memory.instructions.md`
> This file is managed by the `to-memory` skill.
> It persists context across AI chat sessions to prevent knowledge loss.
> Do NOT manually edit this file unless necessary.

---

## 🧠 Knowledge Base

> This section accumulates cross-session knowledge that must survive compaction.
> Do NOT delete entries here.
> **Compacted & Pruned 2026-12-10; Compacted 2026-12-11:** Compacted `2026-12-10` checkpoints (Plan v1.1.1 & Landing Page Web PWA Complete) after promoting landingpage HTML/CSS conventions and Windows sandbox handling to Knowledge Base; retained `2026-12-11` checkpoints.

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
- **Landing Page & User Guide HTML/CSS Conventions (`landingpage/`):** `landingpage/index.html` and `landingpage/panduan.html` use CRLF (`\r\n`) and Bootstrap 5 + `styles.css` (`px-lg-2 px-xl-3 text-nowrap` navbar spacing; `aspect-ratio: 16 / 9` + `object-fit: contain` on `.screenshot-container`). Bare `.guide-figure img` elements outside `.screenshot-container` must declare `width`/`height` matching actual PNG aspect ratios (`2560×1600` for `16:10` screenshots, `1280×720` or `16:9` for `wisdom.png`). Web PWA links total `5` in `index.html` and `6` in `panduan.html` (including `#faq6`). [Source: Sessions 2026-12-10/11]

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
| 11 | Running `dart analyze` or `python -m http.server` inside the Windows sandbox | Sandbox blocks pub cache access for `dart analyze` and local socket binding (`WinError 10013`). | Run `dart`/`flutter` checks and local HTTP probes with `BypassSandbox: true`. |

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


## 📝 Session Checkpoint: 2026-12-11 (OBS-001 Quick-Fix)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Post-Release / Quick-Fix Complete (Ready for git commit & GitHub Pages re-publish)
- **Active Artifacts:**
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Status: ✅ `OBS-001` Remediated
- **Achieved Milestones:**
  - Resolved `OBS-001` via `/to-quick-fix`: updated `width="1920" height="1080"` to `width="2560" height="1600"` on the 3 bare `.guide-figure` screenshots (`slideshow.png`, `imam-schedule-weekday.png`, `imam-schedule-jumat.png`) in `landingpage/panduan.html` (`+6/-6` lines), matching actual PNG resolution (`2560×1600`).
  - Verified all `37` `<img>` tags across `landingpage/index.html` and `landingpage/panduan.html` (`0` errors; bare `.guide-figure` images match native aspect ratios).
- **Dead-Ends (Do NOT Repeat):**
  - None new in this session (see KB Dead-Ends #1–#11).
- **Updated Files:**
  - `landingpage/panduan.html` — Fixed `width`/`height` attributes at lines 3040–3041, 3173–3174, 3190–3191 (`OBS-001`).
  - `.agents/instructions/memory.instructions.md` — Compacted `2026-12-10` checkpoints and recorded `2026-12-11 (OBS-001 Quick-Fix)`.
- **Decisions Made:**
  - Kept `.screenshot-container` images (`aspect-ratio: 16 / 9`) and `wisdom.png` (`1280×720`, `16:9`) untouched per YAGNI (`OBS-001` scope only).
- **Next Action / Pending:**
  - Commit & push `landingpage/panduan.html` and `.agents/instructions/memory.instructions.md`, and re-publish `landingpage/` to GitHub Pages if deploying this cleanup.
  - Ready for the next feature/task (zero blockers).

<!-- checkpoint-tail: OBS-001 fixed in landingpage/panduan.html (2560x1600 on 3 bare screenshots, 37/37 img audit green) and 2026-12-10 checkpoints compacted into Knowledge Base. -->

---


## 📝 Session Checkpoint: 2026-12-11 (Post-Publish Clean)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Post-Release / Idle (All Landing Page & `OBS-001` Updates Committed, Pushed & Published)
- **Active Artifacts:**
  - `docs/reviews/landingpage-web-pwa-update-review.md` — Status: ✅ Finalized & `OBS-001` Remediated (`4f2e336`)
- **Achieved Milestones:**
  - Verified commit `4f2e336` (`fix: update image dimensions for slideshow and imam schedule screenshots in panduan.html`) and clean git working tree.
  - Owner confirmed push and GitHub Pages re-publication of the updated `landingpage/` are complete.
- **Dead-Ends (Do NOT Repeat):**
  - None new in this session (see KB Dead-Ends #1–#11).
- **Updated Files:**
  - `.agents/instructions/memory.instructions.md` — Recorded post-publish clean checkpoint (`2026-12-11`).
- **Decisions Made:**
  - All `landingpage-web-pwa-update` release tasks and `OBS-001` cleanup are fully closed out.
- **Next Action / Pending:**
  - Ready for the next feature/task (`0` blockers, `0` pending fixes, `0` pending deployments).
  - Note: For any future Web PWA code release, rebuild `build/web/` and bump `CACHE_VERSION` in `web/sw.js`.

<!-- checkpoint-tail: Commit 4f2e336 (OBS-001 fix) and updated memory are committed, pushed, and landingpage re-published to GitHub Pages; zero pending fixes or blockers remain. -->

---