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
> **Compacted 2026-12-08:** checkpoints from 2026-10-23 (`about-page-version-drift`, 2 sessions — already implemented) removed per owner request after promoting updated baselines & Web PWA architecture patterns below. Active checkpoint tracks the Flutter Web Offline-First PWA initiative.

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
- **Flutter Web Clean Architecture seam topology (`lib/bootstrap/` + `lib/core/platform/`):** Composition-root bootstrap (`lib/bootstrap/`) isolates `Platform.*`, SQLite factory (`sqflite_common_ffi` vs `sqflite_common_ffi_web`), orientation lock, and Firebase/Crashlytics (imported ONLY by `lib/main.dart`), keeping `lib/core/` strictly Flutter + `package:web` only (`docs/ARCHITECTURE.md:215`). Reading slideshow bytes via `SlideshowFileStorageService.readImageBytes` + `StoredSlideshowImage` (`Image.memory`) keeps `lib/presentation/` at `0` `dart:io` and `0` conditional imports. [Source: Session 2026-12-08]
- **GitHub Pages static PWA constraints (no COOP/COEP):** Target standard CanvasKit JS (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`), IndexedDB-backed `sqflite_common_ffi_web`, relative `./` manifest/SW, `.nojekyll`, and silent background SW updates (zero forced `window.location.reload()` on live mosque displays). [Source: Session 2026-12-08]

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

### Key Metrics & Baselines

- **Passing tests:** `562 / 562` across 61 test files — `flutter test --reporter=expanded` (`about-page-version-drift` completed). [Measured 2026-10-23, `docs/ARCHITECTURE.md:277`]
- **Analyzer findings:** whole-package `dart analyze` = 0 errors / **1 warning** / 4 infos (exit 2; the warning is `tools/replace_opacity.dart`). Scoped `dart analyze lib test` = **0 errors / 0 warnings / 4 infos** (exit 0). Floors: warnings `≤ 1`, infos `≤ 4`. [Measured 2026-10-23]
- **Unformatted Dart files:** `15` (`lib` + `test`) via `dart format --output=none --set-exit-if-changed lib test`. [Measured 2026-10-23]
- **Release APK size:** `41.24 MB` floor (`43,240,043` bytes; `EX-006` owner-accepted `43,240,139` bytes / `+96 B`), arm64, unminified (`isMinifyEnabled = false`). Note: `pubspec.yaml:57` retains `sqflite_common_ffi` in `dependencies:` for Windows release builds (`D-004` / `G3`); Web milestone measures `<= 0` delta from current `HEAD`. [Verified 2026-12-08]
- **Database schema:** v11, 5 tables, sequential `if (oldVersion < N)` migrations. [Verified 2026-10-15]
- **City dataset:** 514 cities across 34 provinces (`assets/data/cities.json`). [Verified 2026-10-22]
- **Display State model:** 9 sealed states with deterministic priority — prayer cycle (Pre-Adzan → Adzan → Iqomah → Sholat) → Midnight Standby → Slideshow Announcement → Imam Schedule → Wisdom Quote → Standby (fallback), on a 1 s tick. [Verified 2026-10-22]
- **Domain glossary:** `CONTEXT.md` holds **20 terms** across 3 groups (19 + `Sholat`, added 2026-10-23). [Verified 2026-10-23]
- **Flutter / Dart:** Flutter 3.47.6 stable, Dart 3.13.5, SDK constraint `^3.11.0`. [Verified 2026-10-22]
- **Android toolchain floor:** AGP 8.11.1, Gradle 8.14, Kotlin 2.2.20, minSdk 24, `compileSdk`/`targetSdk` 37. Flutter 3.47.6 template ships AGP 9.1.0 / Gradle 9.3.1 / Kotlin 2.4.0 — the project trails the template and emits three "will soon be dropped" warnings. `compileSdk 37` is unsupported by AGP 8.11.1 (caps at API 36); the build still succeeds. [Verified 2026-10-22]

---

## 📝 Session Checkpoint: 2026-12-08 (Flutter Web Offline-First PWA — Discovery, Spec v1.4.0 100/100 & Plan v1.2.0 100/100 Complete)

- **Active Memory Path:** `.agents/instructions/memory.instructions.md`
- **Current SDLC Phase:** Phase 2 (Implementation Plan) — ✅ Complete at **100/100**. Ready for Phase 3 (`/to-code` in a new session). Zero production code written.
- **Active Artifacts:**
  - `docs/discovery/flutter-web-pwa-discovery.md` — Status: ✅ Finalized (Option B Standalone Offline-First Web PWA, `sqflite_common_ffi_web`, manual local release to GitHub Pages project site)
  - `docs/spec/flutter-web-pwa-spec.md` — Status: ✅ **v1.4.0 Revised** (Readiness Score: **100/100**, `11 REQ · 7 CON · 14 AC · 8 D · 3 VO`)
  - `docs/audit/flutter-web-pwa-spec-clarification.md` — Status: ✅ Finalized (`REMEDIATION STATUS: RESOLVED — 78 → 96 → 100/100`)
  - `docs/audit/flutter-web-pwa-spec-decisions.md` — Status: ✅ Finalized (Spec grilling decisions `G1`–`G3`)
  - `docs/plan/flutter-web-pwa-plan.md` — Status: ✅ **v1.2.0 Planned** (Readiness Score: **100/100**, 4 phases, **21 vertical tasks**: `3 S · 16 M · 2 L · 0 XL`, 4 Plan B contingencies, per-task `check:task` matrix)
  - `docs/audit/flutter-web-pwa-plan-clarification.md` — Status: ✅ Finalized (`REMEDIATION STATUS: RESOLVED — 92 → 100/100`)
  - `docs/audit/flutter-web-pwa-plan-decisions.md` — Status: ✅ Finalized (Plan grilling decisions `PG-1`–`PG-2`, `PL-1`–`PL-5`)
  - `docs/reviews/flutter-web-pwa-review.md` — Status: ⏳ Pending (Phase 4)
- **Achieved Milestones:**
  - Completed full Phase 0–2 lifecycle for **Flutter Web Offline-First PWA** targeting dedicated GitHub Pages project site `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`, `--base-href "/miqotul-khoir-tv-masjid-web/"`, zero GitHub Actions CI).
  - Eliminated all architectural & test-harness traps before coding: `lib/bootstrap/` Composition Root (`E1`), pure-memory `StoredSlideshowImage` for `0` `dart:io` in `lib/presentation/` (`E2`), split `WebViewportFrame` + `WebPortraitGuidanceOverlay` (`E3`), optional `MiqotulKhoirApp.bootstrapContext` for `test/widget_test.dart:21` (`PL-2`), optional provider fallback on `MainDisplayPage` for `main_display_page_test.dart` (`PL-1`), and non-blocking `TASK-001b` for `flutterfire configure` (`PG-1`).
- **Dead-Ends (Do NOT Repeat):**
  - See KB Dead-End #8 (`lib/core/platform/platform_bootstrap` boundary violation & single outer `WebViewportGuard` `Directionality` crash).
  - Never couple `AudioAlertServiceImpl` to `lib/core/` (`AudioUnlockController`) — pass a plain `onAutoplayBlocked` callback from `lib/main.dart` so `lib/data/` only imports `lib/domain/`.
- **Updated Files:**
  - `docs/discovery/flutter-web-pwa-discovery.md` — Created & refined for dedicated GitHub Pages project site
  - `docs/spec/flutter-web-pwa-spec.md` — Created & remediated to v1.4.0 (**100/100**)
  - `docs/audit/flutter-web-pwa-spec-clarification.md` & `docs/audit/flutter-web-pwa-spec-decisions.md` — Created & resolved
  - `docs/plan/flutter-web-pwa-plan.md` — Created & remediated to v1.2.0 (**100/100**)
  - `docs/audit/flutter-web-pwa-plan-clarification.md` & `docs/audit/flutter-web-pwa-plan-decisions.md` — Created & resolved
  - `.agents/instructions/memory.instructions.md` — Compacted 2 old `2026-10-23` checkpoints after KB promotion and recorded this checkpoint
  - **`lib/`, `test/`, `web/`, and `pubspec.yaml` are completely untouched; no git commits made.**
- **Decisions Made (All Locked):**
  - `D-001`: PNG asset compression (`assets/images/`, 11.55 MB) explicitly deferred to a separate plan/session.
  - `D-002`: Enable Firebase Analytics Web (`mqotulkhoir7` via `DefaultFirebaseOptions.web`) strictly post-first-frame, unawaited, `5s` timeout, all errors swallowed; Crashlytics IO-only.
  - `D-003`: Web Slideshow Announcement hard cap locked at `5 MB` (`5,242,880` bytes) per slot in SQLite schema v12 `slideshow_image_blobs`.
  - `D-004` (`G3`): Leave `pubspec.yaml:57` (`sqflite_common_ffi` in `dependencies:`) untouched for Windows release builds; enforce `<= 0` net native-library delta from `HEAD` (`VO-003`).
  - `D-005` (`G1`): Custom subpath-safe `web/sw.js` (`--pwa-strategy=none`) with silent background update activating on next reload/restart (**zero** forced `window.location.reload()`).
  - `D-006` / `D-007`: Identical `AppVersion.displayName` on Web; `GlassmorphismCard.useBlur: true` default.
  - `D-008` (`G2`): On Web (`kIsWeb`), `Escape` on `MainDisplayPage` does NOT open Settings, and `Escape` on `PinGatePage`/`SettingsMenuPage` pops back; Android TV unchanged.
  - `PG-1` / `PG-2`: Isolate `flutterfire configure` into non-blocking `TASK-001b` `[INTERACTIVE AUTH]`; add pure-Dart `tools/serve_web_subpath.dart` in `TASK-010` for 1-command local GitHub Pages simulation.
- **Next Action / Pending:**
  - Start a **new chat session** and invoke `/to-code @docs/plan/flutter-web-pwa-plan.md` (interactive, recommended) or `/to-code auto @docs/plan/flutter-web-pwa-plan.md`, beginning with `STEP-0` baseline capture (`VO-003`) and `TASK-001`.
  - Remember `TASK-001b` (`flutterfire configure --project=mqotulkhoir7 --platforms=android,web`) requires interactive Firebase CLI auth before `VERIFY-P4`.

<!-- checkpoint-tail: Flutter Web Offline-First PWA Phase 0-2 COMPLETE — Spec v1.4.0 (100/100) and Plan v1.2.0 (100/100, 21 vertical tasks, 0 XL) locked for GitHub Pages subpath /miqotul-khoir-tv-masjid-web/ with zero production code touched. Start a new session with /to-code @docs/plan/flutter-web-pwa-plan.md starting at STEP-0. -->

---
