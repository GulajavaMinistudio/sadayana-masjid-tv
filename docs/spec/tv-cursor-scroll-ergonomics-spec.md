---
title: "Smart TV Cursor-Mode & Scroll Ergonomics Across Web & Android TV"
version: "1.1.0"
date_created: "2026-12-09"
last_updated: "2026-12-09"
status: "Revised"
tags: ["polya", "spec", "clean-architecture", "flutter-web", "android-tv", "ux-ergonomics"]
---
<!-- markdownlint-disable -->

# Technical Specification: Smart TV Cursor-Mode & Scroll Ergonomics

## 1. Pólya Phase 1: Understanding the Problem

### 1.1 The Unknown (Goal & Desired State)
- **Target Outcome:** Make every scrollable container and picker dialog in **Miqotul Khoir TV** fully operable using a Smart TV browser remote in **virtual cursor / pointer mode** (where directional keys move an on-screen pointer and only `OK/Enter` triggers clicks, without requiring a physical scroll wheel, `CH+/CH-` mapping, or keyboard arrow events), while preserving 100% of existing **Android TV D-Pad (`▲ ▼ ◄ ► / Select`)** focus traversal and zero visual overlap.
- **Definition of Completion:**
  1. Pointer/mouse click-drag scrolling works across the app via a custom `ScrollBehavior` registered on `MaterialApp`, backed by a consistent `ScrollbarThemeData` in `IslamicTheme.darkTheme()`.
  2. A reusable `TvScrollableArea` widget provides an always-visible interactive `Scrollbar` across both Web and Android TV, and on **Web** (`widget.isWebOverride ?? kIsWeb`) renders adaptive, non-overlapping clickable `▲` (scroll up) and `▼` (scroll down) controls whenever scrollable content overflows its viewport (`maxScrollExtent > 1.0`), automatically hiding those controls on Android TV APK (`0.w` layout cost) and whenever content fits within the viewport.
  3. `_DropdownPickerDialog<T>` (Province and City/Regency pickers in Setup Wizard, widened to `maxWidth: 640.w` with `itemExtent: 64.h`) and `_ImamPickerDialog` (Imam Schedule picker in Settings, `itemExtent: 76.h` matching `_ImamPickerItem`'s verified `~68.h` rendered height) jump directly to the currently selected item on open, visually distinguish the selected item even under pointer highlight mode, and expose a non-overlapping footer bar with an explicit dismiss (`Tutup`/`Batal`) button on both platforms plus clickable `▲`/`▼` scroll controls on Web.
  4. `SettingsMenuPage`'s 15-category sidebar and all 15 Settings sections use `TvScrollableArea` (with zero overlap and preserved D-Pad behavior, including `AboutSection`'s existing `arrowUp`/`arrowDown` keyboard handler).
- **Explicit Non-Goals (Out of Scope):**
  - No SQLite / IndexedDB schema changes, repository contract changes, or Domain entity modifications.
  - No changes to prayer-time calculation, `DisplayState` state machine, or audio/fullscreen browser APIs.
  - No replacing `FocusableWidget` D-Pad interaction model on Android TV; D-Pad focus traversal must remain untouched and must never be hijacked by cursor-only scroll buttons.
  - No pagination or search-input text box inside `_DropdownPickerDialog` (typing on a TV remote without a keyboard is slower than jumping + clicking `▲`/`▼`).

