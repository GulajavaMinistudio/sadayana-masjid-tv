# 🔍 Code Review & Quality Audit: Smart TV Cursor-Mode & Scroll Ergonomics

**Reviewed Target:** Working tree diff (`19` modified files + `8` new code/test files; `TASK-001`–`TASK-009` + Iteration 1 remediation on `tv-cursor-scroll-ergonomics`)  
**Specification Ref:** `docs/spec/tv-cursor-scroll-ergonomics-spec.md` (v1.1.0 Revised)  
**Plan Ref:** `docs/plan/tv-cursor-scroll-ergonomics-plan.md` (v1.1.0)  
**Review Status:** **Approved (Iteration 2 Re-Audit Complete)**  
**Release Readiness Verdict:** **`GO`**

> [!SUCCESS]
> **ITERATION 2 RE-AUDIT VERDICT: `GO` (2026-12-09)**
> Independent read-only re-audit (`Iteration 2 Scroll Ergonomics Re-Auditor`, conversation `cbfc84a3-6a17-4fec-aef1-641f0e6b9e66`) verified all **12 / 12** prior confirmed items (`DEF-01`–`DEF-06`, `MUT-01`–`MUT-06`) **`RESOLVED`** directly against repository source, with **0 carried-forward findings** and **0 new regressions**. Full verification gates passed (`dart analyze`: `0` errors; `dart format`: `0` diffs across 27 files; `npx impeccable detect --json`: `[]`; `flutter test --reporter=expanded`: **`666 / 666` passed**; `flutter build web --release`: `√ Built build\web`; `flutter build apk --debug`: `√ Built app-debug.apk`).

---
<!-- markdownlint-disable -->

## 0. Pre-Review Verification Gates (Mutation Check & Epistemic Doubt)

### 0.1 Verify the Tests First (Mutation Check by Experiment / Static Assertion Audit)
- **Target Mutated Seams Audited (Static Assertion-Strength Audit across all 6 new test files):**
  1. `lib/main.dart:244` — Removing `scrollBehavior: const AppScrollBehavior()` from `MaterialApp` → **`ESCAPED (False-Green)`** (`MUT-01`: `app_scroll_behavior_test.dart` builds a standalone `MaterialApp`, never inspecting `MiqotulKhoirApp`).
  2. `lib/presentation/widgets/tv_scrollable_area.dart:254, 261, 173-176` — Hardcoding `enabled: true` on `▲`/`▼` and changing `0.65` step multiplier to `0.10` → **`ESCAPED (False-Green)`** (`MUT-02`: test checks `offset == 0.0` at top which passes due to clamping, never checks disabled `Semantics`/`InkWell.onTap == null`, and only asserts `afterFirstDown > 0.0`).
  3. `lib/presentation/pages/settings/sections/imam_schedule_section.dart:112` — Breaking `sideRail` `▼` tap handler → **`ESCAPED (False-Green)`** (`MUT-05`: `imam_schedule_scroll_test.dart:177` calls `tester.ensureVisible(subuhLabel)` right after tapping `▼` without asserting `offset > 0`).
  4. `lib/presentation/widgets/tv_scrollable_area.dart:214` — Removing `ExcludeFocus(excluding: true)` → **`CAUGHT`** (`tv_scrollable_area_test.dart:178-231` genuinely verifies focus stays on content items on `arrowRight`).
- **Observed Test Outcome:** **`ESCAPED` (3 critical assertion blind spots + 3 secondary coverage gaps `MUT-03`/`MUT-04`/`MUT-06` — Blocker!)**
- **Isolation / Reversion Confirmed:** Yes — static assertion-strength audit performed read-only; active working tree untouched.

