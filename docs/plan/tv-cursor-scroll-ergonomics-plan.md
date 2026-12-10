---
goal: "Implement Smart TV Cursor-Mode & Scroll Ergonomics Across Web & Android TV"
version: "1.1.0"
date_created: "2026-12-09"
last_updated: "2026-12-10"
status: "Completed" # Approved via APPROVAL-P4; all tasks and full verification passed
spec_ref: "docs/spec/tv-cursor-scroll-ergonomics-spec.md"
tags: ["polya", "plan", "tracer-bullets", "vertical-slicing", "clean-architecture", "flutter-web", "android-tv"]
---
<!-- markdownlint-disable -->

# Implementation Plan: Smart TV Cursor-Mode & Scroll Ergonomics

> [!IMPORTANT]
> **THE PAUSE RULE & VERTICAL SLICING MANDATE:**  
> All tasks in this plan are organized into **Vertical Feature Slices (Tracer Bullets)** delivering testable user-facing scroll & picker capabilities in small XS–M batches (zero XL tasks, zero horizontal layer-only phases).  
> After each phase is verified, execution MUST halt for explicit user approval before proceeding to the next phase. Functional code MUST NOT be written until this plan is approved.

---

## 1. Overview & High-Level Mental Model

This plan operationalizes `docs/spec/tv-cursor-scroll-ergonomics-spec.md` (Option B: comprehensive coverage across Setup Wizard pickers, Settings sidebar, Imam Schedule picker, and all 15 Settings sections). It starts by landing a working end-to-end slice on the user's exact reported flow (**Setup Wizard → Lokasi Masjid → Pilih Provinsi / Pilih Kota**) backed by `AppScrollBehavior`, `IslamicTheme.scrollbarTheme`, and the reusable `TvScrollableArea` widget, then expands cleanly into the Settings sidebar, Imam Schedule, and the remaining 14 Settings sections in 3–5 file batches before running full verification.

### Topological Data Flow Diagram

```text
[Smart TV Virtual Cursor / Mouse / Touch / Android TV D-Pad]
                           │
                           ▼
[MaterialApp + AppScrollBehavior (lib/main.dart)]
  ├── Pointer drag (mouse + touch + stylus + trackpad)
  └── IslamicTheme.scrollbarTheme (interactive thumbVisibility)
                           │
                           ▼
[TvScrollableArea (lib/presentation/widgets/tv_scrollable_area.dart)]
  ├── ScrollController (internal or external, e.g. AboutSection / Picker — explicit binding, never PrimaryScrollController)
  ├── NotificationListener<ScrollMetricsNotification> ──▶ TvScrollMetricsState
  │     ├── showCursorControls = (isWebOverride ?? kIsWeb) && isScrollable  [Option B: Web-only ▲/▼]
  │     ├── isScrollable  (maxScrollExtent > 1.0)
  │     ├── canScrollUp   (pixels > 0.5)
  │     └── canScrollDown (pixels < maxScrollExtent - 0.5)
  ├── Layout: footerBar (shrinkWrap: true for dialogs, false for sidebar) ──▶ _DropdownPickerDialog (640.w / 64.h), _ImamPickerDialog (76.h), SettingsMenuPage sidebar
  └── Layout: sideRail  ──▶ All 15 Settings sections (non-overlapping right rail on Web; 0.w on Android TV)
        └── ExcludeFocus(excluding: true) on ▲/▼ buttons ──▶ Zero Android TV D-Pad hijacking
```

---

## 2. 📏 Task Sizing Matrix

Every task is strictly bounded to Size **S** or **M** (2–5 files). Zero Size **L** or **XL** tasks exist.