### 1.2 The Data (Inputs, State & Source-Grounded Context)
All existing codebase seams inspected directly prior to authoring:
- **App Composition Root (`MaterialApp`):** `[VERIFIED: lib/main.dart:240-250]` — `MaterialApp` currently omits `scrollBehavior`, inheriting Flutter Web's default `MaterialScrollBehavior` whose `dragDevices` exclude `PointerDeviceKind.mouse`.
- **Theme System (`IslamicTheme`):** `[VERIFIED: lib/core/theme/islamic_theme.dart:27-100]` — defines dark Material 3 `ThemeData` with `IslamicColors` and `IslamicTypography`, but omits `scrollbarTheme`.
- **D-Pad Focus Primitive (`FocusableWidget`):** `[VERIFIED: lib/presentation/widgets/focusable_widget.dart:13-115]` — handles `LogicalKeyboardKey.select`, `enter`, and `gameButtonA`, and calls `onSelect` on tap with `minWidth: 48, minHeight: 48`.
- **Setup Wizard Location Picker (`LocationStep` & `_DropdownPickerDialog<T>`):** `[VERIFIED: lib/presentation/pages/setup_wizard/steps/location_step.dart:277-546]` — renders a `Dialog` constrained to `maxWidth: 520.w, maxHeight: 600.h` containing `ListView.builder` without a `ScrollController`, `itemExtent`, `Scrollbar`, scroll controls, or dismiss button. Relies solely on `autofocus: isSelected || (selectedItem == null && index == 0)` which fails to auto-scroll lazy off-screen selected items (e.g., `Kota Bandung` at index > 20 in Jawa Barat's 27-city list).
- **Settings Navigation Shell (`SettingsMenuPage`):** `[VERIFIED: lib/presentation/pages/settings/settings_menu_page.dart:40-235]` — left sidebar has fixed `width: 400.w` (`line 99`) with a `ListView.builder` (`line 123`) of 15 `_categories` (`lines 40-56`), overflowing 1080p `TVSafeArea` vertically so `Mode Hemat Daya`, `Reset Data`, and `Tentang Aplikasi` require scrolling. Right panel (`lines 218-227`) hosts `IndexedStack` of 15 `_sections`.
- **Imam Schedule Section & Dialog (`ImamScheduleSection`):** `[VERIFIED: lib/presentation/pages/settings/sections/imam_schedule_section.dart:108, 638, 1295-1350]` — vertical section uses `SingleChildScrollView` (`line 108`), 7-day tab bar uses horizontal `SingleChildScrollView` (`line 638`), and `_ImamPickerDialog` uses `ListView(shrinkWrap: true)` (`line 1310`) with a `Batal` button (`line 1341`) but no `ScrollController` or cursor scroll buttons.
- **About Section (`AboutSection`):** `[VERIFIED: lib/presentation/pages/settings/sections/about_section.dart:61-108]` — already owns `final ScrollController _scrollController` (`line 62`), `_scrollStep = 120.0` (`line 64`), and D-Pad `arrowDown`/`arrowUp` keyboard handler (`lines 72-99`) attached to `SingleChildScrollView` (`line 106`).
- **Remaining 13 Settings Sections:**
  - `ListView`-based timing sections: `[VERIFIED: lib/presentation/pages/settings/sections/ihtiyat_section.dart:40]`, `[VERIFIED: lib/presentation/pages/settings/sections/iqomah_section.dart:40]`, `[VERIFIED: lib/presentation/pages/settings/sections/dhuha_section.dart:40]`, `[VERIFIED: lib/presentation/pages/settings/sections/display_timing_section.dart:40]`.
  - `SingleChildScrollView`-based sections: `[VERIFIED: lib/presentation/pages/settings/sections/identity_section.dart:98]`, `[VERIFIED: lib/presentation/pages/settings/sections/alert_settings_section.dart:61]`, `[VERIFIED: lib/presentation/pages/settings/sections/running_text_section.dart:63]`, `[VERIFIED: lib/presentation/pages/settings/sections/treasury_section.dart:127]`, `[VERIFIED: lib/presentation/pages/settings/sections/security_section.dart:79]`, `[VERIFIED: lib/presentation/pages/settings/sections/wisdom_quote_section.dart:142]`, `[VERIFIED: lib/presentation/pages/settings/sections/slideshow_section.dart:216]`, `[VERIFIED: lib/presentation/pages/settings/sections/midnight_mode_section.dart:114]`, `[VERIFIED: lib/presentation/pages/settings/sections/reset_section.dart:168]`.

### 1.3 The Condition (Requirements, Constraints & Invariants)

- **REQ-001 (App-Wide Pointer Drag & Scrollbar Theme):** Register a custom `AppScrollBehavior` on `MaterialApp` in `lib/main.dart` enabling `PointerDeviceKind.touch`, `mouse`, `stylus`, `trackpad`, and `invertedStylus` as `dragDevices`, and configure a consistent Islamic Glassmorphism `ScrollbarThemeData` in `IslamicTheme.darkTheme()` (`interactive: true`, `thumbVisibility: WidgetStatePropertyAll(true)` when enabled on `Scrollbar`, rounded radius, `goldAmber`/`glassBorder` contrast).
- **REQ-002 (Reusable `TvScrollableArea` Widget):** Create a reusable Presentation widget `TvScrollableArea` (`lib/presentation/widgets/tv_scrollable_area.dart`) wrapping any vertical scrollable built with its provided `ScrollController` (accepting an optional external `ScrollController`). It MUST:
  - Render an interactive `Scrollbar(thumbVisibility: true, interactive: true)` bound to the same `ScrollController` on both Web and Android TV.
  - Reactively listen to both `ScrollController` updates and `ScrollMetricsNotification` (plus a post-frame initial sync) so `isScrollable` (`maxScrollExtent > 1.0`), `canScrollUp` (`pixels > 0.5`), and `canScrollDown` (`pixels < maxScrollExtent - 0.5`) update immediately on initial layout, viewport resize, and dynamic content toggle (e.g., enabling/disabling Slideshow, Wisdom Quote, or Imam Schedule).
  - Gate the clickable `▲`/`▼` cursor controls on `(widget.isWebOverride ?? kIsWeb) && isScrollable` (**Option B — Web-only cursor buttons**): on Android TV APK (`isWeb == false`), the `▲`/`▼` rail/buttons render `SizedBox.shrink()` (`0.w` horizontal cost) while `Scrollbar` and `trailingFooterWidget` (`Tutup`/`Batal`) remain active.
  - Support two non-overlapping control layouts (`TvScrollControlLayout.sideRail` for wide Settings panels; `TvScrollControlLayout.footerBar` for narrow sidebars and picker dialogs, with an optional `trailingFooterWidget`) AND an explicit `bool shrinkWrap` parameter (default `false`): when `layout == footerBar && shrinkWrap == true`, build `Column(mainAxisSize: MainAxisSize.min, children: [Flexible(fit: FlexFit.loose, ...), footer])` so short picker dialogs hug content cleanly; when `shrinkWrap == false`, use `Expanded` for bounded sidebars (`SettingsMenuPage`).
  - Completely hide the `▲`/`▼` controls when `!isWeb || !isScrollable` (leaving `trailingFooterWidget` visible when supplied).
  - Animate vertical scroll by an adaptive step (`clamp(viewportDimension * 0.65, 160.0, 480.0)`, or explicit `scrollStep` override) clamped to `[0.0, maxScrollExtent]` on button click, with `▲` disabled when `!canScrollUp` and `▼` disabled when `!canScrollDown`.
- **REQ-003 (Setup Wizard Location Picker Ergonomics):** Upgrade `_DropdownPickerDialog<T>` in `lib/presentation/pages/setup_wizard/steps/location_step.dart` to a `StatefulWidget` owning a `ScrollController` and using `TvScrollableArea(layout: TvScrollControlLayout.footerBar, shrinkWrap: true, trailingFooterWidget: <Tutup button>)`:
  - Widen dialog `maxWidth` from `520.w` to **`640.w`** (within `1728.w` TV safe width) and enforce uniform row geometry (`itemExtent: 64.h`, single-line `TextOverflow.ellipsis`) so even the verified longest city name in `assets/data/cities.json` (`'Kabupaten Penukal Abab Lematang Ilir'`, 36 chars) renders cleanly on 1 line with exact scroll offsets.
  - On open (`initState` / first layout via `addPostFrameCallback` clamped against `maxScrollExtent`), position the list so `selectedItem` (when present) is immediately visible near the upper-middle of the viewport (`((selectedIndex - 2).clamp(0, items.length - 1)) * itemExtent`).
  - Visually highlight `isSelected` with a distinct border (`IslamicColors.goldAmber.withValues(alpha: 0.65)`) in addition to the check icon so the current selection stands out even in pointer mode when keyboard focus highlight is inactive.
  - Provide an explicit `FocusableWidget` **`Tutup`** button in the dialog footer bar (`Navigator.of(context).pop()`).
- **REQ-004 (Settings Sidebar Cursor Scrollability):** Wrap the 15-category `ListView.builder` in `SettingsMenuPage` (`lib/presentation/pages/settings/settings_menu_page.dart`) with `TvScrollableArea(layout: TvScrollControlLayout.footerBar, shrinkWrap: false)` placed above the `Tutup Pengaturan` button so the full `400.w` width remains available for category labels and all 15 categories (`Identitas Masjid` through `Tentang Aplikasi`) are reachable via cursor click on Web without a scroll wheel.
- **REQ-005 (Imam Schedule & Imam Picker Ergonomics):** Wrap `ImamScheduleSection`'s main vertical `SingleChildScrollView` with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)`, and upgrade `_ImamPickerDialog` (`imam_schedule_section.dart`) to a `StatefulWidget` with a `ScrollController`, **`itemExtent: 76.h`** (accommodating `_ImamPickerItem`'s verified `[VERIFIED: lib/presentation/pages/settings/sections/imam_schedule_section.dart:1372-1414]` natural height of `~68.h`: `30.sp × 1.4` text + `20.h` padding + `4.h` bottom margin + border), initial scroll positioning to `currentImamId`, `TvScrollableArea(layout: TvScrollControlLayout.footerBar, shrinkWrap: true)` preserving the existing `Batal` button, and distinct selected-item border.
- **REQ-006 (All Remaining Settings Sections Coverage):** Wrap the vertical scrollable bodies of the remaining 14 Settings sections (`ihtiyat_section`, `iqomah_section`, `dhuha_section`, `display_timing_section`, `identity_section`, `alert_settings_section`, `running_text_section`, `treasury_section`, `security_section`, `wisdom_quote_section`, `slideshow_section`, `midnight_mode_section`, `reset_section`, `about_section`) with `TvScrollableArea(layout: TvScrollControlLayout.sideRail)`. For `AboutSection`, pass its existing `_scrollController` into `TvScrollableArea(controller: _scrollController, ...)` so its D-Pad `arrowUp`/`arrowDown` keyboard handler (`_scrollStep = 120.0`, `[VERIFIED: test/presentation/pages/settings/sections/about_section_test.dart:206-265]`) remains 100% functional alongside the new Web cursor controls.
- **CON-001 (Zero D-Pad Focus Hijacking):** The `▲` / `▼` cursor scroll buttons inside `TvScrollableArea` MUST be wrapped in `ExcludeFocus(excluding: true)` so Android TV / keyboard D-Pad directional traversal never detours onto scroll-helper buttons; D-Pad users continue moving directly between `FocusableWidget` items and `Tutup`/`Batal` buttons.
- **CON-002 (Zero Visual Overlap & Multi-Viewport TV Ergonomics):** Scroll controls MUST occupy dedicated non-overlapping layout space (`sideRail` or `footerBar`, never an overlapping `Stack` over text/buttons), render without overflow at both **`1920×1080`** and **`1600×720`** (`devicePixelRatio: 1.0`, matching `[VERIFIED: test/presentation/pages/settings/settings_menu_page_test.dart:199-214]`), use `flutter_screenutil` units (`.w`, `.h`, `.r`, `.sp`) exclusively, enforce minimum `48×48` logical pixel hit targets (`REQ-003` TV accessibility baseline), and expose semantic labels (`'Gulir ke atas'`, `'Gulir ke bawah'`).
- **CON-003 (Clean Architecture & Web Import Purity):** All new/modified code belongs strictly in `lib/core/theme/` and `lib/presentation/`. Zero imports of `dart:io`, `dart:js_interop`, `package:web`, or `lib/data/` in `lib/presentation/`; `test/analysis/web_architecture_purity_test.dart` MUST remain 100% green.
- **CON-004 (Quality Floor & Ratchets):** Preserve all `docs/ARCHITECTURE.md` §8.1–§8.3 quality ratchets: `0` analyzer errors, `<= 1` warning, `<= 4` infos, `0` suppressions (`// ignore:`), `0` skipped tests, `0` `TODO`/`FIXME` comments, passing `flutter test --reporter=expanded` (non-regressing above `628` passing tests), `0` unformatted files among all modified/created files (`dart format --output=none --set-exit-if-changed <modified files>`) with total repo unformatted files remaining `<= 15`, and `npx impeccable detect --json` clean (`[]`) on modified UI files.
- **CON-005 (Lifecycle, Disposal & `PrimaryScrollController` Isolation):** When `TvScrollableArea` creates an internal `ScrollController`, it MUST dispose it in `dispose()`. When an external `controller` is passed (e.g., `AboutSection`, `_DropdownPickerDialog`), `TvScrollableArea` MUST attach/detach its listener cleanly and MUST NOT dispose the external controller. Furthermore, because `SettingsMenuPage` mounts all 15 sections simultaneously inside `IndexedStack` (`[VERIFIED: lib/presentation/pages/settings/settings_menu_page.dart:221]`), every scrollable created inside `TvScrollableArea.builder(context, controller)` MUST bind `controller: controller` explicitly (so `primary` defaults to `false` and `PrimaryScrollController` is never shared across multiple `ScrollPosition`s), and `Scrollbar` MUST bind the same `controller`.