### 0.2 Adversarial Doubt Cycle & Verification Ledger (Pólya's "Examine Your Guess")
- **Independent Refutation Audit:** **`EXECUTED`** — Isolated read-only `research` subagent (`Adversarial Scroll Ergonomics Auditor`, conversation `054c9b5e-e1e4-4137-93de-3b63d728c3ee`) inspected `CONTRACT` (`spec`, `plan`, `ARCHITECTURE.md`, `CONTEXT.md`) and all 27 created/modified files without author justification.
- **Candidate Verdict Breakdown:** **`12 Confirmed`** (`6` functional/layout/lifecycle defects `DEF-01`..`DEF-06`, `6` mutation/test blind spots `MUT-01`..`MUT-06`), **`0 Needs Validation`**, **`6 Rejected`** (`PrimaryScrollController` collisions, external `ScrollController` double-dispose, manual drag stale `_pendingScrollTarget`, `ExcludeFocus` D-Pad isolation, Clean Architecture/Floor-Guard violations, glossary/security violations).
- **Tautological / Vacuous Assertions Checked:** **`FAIL`** — See `MUT-01`, `MUT-02`, `MUT-04`, `MUT-05`.
- **Unverified Runtime Seams / Happy-Path Bias Checked:** **`FAIL`** — `settings_sections_cursor_scroll_test.dart` tested only all-toggles-ON happy path, missing `DEF-01` (`OFF` state trapping `TvScrollableArea` inside `IgnorePointer`), and never tested `1280×720` letterboxed width (`DEF-02`) or `SettingsMenuPage` forwarding `isWebOverride` to child sections (`DEF-04`).

### 0.3 5-Move Floor-Guard & Quality Ratchet Diff Audit
- **Move 1 (Deleted/Weakened Assertions):** `0 Violations` (no existing tests deleted or weakened; newly added tests require strengthening per `MUT-01`–`MUT-06`).
- **Move 2 (Skipped Tests — `.skip`, `xit`, `@Disabled`):** `0 Violations` (verified via `Select-String` across all new files: 0 matches).
- **Move 3 (Unapproved Linter/Type Suppressions):** `0 Violations` (0 `// ignore:` or `// ignore_for_file:` added).
- **Move 4 (Loosened Compiler/Linter Configs):** `0 Violations` (`analysis_options.yaml` untouched).
- **Move 5 (Lowered Quality Ratchets):** `0 Violations` — `dart analyze`: `0` errors, `1` legacy warning (`tools/replace_opacity.dart:6`), `3` legacy infos (`<= 4` floor); `dart format --output=none --set-exit-if-changed` on 27 modified/new files: `0` diffs; `flutter test --reporter=expanded`: `661 / 661` passed (`+33` over `628` baseline); `npx impeccable detect --json`: `[]`.
- **Verification Scope Executed:** `check:full` (`dart analyze` + `flutter test --reporter=expanded` `661/661` + scoped `dart format` + `npx impeccable detect --json` + `flutter build web --release` + `flutter build apk --debug`).

### 0.4 Runtime Evidence Ledger & AC Surface Conformance (Updated — Iteration 2)
- **Trust Boundary Transitions Crossed:** Local Presentation UI Only (`Smart TV Pointer / Mouse / Keyboard / D-Pad` ➔ `MaterialApp` ➔ `TvScrollableArea` / Picker Dialogs / Settings Sections). Zero network, auth, database, or filesystem boundaries crossed.
- **Prior Run Iteration Status:** `Re-Audit (Iteration 2)` — Carried Forward: `0`, Revalidated & Resolved: `12` (`DEF-01`–`DEF-06`, `MUT-01`–`MUT-06`), New Defects: `0`.