| Size | Files Impacted | Scope | Example |
| :--- | :---: | :--- | :--- |
| **XS** | 1 | Single pure function or config change | Theme token update |
| **S** | 1–2 | Focused vertical component slice | Settings sidebar scroll controls + test |
| **M** | 3–5 | Standard Vertical Feature Slice (Tracer Bullet) | `TvScrollableArea` + Location picker + tests |
| **L** | 5–8 | Multi-component flow (avoided in this plan) | — |
| **XL** | 8+ | **Strictly Prohibited** | Decomposed into 4–5 file batches (`TASK-005..008`) |

---

## 3. Phased Implementation Sequence (Vertical Tracer Bullets)

> **EXECUTION DIRECTIVE FOR AI AGENTS (`/to-code` & `/to-code auto`):**  
> - **Interactive Mode (`/to-code`):** Execute ticket by ticket. Run `check:task` (from `docs/ARCHITECTURE.md` §8.2) after each slice, then pause for user confirmation at each `APPROVAL` gate.  
> - **Autonomous Mode (`/to-code auto`):** Advance automatically through verified green tickets (`check:task` passing) until all phases complete or one of the **4 Circuit Breakers** triggers (*Ambiguous Spec*, *3x Verification Failure*, *Ratchet Regression*, or *Untracked Dependency/Architecture Change*).

### Implementation Phase 1: Land — Pointer Scroll Foundation & Setup Wizard Location Picker Tracer Bullet
*Goal: Deliver immediate, verifiable cursor-mode scrollability on the user's reported flow (`Lokasi Masjid` → `Pilih Provinsi` & `Pilih Kota`) with zero mocks.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-001 | **App-Wide Pointer ScrollBehavior & Scrollbar Theme** — Create `AppScrollBehavior` (`lib/core/theme/app_scroll_behavior.dart`), add Islamic Glassmorphism `scrollbarTheme` in `lib/core/theme/islamic_theme.dart`, wire `scrollBehavior: const AppScrollBehavior()` into `MaterialApp` in `lib/main.dart`, and add widget/unit test `test/core/theme/app_scroll_behavior_test.dart` *(High Risk: ASSUMPTION-003)* | REQ-001, CON-003 | AC-001, AC-009 | - | 4 (M) | [x] | 2026-12-09 |
| TASK-002 | **Reusable `TvScrollableArea` & Setup Wizard Location Picker Upgrade** — Create `TvScrollableArea` (`sideRail` & `footerBar`, `shrinkWrap` for `Dialog` `MainAxisSize.min` + `Flexible(fit: FlexFit.loose)`, Web-only `▲`/`▼` gate via `isWebOverride ?? kIsWeb` per Option B, `Scrollbar`, `ScrollMetricsNotification`, adaptive scroll step, `ExcludeFocus` on `▲`/`▼`) in `lib/presentation/widgets/tv_scrollable_area.dart`; upgrade `_DropdownPickerDialog<T>` in `lib/presentation/pages/setup_wizard/steps/location_step.dart` (`StatefulWidget` + `ScrollController` + widened `maxWidth: 640.w` + `itemExtent: 64.h` + post-frame jump to `selectedItem` + selected border + `footerBar(shrinkWrap: true)` with `Tutup`); add `test/presentation/widgets/tv_scrollable_area_test.dart` and `test/presentation/pages/setup_wizard/location_step_picker_test.dart` covering `1920×1080` & `1600×720` *(High Risk: ASSUMPTION-001)* | REQ-002, REQ-003, CON-001, CON-002, CON-005 | AC-002, AC-003, AC-004, AC-005 | TASK-001 | 4 (M) | [x] | 2026-12-09 |
| VERIFY-P1 | **VERIFY (`check:task`):** Run `dart analyze` + `flutter test test/core/theme/app_scroll_behavior_test.dart test/presentation/widgets/tv_scrollable_area_test.dart test/presentation/pages/setup_wizard/ --reporter=expanded` (`docs/ARCHITECTURE.md` §8.2) | CON-004 | AC-001..AC-005 | TASK-002 | - | [x] | 2026-12-09 |
| APPROVAL-P1 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to proceed to Phase 2 (unless `/to-code auto`) | - | - | VERIFY-P1 | - | [x] | 2026-12-09 |