### 1.4 Condition Sanity Check & Completeness Audit (Pólya, p. 7, 33)
- **Is the condition sufficient to determine the unknown?** Yes. Every scrollable surface in Setup Wizard and Settings is enumerated (`[VERIFIED: file:line]`), layout geometry (`sideRail` vs `footerBar`) is deterministically assigned by container width, scroll-step formula and initial-offset formula are fully specified, and D-Pad non-interference is mechanically enforced via `ExcludeFocus`.
- **Is it insufficient?** No gaps remain. Short lists (`maxScrollExtent <= 1.0`), empty lists (`items.isEmpty`), dynamic toggle expansions (`ScrollMetricsNotification`), and disposal ownership are all explicitly defined.
- **Is it redundant or contradictory?** No. `AppScrollBehavior` mouse-drag and clickable `▲`/`▼` controls are complementary (drag helps air-mouse/trackpad/mouse; buttons guarantee operability on D-Pad-cursor TV remotes without drag/wheel). `ExcludeFocus` resolves any potential conflict between clickable cursor arrows and Android TV D-Pad traversal.
- **Did you use ALL the data?** Yes — all 15 Settings sections, `SettingsMenuPage`, `_DropdownPickerDialog`, `_ImamPickerDialog`, `IslamicTheme`, and `MaterialApp` are mapped.
- **Did you use the WHOLE condition?** Yes — all 6 `REQ` items and 5 `CON` constraints map directly to Acceptance Criteria (`AC-001..AC-009`).