| AC / Surface ID | Target Surface | Conformance Status | Concrete Execution Evidence (Iteration 2) |
| :--- | :--- | :---: | :--- |
| `AC-001` | `lib/main.dart` + `AppScrollBehavior` + `IslamicTheme.scrollbarTheme` | `MET ✅` | `app_scroll_behavior_test.dart:30-50` pumps `MiqotulKhoirApp` and asserts `MaterialApp.scrollBehavior is AppScrollBehavior`, plus full `ScrollbarThemeData` assertions (`4/4` passed) |
| `AC-002` | `TvScrollableArea` adaptive & Option B Web-only gating | `MET ✅` | `tv_scrollable_area_test.dart:102-127` verifies `0.w` rail cost (`listWidth == 600.0`) on `sideRail` and trailing `Tutup` preserved on `footerBar` when `isWebOverride: false` |
| `AC-003` | `TvScrollableArea` Web scroll progression, disabled bounds & `48×48` targets | `MET ✅` | `tv_scrollable_area_test.dart:183-258` verifies `InkWell.onTap == null` at top/bottom, exact `260.0` (`400 × 0.65`) & `200.0` override steps, and `>= 48.0×48.0` hit targets at `1280×720` (`DEF-02`) |
| `AC-004` | `ExcludeFocus` D-Pad isolation | `MET ✅` | `tv_scrollable_area_test.dart:260-313` verified `arrowDown`/`arrowRight` never land on `▲`/`▼` |
| `AC-005` | `_DropdownPickerDialog` (`location_step.dart`) | `MET ✅` | `location_step_picker_test.dart:271-316` verified 23-city list with 36-char `'Kabupaten Penukal Abab Lematang Ilir'` at `1600×720` (`itemExtent >= 48.0`, exact last-index clamp, 0 overflow, `DEF-03`) |
| `AC-006` | `SettingsMenuPage` sidebar cursor scroll | `MET ✅` | `settings_menu_scroll_test.dart:157-171` clicks `'Tentang Aplikasi'` after cursor scroll and verifies `AboutSection` renders with forwarded `isWebOverride: true` (`DEF-04`) |
| `AC-007` | `ImamScheduleSection` & `_ImamPickerDialog` | `MET ✅` | `imam_schedule_scroll_test.dart:169-325` verifies real section scroll without `ensureVisible`, `1600×720` dialog, and 0-imam empty list (`'— Kosongkan —'` + `'Batal'`, arrows hidden) |
| `AC-008` | Remaining 14 Settings sections & `AboutSection` symmetry | `MET ✅` | `settings_sections_cursor_scroll_test.dart:172-309` verifies all 14 sections at `1920×1080` & `1600×720`, `AboutSection` D-Pad + cursor symmetry, and `WisdomQuoteSection`/`MidnightModeSection` scrolling in `OFF` state (`DEF-01`) |
| `AC-009` | Purity, format, analyzer, impeccable, Web & APK builds | `MET ✅` | `dart analyze` (`0` errors), `666/666` tests (`web_architecture_purity_test.dart` green), `dart format` (`0` diffs across 27 files), `impeccable detect []`, `√ Built build\web` (41.1s), `√ Built app-debug.apk` (26.3s) |

---

## 1. Uncle Bob's 5 SOLID Principles Audit

| Principle | Assessment | Status | Notes / Findings |
| :--- | :--- | :---: | :--- |
| **SRP** (Single Responsibility) | Does each class/function have only 1 reason to change? | **PASS** | `AppScrollBehavior`, `TvScrollableArea`, and picker dialogs each hold a single cohesive presentation responsibility. |
| **OCP** (Open-Closed) | Are behaviors extendable without modifying core sources? | **PASS** | New scrollable Settings sections or dialogs adopt cursor scroll controls by wrapping with `TvScrollableArea` without altering its internals. |
| **LSP** (Liskov Substitution) | Can subtypes substitute base types without side effects? | **PASS** | `AppScrollBehavior` cleanly extends `MaterialScrollBehavior` without violating scroll physics contracts. |
| **ISP** (Interface Segregation) | Are client interfaces small, cohesive, and decoupled? | **PASS** | `TvScrollableArea` exposes minimal focused parameters (`builder`, `controller`, `layout`, `shrinkWrap`, `trailingFooterWidget`, `isWebOverride`). |
| **DIP** (Dependency Inversion) | Do high-level modules depend only on abstractions? | **PASS** | `TvScrollableArea` depends only on `ScrollController` and a builder callback — zero coupling to Cubits, repositories, or `lib/data/`. |

---

## 2. Pólya Heuristics Boundary Audit

### 2.1 Specialization & Limiting Cases
- [x] Empty/short collections handled without null pointer exceptions (`location_step.dart`, `dhuha_section.dart`).
- [ ] **FAIL (`DEF-02`, `DEF-03`):** `1280×720` / `1600×720` scaled bounds push `sideRail` width (`60.w → 40px`) and `_DropdownPickerDialog` `itemExtent` (`64.h → 42.67px`) below the `48×48` logical px TV accessibility floor (`CON-002`).
- [ ] **FAIL (`DEF-01`):** Toggle-OFF state on `WisdomQuoteSection` & `MidnightModeSection` disables `TvScrollableArea` controls via outer `IgnorePointer`.