### Implementation Phase 2: Core Experience — Settings Sidebar & Imam Schedule Picker
*Goal: Make all 15 Settings categories and the Imam Schedule picker fully navigable via Smart TV virtual cursor.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-003 | **Settings 15-Category Sidebar Cursor Scrollability** — Wrap `SettingsMenuPage` sidebar `ListView.builder` (`lib/presentation/pages/settings/settings_menu_page.dart`) with `TvScrollableArea(layout: TvScrollControlLayout.footerBar, shrinkWrap: false)` (explicit `controller: controller` binding) above `Tutup Pengaturan` so full `400.w` width is preserved and `Mode Hemat Daya` / `Reset Data` / `Tentang Aplikasi` are reachable by Web cursor; add `test/presentation/pages/settings/settings_menu_scroll_test.dart` at `1920×1080` & `1600×720` | REQ-004, CON-001, CON-002, CON-005 | AC-004, AC-006 | TASK-002 | 2 (S) | [x] | 2026-12-09 |
| TASK-004 | **Imam Schedule Section & `_ImamPickerDialog` Cursor Ergonomics** — Wrap `ImamScheduleSection` vertical `SingleChildScrollView` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)` (explicit `controller: controller`) and upgrade `_ImamPickerDialog` (`lib/presentation/pages/settings/sections/imam_schedule_section.dart`) to a `StatefulWidget` with `ScrollController`, **`itemExtent: 76.h`** (fitting `_ImamPickerItem`'s verified `~68.h` height), jump to `currentImamId`, selected border, and `footerBar(shrinkWrap: true)` preserving `Batal`; add `test/presentation/pages/settings/sections/imam_schedule_scroll_test.dart` at `1920×1080` & `1600×720` *(High Risk: ASSUMPTION-002)* | REQ-005, CON-001, CON-002, CON-005 | AC-007 | TASK-002 | 2 (S) | [x] | 2026-12-09 |
| VERIFY-P2 | **VERIFY (`check:task`):** Run `dart analyze` + `flutter test test/presentation/pages/settings/settings_menu_scroll_test.dart test/presentation/pages/settings/sections/imam_schedule_scroll_test.dart --reporter=expanded` | CON-004 | AC-006, AC-007 | TASK-003, TASK-004 | - | [x] | 2026-12-09 |
| APPROVAL-P2 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to proceed to Phase 3 (unless `/to-code auto`) | - | - | VERIFY-P2 | - | [x] | 2026-12-09 |

### Implementation Phase 3: Expand — Remaining 14 Settings Sections in Sized Vertical Batches
*Goal: Roll out `TvScrollableArea(layout: TvScrollControlLayout.sideRail)` across every remaining Settings section in 3–5 file batches with zero layout overflow and preserved `AboutSection` D-Pad scroll.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-005 | **Prayer & Timing Settings Sections Batch** — Wrap `ListView` bodies of `ihtiyat_section.dart`, `iqomah_section.dart`, `dhuha_section.dart`, and `display_timing_section.dart` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)` (explicit `controller: controller` binding for `IndexedStack` safety); create `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart` verifying overflow-free rendering at `1920×1080` & `1600×720` and adaptive hide on short `DhuhaSection` *(High Risk: ASSUMPTION-002)* | REQ-006, CON-002, CON-005 | AC-002, AC-008 | TASK-002 | 5 (M) | [x] | 2026-12-09 |
| TASK-006 | **Identity, Alerts, Running Text & Treasury Sections Batch** — Wrap `SingleChildScrollView` bodies of `identity_section.dart`, `alert_settings_section.dart`, `running_text_section.dart`, and `treasury_section.dart` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)` (explicit `controller: controller`); expand `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart` at `1920×1080` & `1600×720` *(High Risk: ASSUMPTION-002)* | REQ-006, CON-002, CON-005 | AC-008 | TASK-005 | 5 (M) | [x] | 2026-12-09 |
| TASK-007 | **Security, Wisdom Quote, Slideshow & Midnight Mode Sections Batch** — Wrap `SingleChildScrollView` bodies of `security_section.dart`, `wisdom_quote_section.dart`, `slideshow_section.dart`, and `midnight_mode_section.dart` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)` (explicit `controller: controller`), verifying `ScrollMetricsNotification` updates when feature toggles expand content at `1920×1080` & `1600×720`; expand `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart` *(High Risk: ASSUMPTION-002)* | REQ-006, CON-002, CON-005 | AC-003, AC-008 | TASK-006 | 5 (M) | [x] | 2026-12-09 |
| TASK-008 | **Reset & About Sections Batch (External Controller Symmetry)** — Wrap `reset_section.dart` and `about_section.dart` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)`, passing `AboutSection`'s existing `_scrollController` so both D-Pad `arrowUp`/`arrowDown` (`_scrollStep = 120.0`, preserving `test/presentation/pages/settings/sections/about_section_test.dart`) and Web cursor `▲`/`▼` operate symmetrically without double-dispose; expand `test/presentation/pages/settings/settings_sections_cursor_scroll_test.dart` | REQ-006, CON-005 | AC-008 | TASK-007 | 3 (S) | [x] | 2026-12-09 |
| VERIFY-P3 | **VERIFY (`check:task`):** Run `dart analyze` + `flutter test test/presentation/pages/settings/ --reporter=expanded` | CON-004 | AC-008 | TASK-008 | - | [x] | 2026-12-09 |
| APPROVAL-P3 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to proceed to Phase 4 (unless `/to-code auto`) | - | - | VERIFY-P3 | - | [x] | 2026-12-09 |

### Implementation Phase 4: Hardening, Boundary Audit & Full Verification
*Goal: Stress-test edge cases (longest city names, rapid clicks, D-Pad traversal isolation, purity guards) and pass all `check:full` gates.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-009 | **Boundary Variation, Visual Hygiene & Purity Hardening** — Add edge-case tests in `test/presentation/widgets/tv_scrollable_area_test.dart` and `test/presentation/pages/setup_wizard/location_step_picker_test.dart` covering longest city name (`Kabupaten Penukal Abab Lematang Ilir`), empty/6-item non-scrollable lists, Android TV (`isWebOverride: false`) hiding `▲`/`▼` while retaining `Scrollbar` and `Tutup`/`Batal` (Option B), rapid double-taps during scroll animation, and `ExcludeFocus` D-Pad isolation at `1920×1080` & `1600×720`; run `npx impeccable detect --json` on modified presentation files and resolve any flagged anti-patterns | CON-001, CON-002, CON-003, CON-004 | AC-002, AC-004, AC-005, AC-009 | TASK-003, TASK-004, TASK-008 | 2 (S) | [x] | 2026-12-09 |
| VERIFY-P4 | **VERIFY (`check:full`):** Run `dart analyze` (`0` errors, `<= 1` warning, `<= 4` infos) + `flutter test --reporter=expanded` (including `web_architecture_purity_test.dart`, `about_section_test.dart`, `settings_menu_page_test.dart`) + `dart format --output=none --set-exit-if-changed <modified/created files>` (`0` unformatted; total repo `<= 15` per `docs/ARCHITECTURE.md` §8.3) + `npx impeccable detect --json lib/presentation/widgets/tv_scrollable_area.dart lib/presentation/pages/setup_wizard/steps/location_step.dart lib/presentation/pages/settings/settings_menu_page.dart` + `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` + `flutter build apk --debug` | CON-003, CON-004 | AC-009 | TASK-009 | - | [x] | 2026-12-09 |
| APPROVAL-P4 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to declare plan complete | - | - | VERIFY-P4 | - | [x] | 2026-12-10 |

---

## 4. Contingency Plan B (Have Two Strings to Your Bow)

- **Risk / Failure Point 1 (Tight Settings Section Width Overflow with `sideRail`):** Adding a `60.w + 12.w` right rail in `TvScrollControlLayout.sideRail` could trigger a horizontal `RenderFlex` overflow in a wide Settings section (e.g., `ImamScheduleSection` or `SlideshowSection`).
  - **Primary Strategy (Plan A):** Use `TvScrollControlLayout.sideRail` (`60.w` rail + `12.w` gap beside `Expanded`).
  - **Contingency Strategy (Plan B):** Switch the affected section(s) to `TvScrollControlLayout.footerBar` (which consumes `0.w` horizontal width and places compact `[ ▲ ] [ ▼ ]` buttons below the scrollable viewport), keeping zero overlap and full section width.
  - **Trigger Condition:** Any widget test at `1920×1080` in `TASK-004` through `TASK-008` reports a horizontal `RenderFlex overflowed` exception.

- **Risk / Failure Point 2 (Longest City Name Truncation in `_DropdownPickerDialog`):** Even at widened `maxWidth: 640.w`, single-line `itemExtent: 64.h` might clip under unusually dense display scaling (`ASSUMPTION-001`).
  - **Primary Strategy (Plan A):** `maxWidth: 640.w`, `itemExtent: 64.h`, `maxLines: 1, overflow: TextOverflow.ellipsis`.
  - **Contingency Strategy (Plan B):** Increase `itemExtent` to `76.h` with `maxLines: 2, overflow: TextOverflow.ellipsis` while keeping exact `itemExtent` math intact.
  - **Trigger Condition:** Widget test with `'Kabupaten Penukal Abab Lematang Ilir'` (or visual review) reveals unreadable truncation.

---

## 5. Symmetry, Invariants & Problem Variation (Pólya, p. 199–214)

- **Symmetric Operations & Round-Trip Invertibility ($f^{-1}(f(x)) = x$):**
  - `scrollDown` $\leftrightarrow$ `scrollUp`: Clicking `▼` from top (`0.0`) to bottom (`maxScrollExtent`) and clicking `▲` repeatedly returns cleanly to `0.0` with `canScrollUp == false` and `canScrollDown == true`.
  - `attachControllerListener` $\leftrightarrow$ `detachControllerListener`: `TvScrollableArea` attaches in `initState`/`didUpdateWidget` and detaches in `didUpdateWidget`/`dispose`; internal controllers are disposed while external controllers remain owned by their caller (`AboutSection`, `_DropdownPickerDialog`, `_ImamPickerDialog`).
  - `openPicker` $\leftrightarrow$ `closePicker (Tutup / Batal)`: Opening and dismissing via `Tutup`/`Batal` or `Escape` leaves previously selected province/city/imam unchanged.
- **Variation of the Problem (Boundary Exploration):**
  - Vary list cardinality: `0`, `1`, `6` (fits viewport, hides controls), `27` (Jawa Barat), `38` (Jawa Timur).
  - Vary initial selection index: `null`, `0`, `1`, `middle`, `length - 1`.
  - Vary dynamic height: toggle Slideshow / Wisdom Quote / Imam Schedule OFF $\leftrightarrow$ ON and verify `ScrollMetricsNotification` toggles button visibility dynamically.
- **SOLID Checks at Blueprint Stage:**
  - *Single Responsibility (SRP):* `AppScrollBehavior` handles pointer drag devices only; `TvScrollableArea` manages scroll metrics and non-overlapping cursor scroll chrome only; picker dialogs manage selection state only.
  - *Open/Closed Principle (OCP):* New scrollable Settings sections or dialogs gain cursor scroll ergonomics by wrapping with `TvScrollableArea` without modifying `TvScrollableArea` internals.
  - *Dependency Inversion (DIP):* `TvScrollableArea` depends on Flutter's abstract `ScrollController` and builder callback, requiring zero knowledge of Cubits, repositories, or section business logic.

---

## 6. Risks & Extracted Assumptions

*Extracted from `docs/spec/tv-cursor-scroll-ergonomics-spec.md` Section 3:*

- **[ASSUMPTION-001]:** `maxWidth: 640.w` with `itemExtent: 64.h` and `maxLines: 1, overflow: TextOverflow.ellipsis` fits `'Kabupaten Penukal Abab Lematang Ilir'` (36 chars) cleanly on 1 line at `1920×1080` and `1600×720`. — *Mitigation:* Verified in `TASK-002` and `TASK-009`; Contingency Plan B uses `itemExtent: 76.h` with `maxLines: 2`.
- **[ASSUMPTION-002]:** On Web (`isWeb == true`), `TvScrollControlLayout.sideRail` (`60.w + 12.w`) fits inside all 15 Settings sections at `1920×1080` and `1600×720` without horizontal overflow (Android TV APK is unaffected at `0.w` per Option B). — *Mitigation:* Every batch (`TASK-004..008`) runs explicit `1920×1080` and `1600×720` widget tests with `isWebOverride: true` asserting `tester.takeException() == null`; Contingency Plan B switches any overflowing section to `footerBar`.
- **[ASSUMPTION-003]:** Global `PointerDeviceKind.mouse` in `AppScrollBehavior` does not disrupt existing widget tests or single-click tap interactions. — *Mitigation:* Verified in `TASK-001` and full `628+` test run in `VERIFY-P4`.
- **[RISK-001]:** `ScrollController` passed to `TvScrollableArea` from `AboutSection` or picker dialogs could double-dispose if ownership tracking is wrong. — *Mitigation:* Explicit `_ownsController` flag in `TvScrollableArea` plus disposal lifecycle test in `TASK-002` and `TASK-008`.
- **[RISK-002]:** `ScrollMetricsNotification` may not fire if a `SingleChildScrollView` / `ListView` inside a `BlocBuilder` swaps trees without notifying post-frame. — *Mitigation:* Schedule a post-frame `_syncMetrics()` callback in `TvScrollableArea.initState` and `didUpdateWidget` in addition to `ScrollController.addListener` and `NotificationListener<ScrollMetricsNotification>`.

---

## 7. Rollback & Recovery Strategy

Because this feature makes zero database schema, repository, or state-machine changes, rollback is strictly localized and instantaneous:
1. Revert the presentation/theme commits: `git revert HEAD~N..HEAD` (or revert specific task commits).
2. Remove newly added files if reverting manually: `lib/core/theme/app_scroll_behavior.dart`, `lib/presentation/widgets/tv_scrollable_area.dart`, and their corresponding unit/widget test files.
3. Re-run `dart analyze` and `flutter test --reporter=expanded` to confirm return to the prior 628-test baseline.
4. Rebuild Web bundle (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`) if an updated build was already deployed to GitHub Pages.

---

## 8. 🚩 Pre-Flight Self-Correction Checklist (Anti-Patterns)

- [x] **No Horizontal Slicing:** Phase 1 lands end-to-end cursor scrollability on the Setup Wizard Location Picker immediately; Phases 2–3 expand vertically by user-facing screen/dialog groups.
- [x] **No Bloated Tasks (XL):** Every single task touches 2–5 files (Size S or M); 14 remaining Settings sections are split across 4 focused batches (`TASK-005..008`).
- [x] **Strict Traceability:** Every actionable task (`TASK-001..009`) links to verified `REQ-XXX` / `CON-XXX` and `AC-XXX` IDs in `docs/spec/tv-cursor-scroll-ergonomics-spec.md`.
- [x] **Deterministic Dependencies:** `Dep` column points strictly bottom-up (`TASK-001` → `TASK-002` → Phases 2–3 → `TASK-009`).
- [x] **Mandatory Verification & Approval:** Every phase ends with `VERIFY-P1..P4` (`check:task` / `check:full`) and `APPROVAL-P1..P4` pause gates.