### 1.5 Indirect Proof & Negative Invariant Analysis (Pólya, p. 162–171)
- **Negative Hypothesis 1 (Off-bounds scroll jump on small/empty list):** *What if `selectedItem` is at the last index of a 27-city list, or `items` is empty, or `maxScrollExtent` is smaller than computed `initialOffset`?*
  - **Safe Guard:** Guard `items.isEmpty` (dialog opener already guards `items.isEmpty`; inside dialog, clamp target offset against `controller.position.maxScrollExtent` inside a single `WidgetsBinding.instance.addPostFrameCallback` after `hasClients` is verified). Never call `jumpTo` or `animateTo` without checking `mounted && controller.hasClients && controller.positions.length == 1`.
- **Negative Hypothesis 2 (Controller double-dispose or leaked listener):** *What if `AboutSection` passes `_scrollController` to `TvScrollableArea` and `TvScrollableArea.dispose()` disposes it before `AboutSection.dispose()` runs?*
  - **Safe Guard:** `TvScrollableArea` tracks `_ownsController = widget.controller == null`, removes its listener in `dispose()` and `didUpdateWidget()`, and only calls `_internalController?.dispose()` when `_ownsController == true`.
- **Negative Hypothesis 3 (Scroll controls cluttering short screens or stealing Android TV D-Pad focus):** *What if a user on Android TV opens `DhuhaSection` (1 stepper) or presses `▼` in `IhtiyatSection` and focus jumps off the steppers onto a `▼` arrow button?*
  - **Safe Guard:** Short screens (`maxScrollExtent <= 1.0`) render zero arrow buttons (`isScrollable == false`), and visible arrow buttons are wrapped in `ExcludeFocus(excluding: true)` so D-Pad focus can never land on them.
- **Negative Hypothesis 4 (ScrollController attached to zero or multiple ScrollViews):** *What if a section wraps `IndexedStack` or swaps child trees during `BlocBuilder` loading states (`CircularProgressIndicator`)?*
  - **Safe Guard:** `TvScrollableArea` wraps the scrollable widget itself inside the loaded branch (never around an unattached `CircularProgressIndicator`), and all scroll actions check `controller.hasClients` before reading `position`.

---

## 2. Ubiquitous Language & Domain Glossary (`CONTEXT.md`)