### 2.2 Test by Dimension
- [x] Animation durations consistently `Duration(milliseconds: 200)` / `150`.
- [x] `enum TvScrollControlLayout { sideRail, footerBar }` exhaustively branched.
- [ ] **FAIL (`DEF-02`, `DEF-03`):** `.w` / `.h` scaled values lack lower-bound clamping (`math.max(48.0, ...)`) against `720p` scaling factors (`0.6667`).

### 2.3 Inductive Invariant Verification (Pólya, p. 114)
- [x] Base Case 0 & 1: `selectedItem == null` and `items.length <= 4` behave deterministically without crashes.
- [x] Inductive Step (`n → n+1`): `_scrollAnimationToken` preserves rapid click accumulation cleanly to `maxScrollExtent`.

### 2.4 All Data & Whole Condition Audit (Pólya, p. 33)
- [x] All 15 Settings sections + `SettingsMenuPage` + `_DropdownPickerDialog` + `_ImamPickerDialog` bind explicit `controller: controller` (`PrimaryScrollController` isolation verified).
- [ ] **FAIL (`DEF-04`):** `SettingsMenuPage.isWebOverride` is dropped and not forwarded to `_sections`.

### 2.5 Indirect Proof Audit (Reductio ad Absurdum - Pólya, p. 162–171)
- [x] External controller double-dispose prevented via internal ownership check (`_internalController`).
- [ ] **FAIL (`DEF-05`):** Swapping `widget.controller` in `didUpdateWidget` leaves stale `_pendingScrollTarget` from the old controller, and detaching all clients fails to reset `_metrics`.

### 2.6 Symmetry & Round-Trip Invariant Audit (Pólya, p. 199–200)
- [x] `scrollDown` ↔ `scrollUp` and `attachListener` ↔ `detachListener` are symmetric; `AboutSection` preserves both D-Pad `120.0` steps and cursor controls cleanly.
- [x] `openPicker` ↔ `closePicker (Tutup / Batal)` preserves prior selection.

### 2.7 Variation of the Problem & Boundary Audit (Pólya, p. 209–214)
- [ ] **FAIL (`MUT-03`, `MUT-05`, `MUT-06`):** Missing `1600×720` testing on longest 36-char city name & `_ImamPickerDialog`, missing 0-imam dialog test, and missing `OFF → ON` toggle tests on Settings sections.

---

## 3. Clean Code & Boy Scout Rule Verification

- **Intention-Revealing Names:** Clean (`AppScrollBehavior`, `TvScrollableArea`, `TvScrollControlLayout`, `_TvScrollMetricsState`, `_scrollAnimationToken`).
- **Small Functions:** Well-decomposed builders (`_buildSideRail`, `_buildFooterBar`, `_buildScrollButton`, `_scheduleInitialJump`).
- **Boy Scout Rule:** Existing code comments and unrelated logic preserved cleanly; zero unrelated renovations.
- **Architectural Pragmatism & Scope Check:** Presentation/Core-only change with zero unnecessary Domain/Data boilerplate.
- **Zero Suppression Anti-Cheat:** Verified `0` suppressions, `0` skips, `0` TODOs.

---

## 4. Defensive Security & Invariant Audit

| Security Vector | Assessment & Verification Criteria | Status | Notes / Findings |
| :--- | :--- | :---: | :--- |
| **Injection & Second-Order Sinks** | Pure Flutter widget rendering (`Text`, `Scrollbar`, `InkWell`); zero SQL/shell/HTML sinks touched | `PASS` | Local presentation only |
| **Tenant & Data Isolation Lifecycle** | Single-masjid offline signage; no persistence or query changes | `N/A` | Untouched |
| **Auth & Access Control (BOLA/IDOR)** | `PinGatePage` and Settings auth boundaries untouched | `PASS` | Untouched |
| **AI, LLM & MCP Agentic Boundaries** | No LLM/MCP runtime integration in app | `N/A` | — |
| **DoS, Amplification & Cancellation** | `_TvScrollMetricsState` diffs 3 booleans before `setState`; O(1) per scroll frame; `_scrollAnimationToken` prevents unbounded animation drift | `PASS` | Bounded O(1) work |
| **SSRF & Outbound URL Guards** | Zero network code touched | `N/A` | — |
| **Web & Identity Boundaries** | Zero token/cookie/CORS/origin handling touched | `N/A` | — |
| **Client-Side Sinks & DOM** | Zero `dart:js_interop`, `package:web`, `innerHTML`, or `postMessage` touched | `PASS` | Verified by `web_architecture_purity_test.dart` |
| **Destructive File/Path Guards** | Zero filesystem operations touched | `N/A` | — |
| **Zero Secret Exposure & Git Hygiene** | Zero secrets/tokens/keys in diff or tests | `PASS` | Verified |
| **CI/CD, Supply-Chain & Provenance** | `pubspec.yaml` / `pubspec.lock` untouched | `PASS` | Zero new dependencies |
| **Desktop, Mobile & Local-IPC** | Android TV D-Pad traversal isolated via `ExcludeFocus` on `▲`/`▼` | `PASS` | Verified |
| **Async Queues, Webhooks & Idempotency** | No queues/webhooks | `N/A` | — |
| **Cloud Config & Workload Secret Containment** | No cloud/container config touched | `N/A` | — |
| **Binary, Memory & FFI Safety** | No native/FFI code touched | `N/A` | — |
| **Wildcard & Code Debt Smells** | Zero `TODO`/`FIXME`/`hack`/`temp` comments; `DEF-01`..`DEF-05` documented in §6 | `PASS` | Functional bugs tracked in §6 |

---

## 5. Database, Caching & Performance Audit (Keep-or-Revert Gate)

- **Query & Index Verification:** `N/A` — zero database queries or schema touched.
- **Cache Invalidation & Stampede Protection:** `N/A` — no cache introduced.
- **Performance Attempt Ledger:** `itemExtent` on `_DropdownPickerDialog` (`math.max(48.0, 64.h)`) and `_ImamPickerDialog` (`76.h`) plus 3-boolean `_TvScrollMetricsState` equality guard avoid O(n) layout measurement and per-pixel rebuilds on low-power Smart TVs. Keep.

---

## 6. Remediation Action Items

### Findings (Standardized 4-Part Structure)

1. **`lib/presentation/pages/settings/sections/wisdom_quote_section.dart:138-150` & `midnight_mode_section.dart:110-122` - `[shrink:]` `TvScrollableArea` trapped inside `IgnorePointer` when toggle is OFF (`DEF-01` — HIGH)**
   - **What this is:** `ExcludeFocus` + `IgnorePointer(ignoring: !enabled)` + `Opacity(opacity: enabled ? 1.0 : 0.4)` wrap `TvScrollableArea` from the outside.
   - **Problem:** When the feature toggle is OFF (default `Settings()`), `TvScrollableArea` renders the `Scrollbar` and `▲`/`▼` buttons visibly, but `IgnorePointer` swallows all cursor clicks and scrollbar drags (inconsistent with `ImamScheduleSection:108-115` and `SlideshowSection:220-230`).
   - **Fix:** Move `TvScrollableArea` *outside* `ExcludeFocus`/`IgnorePointer`/`Opacity` (matching `ImamScheduleSection`), placing the disabled wrapper directly around the inner `Column` inside `SingleChildScrollView`.
   - **If we skip it:** Operators on Smart TV Web browsers see active-looking `▲`/`▼` scroll buttons on `Wisdom Quote` and `Midnight Mode` that appear completely broken when clicked.

2. **`lib/presentation/widgets/tv_scrollable_area.dart:225-230, 245-248` - `[shrink:]` `sideRail` `SizedBox(width: 60.w)` clamps hit target below `48px` at `1280×720` (`DEF-02` — HIGH)**
   - **What this is:** `_buildSideRail` fixes rail width to `60.w`, which resolves to `40.0px` on `1280×720` (720p Smart TVs and `WebViewportFrame`-letterboxed `1600×720`), clamping `_buildScrollButton`'s `minWidth: 48` down to `40.0×48.0`.
   - **Problem:** Violates `CON-002` minimum `48×48` logical pixel hit target on 720p TVs.
   - **Fix:** Use `math.max(48.0, 60.w)` for rail width and `math.max(48.0, 52.w)` / `math.max(48.0, 48.h)` for button dimensions.
   - **If we skip it:** Cursor hit targets shrink below WCAG/TV minimum `48×48` on 720p displays.