All terminology strictly adheres to `[VERIFIED: CONTEXT.md]`:
- **DKM:** The mosque management board (*Dewan Kemakmuran Masjid*) that operates the signage via Setup Wizard and Settings. _Avoid_: mosque committee.
- **Ihtiyat:** Conservative prayer-time safety margin configured in `IhtiyatSection`. _Avoid_: time correction, offset (in prose).
- **Iqomah / Dhuha / Slideshow Announcement / Imam Schedule / Wisdom Quote / Midnight Standby / Running Text / Treasury:** Canonical feature names matching `CONTEXT.md` and `SettingsMenuPage._categories`. _Avoid_: Iqamah, Duha, carousel, imam board, quote rotation, night mode, ticker, cash widget.
- **Cursor Mode (Smart TV Browser):** Browser interaction mode where remote directional buttons move an on-screen virtual pointer and `OK/Enter` dispatches pointer clicks rather than keyboard `ArrowUp`/`ArrowDown` events. _Avoid_: mouse-only mode.
- **D-Pad Traversal:** Focus-based directional navigation driven by `ArrowUp`/`ArrowDown`/`ArrowLeft`/`ArrowRight` + `Select`/`Enter` on Android TV remotes and physical keyboards. _Avoid_: tab-only navigation.

---

## 3. Assumptions & Open Clarifications

*All Iteration 1 audit findings (`C1a`, `C1b`, `C2`, `M1`, `M2`, `M3`) have been resolved against codebase evidence and owner confirmation (`docs/audit/tv-cursor-scroll-ergonomics-spec-clarification.md`). Remaining verified runtime assumptions:*

> [!WARNING] [ASSUMPTION-001]: `maxWidth: 640.w` with `itemExtent: 64.h` and `maxLines: 1, overflow: TextOverflow.ellipsis` renders the verified longest city name in `assets/data/cities.json` (`'Kabupaten Penukal Abab Lematang Ilir'`, 36 chars) cleanly on 1 line at `1920×1080` and `1600×720`.  
> *Risk / Trade-off:* Under the `Ahem` test font (square glyphs) in `flutter_test`, text renders wider than Poppins; runtime Poppins width is `~486px` inside `~544.w` available width.  
> *Proposed Verification:* Verify in `location_step_picker_test.dart` that zero `RenderFlex` overflow occurs with `'Kabupaten Penukal Abab Lematang Ilir'` at both `1920×1080` and `1600×720`.

> [!WARNING] [ASSUMPTION-002]: On Web (`isWeb == true`), placing `TvScrollControlLayout.sideRail` (`60.w` width + `12.w` gap) inside right-hand Settings sections (`~1328.w` available width at `1920×1080`, `~1108.w` at `1600×720`) will not cause horizontal `RenderFlex` overflows in any of the 15 Settings sections.  
> *Risk / Trade-off:* A dense row in a section could overflow horizontally at `1600×720` when Web `sideRail` is active; Android TV APK (`isWeb == false`) is unaffected (`0.w` rail width).  
> *Proposed Verification:* Run widget render tests with `isWebOverride: true` at both `1920×1080` and `1600×720` for every wrapped section and assert `tester.takeException() == null`.

> [!WARNING] [ASSUMPTION-003]: Enabling `PointerDeviceKind.mouse` in `AppScrollBehavior.dragDevices` globally across Web and Desktop does not interfere with existing widget tests or single-click `InkWell`/`GestureDetector` taps.  
> *Risk / Trade-off:* Tests that simulate mouse drags on interactive cards might scroll instead of triggering pan gestures (none currently exist in `lib/presentation/`).  
> *Proposed Verification:* Run full `flutter test --reporter=expanded` (628+ tests) immediately after enabling `AppScrollBehavior`.

---

## 4. Setting Up Equations & Expressive Notation (Pólya, p. 134–141)

- **Type-Driven Layout & Scroll State Invariants:**
  - `enum TvScrollControlLayout { sideRail, footerBar }` makes invalid or ambiguous button placement unrepresentable at compile time.
  - Immutable `TvScrollMetricsState` value snapshot (`isScrollable`, `canScrollUp`, `canScrollDown`) ensures UI rebuilds occur **only** when boolean button visibility/enabled flags change—never on every pixel of scroll animation (preserving smooth 60fps scrolling on low-power Smart TV CPUs!).
  - Deterministic scroll math:
    - Adaptive step: $\Delta y = \text{clamp}(\text{viewportDimension} \times 0.65,\; 160.0,\; 480.0)$ (or explicit `scrollStep` if provided).
    - Target offset on Up: $y_{\text{up}} = \text{clamp}(y - \Delta y,\; 0.0,\; y_{\max})$.
    - Target offset on Down: $y_{\text{down}} = \text{clamp}(y + \Delta y,\; 0.0,\; y_{\max})$.
    - Initial picker jump for selected index $i \ge 0$ with fixed row height $h = \text{itemExtent}$:
      $$y_{\text{init}} = \text{clamp}\big(\max(0,\; i - 2) \times h,\; 0.0,\; y_{\max}\big)$$

### 4.1 Dart Interfaces & Widget Contracts

```dart
// lib/core/theme/app_scroll_behavior.dart
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
      };
}
```

```dart
// lib/presentation/widgets/tv_scrollable_area.dart
enum TvScrollControlLayout {
  /// Places ▲ / ▼ cursor controls in a dedicated right-hand vertical rail
  /// beside the scrollable viewport (for wide Settings sections).
  sideRail,

  /// Places ▲ / ▼ cursor controls in a dedicated horizontal bar below the
  /// scrollable viewport, optionally paired with a trailing action button
  /// (for narrow sidebars and picker dialogs).
  footerBar,
}

typedef TvScrollableBuilder =
    Widget Function(BuildContext context, ScrollController controller);

class TvScrollableArea extends StatefulWidget {
  final TvScrollableBuilder builder;
  final ScrollController? controller;
  final TvScrollControlLayout layout;
  final double? scrollStep;
  final Widget? trailingFooterWidget;
  final bool showScrollbar;
  final bool shrinkWrap;
  final bool? isWebOverride;

  const TvScrollableArea({
    super.key,
    required this.builder,
    this.controller,
    this.layout = TvScrollControlLayout.sideRail,
    this.scrollStep,
    this.trailingFooterWidget,
    this.showScrollbar = true,
    this.shrinkWrap = false,
    this.isWebOverride,
  });
}
```