3. **`lib/presentation/pages/setup_wizard/steps/location_step.dart:491, 532` - `[shrink:]` `_DropdownPickerDialog` `itemExtent: 64.h` shrinks below `48px` at `1600×720` (`DEF-03` — HIGH)**
   - **What this is:** `final itemExtent = 64.h;` resolves to `42.67px` at `720px` height, overriding `FocusableWidget`'s `minHeight: 48`.
   - **Problem:** Violates `CON-002` / `FocusableWidget` minimum `48px` row hit height on 720p screens.
   - **Fix:** Extract a shared helper `double _rowHeight() => math.max(48.0, 64.h);` used by both `_scheduleInitialJump()` and `build()` (`itemExtent`).
   - **If we skip it:** Province/city rows become undersized (`42.67px`) on 720p TVs and could clip under taller text metrics.

4. **`lib/presentation/pages/settings/settings_menu_page.dart:59-75` - `[merge:]` `SettingsMenuPage` drops `isWebOverride` for its 15 child sections (`DEF-04` — MEDIUM)**
   - **What this is:** `_sections` is a `const` list ignoring `widget.isWebOverride`.
   - **Problem:** Full `SettingsMenuPage` integration with active Web `sideRail` across all 15 `IndexedStack` sections cannot be exercised with `SettingsMenuPage(isWebOverride: true)`, and `isWebOverride: false` on Web fails to suppress child rails.
   - **Fix:** Initialize `_sections` in `initState()` (and refresh in `didUpdateWidget` if `oldWidget.isWebOverride != widget.isWebOverride`) forwarding `isWebOverride: widget.isWebOverride` to all 15 sections.
   - **If we skip it:** `SettingsMenuPage` test override is inconsistent between sidebar and child panels, hiding multi-section `IndexedStack` layout interactions.

5. **`lib/presentation/widgets/tv_scrollable_area.dart:109-125, 143-150` - `[shrink:]` Stale `_pendingScrollTarget` on controller swap & un-reset `_metrics` on detach (`DEF-05` — MEDIUM)**
   - **What this is:** `didUpdateWidget` does not clear `_pendingScrollTarget` or increment `_scrollAnimationToken` when `controller` changes, and `_syncMetricsFromController` returns early when `!hasClients` without resetting `_metrics` to `_TvScrollMetricsState.empty`.
   - **Problem:** Swapping controllers mid-animation computes the next offset from the old controller's target; detaching a scrollable leaves stale `▲`/`▼` buttons visible.
   - **Fix:** In `didUpdateWidget` controller-swap branch, set `_pendingScrollTarget = null; _scrollAnimationToken++;` and reset `_metrics = _TvScrollMetricsState.empty` when `!_effectiveController.hasClients`.
   - **If we skip it:** Edge-case scroll jump glitch on dynamic controller swaps or transiently detached scrollables.

6. **Test Assertion Strengthening (`MUT-01` through `MUT-06` — HIGH / Required by §0.5):**
   - **`test/core/theme/app_scroll_behavior_test.dart` (`MUT-01`):** Add a test inspecting `MiqotulKhoirApp` (or `MaterialApp.scrollBehavior` built from `main.dart`) so removing `scrollBehavior: const AppScrollBehavior()` from `lib/main.dart:244` fails the suite.
   - **`test/presentation/widgets/tv_scrollable_area_test.dart` (`MUT-02`):** Assert disabled `InkWell.onTap == null` / `Semantics` `isEnabled == false` at `offset == 0.0` (for `▲`) and `offset == maxScrollExtent` (for `▼`), assert exact adaptive step `260.0` (`400 * 0.65`) and `scrollStep` override, assert `0.w` rail width (`listWidth == 600.0`) + `footerBar` `trailingFooterWidget` when `isWebOverride: false`, test `48×48` hit targets at `1280×720`, and test `didUpdateWidget` controller swap.
   - **`test/presentation/pages/setup_wizard/location_step_picker_test.dart` (`MUT-03`):** Test the 23-city list containing `'Kabupaten Penukal Abab Lematang Ilir'` at **`1600×720`**, asserting zero overflow and row height `>= 48.0`.
   - **`test/presentation/pages/settings/settings_menu_scroll_test.dart` (`MUT-04`):** Actually tap `'Tentang Aplikasi'` after scrolling down via `Gulir ke bawah` and assert `AboutSection` becomes active (eliminating `cacheExtent` false-positive).
   - **`test/presentation/pages/settings/sections/imam_schedule_scroll_test.dart` (`MUT-05`):** Assert `ScrollController.offset > 0` after clicking `Gulir ke bawah` (removing `ensureVisible` masking), open `_ImamPickerDialog` at `1600×720`, and test 0-imam empty list (`'— Kosongkan —'` only, arrows hidden, `Batal` visible).
   - **`test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart` (`MUT-06`):** Register `addTearDown` *before* mutating `tester.view`, and test `WisdomQuoteSection` & `MidnightModeSection` in `OFF` state (verifying `TvScrollableArea` remains scrollable) plus `OFF → ON` transition.