### 4.2 Database Schema / Persistence Models & Migration Strategy
- **Schema Impact:** None. Zero database tables, columns, migrations, or local-storage keys are added or modified.

### 4.3 Error Contract & 5 UI States Matrix
- **Runtime Safety Contract:** Scroll helpers never throw `AssertionError` (`ScrollController not attached to any scroll views` or `Multiple scroll views attached`). Every read/write on `_effectiveController` is guarded by `mounted && _effectiveController.hasClients && _effectiveController.positions.length == 1`.
- **5 UI States Matrix:**
  - **Loading:** While provinces/cities or Settings Cubit are loading, existing `CircularProgressIndicator` renders unchanged; `TvScrollableArea` is mounted only around the scrollable body once loaded, or safely sees `isScrollable == false` and hides scroll arrows.
  - **Empty:** If a picker list is empty (`items.isEmpty`), `_buildDropdown` prevents opening the picker; if `_ImamPickerDialog` has 0 saved imams, only `'— Kosongkan —'` renders (`isScrollable == false`), hiding `▲`/`▼` while keeping `Batal` visible.
  - **Error:** Repository/image errors inside Settings sections render their existing error banner inside the scrollable column; `TvScrollableArea` ensures the error banner and recovery button remain scrollable if pushed below the fold.
  - **Partial (Long Scrollable / Dynamic Toggle):** When content overflows vertically (`maxScrollExtent > 1.0`), `Scrollbar` thumb is visible and `▲`/`▼` controls appear. At top (`pixels <= 0.5`), `▲` is visually dimmed (`alpha: 0.35`) and non-clickable; at bottom (`pixels >= maxScrollExtent - 0.5`), `▼` is dimmed and non-clickable. Toggling sections ON/OFF triggers `ScrollMetricsNotification` and immediately updates control visibility.
  - **Populated (Fits Within Viewport):** When `maxScrollExtent <= 1.0`, `▲`/`▼` controls collapse cleanly (`SizedBox.shrink()`) while preserving `trailingFooterWidget` (`Tutup`/`Batal`) if present. Accessibility: `▲`/`▼` expose `Semantics(button: true, enabled: canScroll, label: 'Gulir ke atas' / 'Gulir ke bawah')`, minimum `48×48` logical tap target, and `ExcludeFocus(excluding: true)` to protect D-Pad traversal.

### 4.4 Observability, Telemetry & SLIs
- Pure local presentation ergonomics; no network calls, analytics events, or logging PII are introduced. UI scroll animations run in `200ms` (`Curves.easeOutCubic`), keeping frame updates below `16.6ms` per frame by diffing only the 3-boolean `TvScrollMetricsState` before calling `setState`.

---

## 5. Clean Architecture Seams & Component Boundaries

> [!NOTE]
> **Architectural Pragmatism Check:** This feature lives exclusively within the **Core Theme** (`lib/core/theme/`) and **Presentation** (`lib/presentation/`) layers of an Enterprise Core Domain application. Domain (`lib/domain/`) and Data (`lib/data/`) layers remain 100% untouched (zero unnecessary abstraction overhead).

```text
Frameworks & Drivers / Composition Root (lib/main.dart)
   └── Registers AppScrollBehavior on MaterialApp
Core Theme (lib/core/theme/)
   ├── app_scroll_behavior.dart  ── PointerDeviceKind.mouse + touch drag devices
   └── islamic_theme.dart        ── ScrollbarThemeData (Islamic Glassmorphism)
Presentation Widgets (lib/presentation/widgets/)
   └── tv_scrollable_area.dart   ── Reusable Scrollbar + reactive ▲/▼ rail/footer
Presentation Pages (lib/presentation/pages/)
   ├── setup_wizard/steps/location_step.dart           ── _DropdownPickerDialog (footerBar + itemExtent + jump)
   ├── settings/settings_menu_page.dart                ── Sidebar 15-category list (footerBar)
   └── settings/sections/*.dart (all 15 sections)      ── sideRail (+ _ImamPickerDialog footerBar)
```

- **Domain Layer:** Untouched (`0` changes).
- **Use Case Layer:** Untouched (`0` changes).
- **Adapter Layer:** Untouched (`0` changes).
- **Presentation & Core Seam:** `TvScrollableArea` is a pure Flutter widget depending only on `material_ui`, `flutter_screenutil`, `IslamicColors`, and `IslamicTypography` — zero platform conditionals, zero `dart:io`, zero `lib/data/` imports.

---

## 6. Acceptance Criteria (Given-When-Then)

- **AC-001 (Pointer Drag ScrollBehavior — REQ-001):**
  *Given* the application is mounted with `MaterialApp` configured from `lib/main.dart`,
  *When* `MaterialApp.scrollBehavior` is inspected and a vertical `PointerDeviceKind.mouse` drag gesture is performed on a scrollable list,
  *Then* `dragDevices` includes `PointerDeviceKind.mouse`, `touch`, `stylus`, and `trackpad`, and the scrollable offset advances smoothly without throwing exceptions.