7. **`docs/spec/tv-cursor-scroll-ergonomics-spec.md:181` - `[yagni:]` Align `@visibleForTesting` documentation on `TvScrollableArea.isWebOverride` (`DEF-06` — LOW, Optional)**
   - **What this is:** Spec §4.1 marks `TvScrollableArea.isWebOverride` `@visibleForTesting`, whereas implementation omits it so parent pages in `lib/` can forward overrides without `invalid_use_of_visible_for_testing_member` warnings.
   - **Fix:** Document `isWebOverride` in Spec §4.1 as an unannotated optional override parameter (matching implementation).

---

## 7. Pólya's Two Golden Questions (Looking Back & Knowledge Promotion)

- **Can you use the result?**
  - **Reusable Artifacts:** `TvScrollableArea` (`lib/presentation/widgets/tv_scrollable_area.dart`) and `AppScrollBehavior` (`lib/core/theme/app_scroll_behavior.dart`) are fully decoupled presentation/theme primitives ready for any future dialog, list, or settings screen in Miqotul Khoir TV.
- **Can you use the method?**
  - **Promoted Pattern:** Monotonic `_scrollAnimationToken` guarding `_pendingScrollTarget` in `animateTo(...).whenComplete(...)` eliminates rapid-click cancellation races whenever consecutive taps clamp to the same scroll boundary (`maxScrollExtent` / `0.0`).
  - **Memory Promotion:** After remediation passes Iteration 2 `GO`, promote the `TvScrollableArea` pattern (`math.max(48.0, ...)` TV hit-target clamping, `ExcludeFocus` for cursor-only helpers, `TvScrollableArea` outside `IgnorePointer` disabled blocks) to `.agents/instructions/memory.instructions.md` via `/to-memory`.

---

## 8. Can You See It at a Glance? (Holistic Perception - Pólya, p. 59–61)

```text
[Smart TV Cursor / Mouse / Android TV D-Pad]
                    │
                    ▼
[MaterialApp + AppScrollBehavior + IslamicTheme.scrollbarTheme]
                    │
                    ▼
[TvScrollableArea (explicit ScrollController + ScrollMetricsNotification)]
   ├── Cross-Platform: Interactive Scrollbar + trailingFooterWidget (Tutup / Batal)
   └── Web Only (Option B: isWebOverride ?? kIsWeb) & isScrollable:
         ├── footerBar (shrinkWrap: true/false) ──▶ LocationPicker (640.w), ImamPicker (76.h), Settings Sidebar
         └── sideRail (max(48, 60.w))           ──▶ All 15 Settings Sections (outside IgnorePointer)
               └── ExcludeFocus(true) on ▲/▼    ──▶ Zero Android TV D-Pad hijacking
```

- **At-a-Glance Summary:** Pointer drag works app-wide via `AppScrollBehavior`, while `TvScrollableArea` adds interactive `Scrollbar` cross-platform and Web-only `ExcludeFocus` `▲`/`▼` scroll controls in non-overlapping `footerBar`/`sideRail` regions without touching Domain or Data layers.
- **Visual Diagram Validated:** Yes — clean separation across all 18 vertical scrollables.

---

## 9. Lean Scoreboard, Transparency & Release Readiness Gate

### 9.1 Lean Scoreboard
- **Lines Deleted:** `1,323` (mostly re-indented wrapping around existing scroll views)
- **Helpers Reused:** `1` shared `TvScrollableArea` reused across `18` scroll surfaces (`15` Settings sections + `1` sidebar + `2` picker dialogs)
- **Net Diff Impact:** `+332` net lines across `19` modified files + `2` new production files (`app_scroll_behavior.dart`, `tv_scrollable_area.dart`) + `6` new test files.

### 9.2 Scope Limitations & Transparency
- **Not checked:** Physical Smart TV hardware browser rendering (LG WebOS / Samsung Tizen remote cursor behavior verified structurally and via Flutter widget tests, not on physical TV hardware).
- **Residual Risks / Upgrade Triggers:** None once `DEF-01`..`DEF-05` and `MUT-01`..`MUT-06` are remediated.

### 9.3 Release & Launch Readiness Gate (`GO | NO-GO`)
- **Release Decision:** **`GO`** *(Iteration 2 Re-Audit cleared all 12 Iteration 1 items `DEF-01`–`DEF-06` and `MUT-01`–`MUT-06`; 0 carried-forward blockers, 0 new regressions, 666/666 tests green, Web release & Android debug builds green)*.
- **Backward Compatibility & Migration Safety:** `N/A` — zero schema, storage, or API changes.
- **Timed Rollback Plan (`< 5 Minutes`):**
  1. **Revert Trigger:** Any Smart TV Web/Android TV scroll freeze, layout overflow at 720p/1080p, or D-Pad focus trap reported after release.
  2. **Rollback Action (`< 5 min`):** `git revert <merge-commit-sha>`, rebuild Web bundle (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`) and redeploy to GitHub Pages; revert APK build if published.
  3. **Post-Rollback Verification:** Run `dart analyze` + `flutter test --reporter=expanded` (confirming `628+` tests green) and verify Setup Wizard + Settings open cleanly.

---

## 10. Iteration 2 Re-Audit Verification Ledger (2026-12-09)

Independent read-only subagent (`Iteration 2 Scroll Ergonomics Re-Auditor`, `cbfc84a3-6a17-4fec-aef1-641f0e6b9e66`) verified every Iteration 1 finding directly against repository source:

| Prior ID | Verified Source Seam | Iteration 2 Verdict |
| :--- | :--- | :---: |
| `DEF-01` | `wisdom_quote_section.dart:138-150`, `midnight_mode_section.dart:110-122` | `RESOLVED ✅` |
| `DEF-02` | `tv_scrollable_area.dart:2, 231-235, 251-253` (`math.max(48.0, ...)`) | `RESOLVED ✅` |
| `DEF-03` | `location_step.dart:1, 480, 495-498, 536, 573` (`_rowHeight()`) | `RESOLVED ✅` |
| `DEF-04` | `settings_menu_page.dart:59-94`, `reset_section.dart:18-20, 171, 190` | `RESOLVED ✅` |
| `DEF-05` | `tv_scrollable_area.dart:110-128, 146-156` (swap token + detach reset) | `RESOLVED ✅` |
| `DEF-06` | `docs/spec/tv-cursor-scroll-ergonomics-spec.md:170, 181` | `RESOLVED ✅` |
| `MUT-01` | `test/core/theme/app_scroll_behavior_test.dart:30-50` (`MiqotulKhoirApp`) | `RESOLVED ✅` |
| `MUT-02` | `test/presentation/widgets/tv_scrollable_area_test.dart:28-35, 102-258, 315-364` | `RESOLVED ✅` |
| `MUT-03` | `test/presentation/pages/setup_wizard/location_step_picker_test.dart:271-316` | `RESOLVED ✅` |
| `MUT-04` | `test/presentation/pages/settings/settings_menu_scroll_test.dart:157-171` | `RESOLVED ✅` |
| `MUT-05` | `test/presentation/pages/settings/sections/imam_schedule_scroll_test.dart:169-325` | `RESOLVED ✅` |
| `MUT-06` | `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart:172-309` | `RESOLVED ✅` |