- **AC-002 (Adaptive & Platform-Gated Scroll Controls — REQ-002, CON-002):**
  *Given* a `TvScrollableArea` wrapping a scrollable child,
  *When* EITHER (a) content fits within the viewport (`maxScrollExtent <= 1.0`) even on Web (`isWebOverride: true`), OR (b) the app runs on Android TV (`isWebOverride: false`) even when `maxScrollExtent > 1.0`,
  *Then* neither `'Gulir ke atas'` (`▲`) nor `'Gulir ke bawah'` (`▼`) button is rendered (`0.w` rail width on `sideRail`), while `Scrollbar` and any `trailingFooterWidget` (`Tutup`/`Batal`) still render cleanly.

- **AC-003 (Web Clickable Scroll Progression & Boundary Disable — REQ-002, CON-002):**
  *Given* a `TvScrollableArea(isWebOverride: true)` wrapping a scrollable child whose content overflows the viewport (`maxScrollExtent > 1.0`) initially at `offset == 0.0`,
  *When* layout completes, `'Gulir ke atas'` is disabled and `'Gulir ke bawah'` is enabled;
  *When* the user taps `'Gulir ke bawah'`,
  *Then* the scroll offset increases by `clamp(viewportDimension * 0.65, 160.0, 480.0)` (clamped to `maxScrollExtent`), `'Gulir ke atas'` becomes enabled, and once `offset >= maxScrollExtent - 0.5`, `'Gulir ke bawah'` becomes disabled; tapping `'Gulir ke atas'` scrolls back toward `0.0`.

- **AC-004 (D-Pad Focus Non-Interference — CON-001):**
  *Given* a `TvScrollableArea` containing focusable `FocusableWidget` rows and visible `▲`/`▼` controls,
  *When* the user traverses focus using `LogicalKeyboardKey.arrowDown` / `arrowUp`,
  *Then* focus moves exclusively across the content `FocusableWidget` items (and optional focusable `trailingFooterWidget`) and NEVER lands on the `▲` or `▼` scroll helper buttons.

- **AC-005 (Location Picker Initial Jump, Highlight & Footer Controls — REQ-003):**
  *Given* `LocationStep` has province `'Jawa Barat'` and city `'Kota Bandung'` (an item beyond the first 7 visible rows) already selected,
  *When* the user taps the city dropdown to open `_DropdownPickerDialog`,
  *Then* the dialog automatically positions its `ScrollController` so `'Kota Bandung'` is immediately visible on screen with a highlighted border + check icon, displays `'Gulir ke atas'`, `'Gulir ke bawah'`, and `'Tutup'` in a non-overlapping footer bar, tapping `'Gulir ke atas'` scrolls to earlier cities (e.g. `'Kabupaten Bandung'`), and tapping `'Tutup'` closes the dialog without changing the selected city.

- **AC-006 (Settings Sidebar Full Cursor Reachability — REQ-004):**
  *Given* `SettingsMenuPage` is rendered at `1920×1080` with all 15 categories,
  *When* the user taps `'Gulir ke bawah'` in the sidebar footer controls until reaching the bottom,
  *Then* `'Mode Hemat Daya'`, `'Reset Data'`, and `'Tentang Aplikasi'` become visible and clickable without overlapping any sidebar text or the `'Tutup Pengaturan'` button.

- **AC-007 (Imam Schedule & Imam Picker Dialog Cursor Ergonomics — REQ-005):**
  *Given* `ImamScheduleSection` is enabled with a populated imam roster (10+ imams) and `_ImamPickerDialog` is opened with the 9th imam currently assigned,
  *When* the dialog finishes initial layout,
  *Then* the assigned imam is scrolled into view, `'Gulir ke atas'` / `'Gulir ke bawah'` and `'Batal'` appear in a non-overlapping footer bar, and the main `ImamScheduleSection` vertical content displays its non-overlapping `sideRail` controls when overflowing.

- **AC-008 (All Remaining 14 Settings Sections Coverage & `AboutSection` Symmetry — REQ-006, CON-005):**
  *Given* each of the remaining 14 Settings sections is rendered at `1920×1080`,
  *When* a section's content overflows vertically (including after toggling features ON such as Slideshow, Wisdom Quote, or Midnight Mode),
  *Then* `TvScrollableArea` displays non-overlapping `sideRail` `▲`/`▼` controls with zero `RenderFlex` overflow; specifically in `AboutSection`, both clicking `▼`/`▲` AND pressing keyboard `ArrowDown`/`ArrowUp` scroll the same `_scrollController`, and disposing `AboutSection` causes zero double-dispose exceptions.

- **AC-009 (Clean Architecture Purity & Quality Ratchets — CON-003, CON-004):**
  *Given* all implementation tasks are complete,
  *When* `dart analyze`, `flutter test --reporter=expanded`, `dart format --output=none --set-exit-if-changed <modified/created files>`, and `npx impeccable detect --json` are executed,
  *Then* `dart analyze` reports `0` errors and no regression above §8.3 floors (`<= 1` warning, `<= 4` infos), `web_architecture_purity_test.dart` and all 628+ tests pass with `0` skips (including `1600×720` and `1920×1080` viewports), modified/created files have `0` formatting diffs (repo total `<= 15`), and `impeccable detect` returns `[]` on all modified presentation files.

### 6.1 Value Sourcing & Positive Input Coverage Table

*Every value that the feature produces, computes, persists, or displays in `AC-001..N` MUST have an explicit named source (zero unstated derivations):*

| Required Output / Computed / Displayed Value | AC Ref | Named Source (`Input DTO` / `DB Column [file:line]` / `Derivation Formula` / `Config`) | Boundary / Edge Variation |
| :--- | :---: | :--- | :--- |
| `AppScrollBehavior.dragDevices` | `AC-001` | `Config constant set: {touch, mouse, stylus, invertedStylus, trackpad}` | Web desktop mouse, Smart TV virtual cursor, Android touch |
| `showCursorControls` | `AC-002`, `AC-003` | `Derived: (widget.isWebOverride ?? kIsWeb) && isScrollable` | Android TV (`false`) hides arrows; Web (`true`) shows only when `maxScrollExtent > 1.0` |
| `isScrollable` | `AC-002`, `AC-003` | `Derived: position.maxScrollExtent > 1.0` | `0.0` (short list / 6 cities DKI Jakarta), sub-pixel `0.5` float rounding, dynamic toggle `0 -> >0` |
| `canScrollUp` / `canScrollDown` | `AC-003`, `AC-006` | `Derived: pixels > 0.5` / `pixels < maxScrollExtent - 0.5` | Exact top `0.0`, exact bottom `maxScrollExtent`, overscroll clamping |
| `effectiveScrollStep` | `AC-003` | `Derived: widget.scrollStep ?? (viewportDimension * 0.65).clamp(160.0, 480.0)` | Very short dialog viewport (`~420px`), tall TV Settings viewport (`~850px`), explicit override |
| `initialPickerScrollOffset` | `AC-005`, `AC-007` | `Derived: ((selectedIndex - 2).clamp(0, maxIndex) * itemExtent).clamp(0.0, maxScrollExtent)` | `selectedItem == null` (`0.0`), `selectedIndex == 0` (`0.0`), `selectedIndex == length - 1` (clamped to `maxScrollExtent`) |
| `locationPickerDimensions` | `AC-005` | `Config constants: maxWidth = 640.w, maxHeight = 600.h, itemExtent = 64.h` | Longest city `'Kabupaten Penukal Abab Lematang Ilir'` (36 chars) at `1920×1080` & `1600×720` |
| `imamPickerItemExtent` | `AC-007` | `Config constant: 76.h` (verified `_ImamPickerItem` natural height `~68.h` `[VERIFIED: imam_schedule_section.dart:1372-1414]`) | 0 saved imams (1 `'— Kosongkan —'` row, `shrinkWrap: true`), 12+ imams |
| Semantic labels (`'Gulir ke atas'`, `'Gulir ke bawah'`, `'Tutup'`, `'Batal'`) | `AC-003`, `AC-005`, `AC-007` | `Localized Indonesian UI constants matching existing app language` | Screen reader / Semantics finder in widget tests |
| `SettingsMenuPage._categories` (15 items) | `AC-006` | `Existing constant list [VERIFIED: lib/presentation/pages/settings/settings_menu_page.dart:40-56]` | 15 items exceeding `1920×1080` & `1600×720` `TVSafeArea` height |

---

## 7. Testing Strategy & Dimensional Bounds

- **Testing Seam:** Widget tests (`WidgetTester`) against `AppScrollBehavior`, `TvScrollableArea`, `LocationStep` (`_DropdownPickerDialog`), `SettingsMenuPage`, `ImamScheduleSection` (`_ImamPickerDialog`), and Settings section batches at **both `1920×1080` and `1600×720`** (`devicePixelRatio: 1.0`) plus `test/analysis/web_architecture_purity_test.dart` and existing `about_section_test.dart` / `settings_menu_page_test.dart`.
- **Dimension Checks:**
  - All spacing, rail widths, button dimensions, and `itemExtent` use ScreenUtil (`.w`, `.h`, `.r`, `.sp`).
  - Minimum tap target $\ge 48 \times 48$ logical px verified geometrically via `tester.getSize(...)`.
  - Non-overlap verified geometrically (`contentRight <= railLeft`, `listBottom <= footerTop`).
- **Extreme Limiting Cases (Specialization):**
  - `items.length == 0` / `items.length == 1` / `items.length == 6` (non-scrollable) vs `items.length == 38` (deep scroll).
  - `selectedItem` at index `0`, index `1`, middle index, and last index `length - 1`.
  - Rapid repeated clicks on `▲`/`▼` while animation is in flight (clamped cleanly without exceeding `[0.0, maxScrollExtent]`).
  - Dynamic content height growth/shrink when toggling Slideshow / Wisdom Quote / Imam Schedule ON and OFF.
  - External `ScrollController` passed into `TvScrollableArea` (`AboutSection`): verify disposal does not throw `A ScrollController was used after being disposed`.

---

## 8. Architectural Decision Records (ADRs)

- Existing ADRs respected without conflict:
  - [ADR-0004: GitHub Pages CanvasKit Local Release](docs/adr/0004-github-pages-canvaskit-local-release.md) — pure Flutter presentation widgets require zero extra web assets or CDN fetches.
  - [ADR-0005: Bootstrap Tier & Memory Slideshow](docs/adr/0005-bootstrap-tier-and-memory-slideshow.md) — zero changes to bootstrap or persistence contracts.
- **New ADR Required?** No. Adding `AppScrollBehavior` and `TvScrollableArea` is a fully reversible presentation-layer enhancement with zero schema, wire-protocol, or cross-layer dependency changes.
