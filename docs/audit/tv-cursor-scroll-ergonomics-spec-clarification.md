# 🔍 Clarification Report [Review Iteration 1]

> [!SUCCESS]
> **REMEDIATION STATUS: RESOLVED**
> This specification has been remediated by Pólya Specification Architect (`docs/spec/tv-cursor-scroll-ergonomics-spec.md` → **v1.1.0 Revised**).
> - **Projected Readiness Score:** **100 / 100** (`Completeness 40/40 · Clarity 30/30 · Alignment 30/30`) — Critical Flaw Veto cleared.
> - **Resolved Items:** `C1a` (`_ImamPickerDialog` `itemExtent: 76.h`), `C1b` (`_DropdownPickerDialog` `maxWidth: 640.w`), `C2` (`TvScrollableArea` `shrinkWrap` / `FlexFit.loose` contract), `M1` (`1600×720` viewport coverage), `M2` (`PrimaryScrollController` isolation invariant for `IndexedStack`), `M3` (Agreed Option B: Web-only `▲`/`▼` via `isWebOverride ?? kIsWeb`), and `P1` (`CON-004` scoped `dart format` + `<= 15` repo baseline).

**Target Document:** `docs/spec/tv-cursor-scroll-ergonomics-spec.md` (v1.0.0 Draft → **v1.1.0 Revised**)  
**Canonical Output Path:** `docs/audit/tv-cursor-scroll-ergonomics-spec-clarification.md`  
**Readiness Score:** **77 / 100** (Iteration 1) → **100 / 100 (Post-Remediation)**  
**Status:** ✅ **Resolved — Ready for `/to-plan` & `/to-code`**

**Audit Date:** 2026-12-09

---
<!-- markdownlint-disable -->

## 📊 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `30` / 40  
  *Rationale:* Unknown, Data (`[VERIFIED: file:line]`), Conditions (`REQ-001`–`REQ-006`, `CON-001`–`CON-005`), all 5 UI States (`§4.3`), 4 negative invariant proofs (`§1.5`), 9 ACs (`AC-001`–`AC-009`), and Value Sourcing Table (`§6.1`) are well structured. Deductions (`-10`): missing `shrinkWrap` / `FlexFit` contract on `TvScrollableArea` for `Dialog` `MainAxisSize.min` vs bounded `Expanded` parents (Finding C2), missing `1600×720` small-landscape viewport bound already tested by `settings_menu_page_test.dart:202` (Finding M1), and missing explicit `PrimaryScrollController` isolation invariant for the 15 simultaneous sections inside `SettingsMenuPage`'s `IndexedStack` (Finding M2).
- **Clarity (30%):** `21` / 30  
  *Rationale:* Type-driven Dart contracts and scroll math formulas are crisp and testable. Deductions (`-9`): `REQ-005` specifies `itemExtent: 64.h` for `_ImamPickerDialog` while existing `_ImamPickerItem` (`imam_schedule_section.dart:1372-1414`) renders at `~68.h` (`fontSize: 30.sp` × `1.4` + `20.h` padding + `4.h` bottom margin + border) causing clipping/overflow (Finding C1a); verified longest city name in `assets/data/cities.json` (`'Kabupaten Penukal Abab Lematang Ilir'`, 36 chars) exceeds `~424.w` available single-line text width inside `520.w` (`ASSUMPTION-001`, Finding C1b); and platform visibility policy for cursor `▲`/`▼` buttons (Web-only vs Android TV + Web) is unstated (Finding M3).
- **Alignment (30%):** `26` / 30  
  *Rationale:* Vocabulary matches `CONTEXT.md` (`DKM`, `Ihtiyat`, `Iqomah`, `Dhuha`, `Slideshow Announcement`, `Imam Schedule`, `Wisdom Quote`, `Midnight Standby`, `Running Text`, `Treasury`) with zero `_Avoid_` drift, and Clean Architecture boundaries (`lib/core/theme/` + `lib/presentation/`, 0 `lib/domain/`/`lib/data/` impact) comply with `docs/ARCHITECTURE.md`. Deduction (`-4`): `CON-004` references `dart format --output=none --set-exit-if-changed lib test` without reconciling the existing 15-file unformatted baseline floor in `docs/ARCHITECTURE.md` §8.3.
- **Critical Flaw Veto:** **Triggered**  
  *(Finding C1a directly contradicts verified production row height in `imam_schedule_section.dart:1372-1414`, and Finding C2 omits the `shrinkWrap` / `FlexFit.loose` contract required to prevent `Dialog` layout distortion or unbounded `RenderFlex` errors. Score is capped below 80).*

---

## 🧭 5-Axis Structured Interrogation & Epistemic Doubt Matrix

| Interrogation Axis | Coverage & Epistemic Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt (*Examine Your Guess*)** | Root cause of Smart TV cursor-mode scroll blockage is accurately diagnosed and verified against `location_step.dart`, `settings_menu_page.dart`, and `main.dart`. However, whether `▲`/`▼` cursor buttons should render on Android TV APK as well as Web requires an explicit UX policy decision (Finding M3). | `GAP` |
| **2. User Flows & 5 UI States** | `Loading`, `Empty`, `Error`, `Partial`, and `Populated` states are explicitly specified in `§4.3`. However, short-list `Dialog` height behavior (`shrinkWrap: true` inside `Column(mainAxisSize: MainAxisSize.min)`) is unspecified in `TvScrollableArea`'s API contract (`§4.1`, Finding C2). | `GAP` |
| **3. Edge Cases & Failure Modes (*Sad Paths*)** | Empty list, off-bounds jump, external controller double-dispose, and D-Pad focus hijacking are covered. Missing: (a) `1600×720` HD-Ready TV viewport check (`settings_menu_page_test.dart:202`, Finding M1); (b) `PrimaryScrollController` multi-attachment guard inside `IndexedStack` (Finding M2); (c) verified 36-char longest city name overflow/clipping (Finding C1b). | `GAP` |
| **4. Technical Seams & Quality Ratchets** | Clean Architecture boundaries (`lib/core/theme/` + `lib/presentation/`) and `ExcludeFocus` D-Pad isolation are sound. Direct codebase contradiction found: `_ImamPickerItem` natural height is `~68.h`, conflicting with `REQ-005`'s `itemExtent: 64.h` (Finding C1a). | `GAP` |
| **5. Scope Boundaries & Non-Goals** | Non-Goals (`§1.1`) crisply exclude schema changes, repository/domain changes, and text search inside picker dialogs. | `VERIFIED` |

---

## 1. 🚨 Critical Findings & Blocking Gaps

- **Finding C1a (CRITICAL — Codebase Contradiction on `_ImamPickerItem` Height):**
  - **Condition / Requirement:** `REQ-005` & `§6.1` — *"upgrade `_ImamPickerDialog` ... with a `ScrollController`, `itemExtent: 64.h`"*
  - **The Flaw:** Direct inspection of `[VERIFIED: lib/presentation/pages/settings/sections/imam_schedule_section.dart:1372-1414]` shows `_ImamPickerItem` uses `fontSize: 30.sp` (`height: 1.4` → `42.h`) + `vertical: 10.h * 2` (`20.h`) + `bottom: 4.h` + `2px` border = **`~68.h`** natural height. Forcing `itemExtent: 64.h` will compress `_ImamPickerItem` below its rendered height and trigger bottom clipping or `RenderFlex` overflow.
  - **Architectural Impact:** Immediate layout exception or clipped imam names during `TASK-004`. **Fix:** Specify `itemExtent: 76.h` (or `72.h`) for `_ImamPickerDialog` (while `_DropdownPickerDialog` uses `64.h` or `72.h` consistently) and cite the verified height breakdown.

- **Finding C1b (HIGH — `[ASSUMPTION-001]` Falsified Against `assets/data/cities.json`):**
  - **Condition / Requirement:** `[ASSUMPTION-001]` & `REQ-003` — *"`itemExtent: 64.h` with `maxLines: 1, overflow: TextOverflow.ellipsis` fits all 34 Indonesian provinces and all 514 city/regency names cleanly within `520.w`"*
  - **The Flaw:** Codebase inspection of `assets/data/cities.json` verified the longest city name is **`Kabupaten Penukal Abab Lematang Ilir`** (36 chars, Sumatera Selatan), followed by `Kabupaten Bolaang Mongondow Selatan` (35 chars) and `Kabupaten Ogan Komering Ulu Selatan` (35 chars). At `24.sp` Poppins inside `520.w` (leaving `~424.w` text width after padding, icon, gap, and scrollbar), 36 characters require `~486px` and will truncate mid-word on single line.
  - **Architectural Impact:** Truncated regency names for Sumatera Selatan / Sulawesi Utara mosques. **Fix:** Widen `_DropdownPickerDialog` `maxWidth` from `520.w` to **`640.w`** (comfortably within `1728.w` TV safe width) so all 514 city names render cleanly on 1 line with `itemExtent: 64.h` without truncation.

- **Finding C2 (CRITICAL — Missing `shrinkWrap` / `FlexFit` Contract in `TvScrollableArea`):**
  - **Condition / Requirement:** `§4.1` `TvScrollableArea` constructor & `REQ-002` / `REQ-003` / `REQ-005`
  - **The Flaw:** `_DropdownPickerDialog` (`location_step.dart:463-482`) and `_ImamPickerDialog` (`imam_schedule_section.dart:1296-1312`) sit inside `Column(mainAxisSize: MainAxisSize.min)` + `Flexible(child: ListView(shrinkWrap: true))` so short lists hug content, whereas `SettingsMenuPage` sidebar (`settings_menu_page.dart:122`) uses tight `Expanded`. `TvScrollableArea` (`§4.1`) omits a `bool shrinkWrap` parameter and does not specify `MainAxisSize.min` + `Flexible(fit: FlexFit.loose)` vs `Expanded`, risking either giant empty dialogs on short lists or unbounded height errors.
  - **Architectural Impact:** Ambiguous layout contract between Dialog callers and Sidebar/Section callers. **Fix:** Add `final bool shrinkWrap;` (default `false`) to `TvScrollableArea`; when `layout == footerBar && shrinkWrap == true`, build `Column(mainAxisSize: MainAxisSize.min, children: [Flexible(fit: FlexFit.loose, ...), footer])`.

- **Finding M1 (MEDIUM — Missing `1600×720` Small-Landscape Viewport Constraint):**
  - **Condition / Requirement:** `§7 Testing Strategy & Dimensional Bounds`
  - **The Flaw:** Existing `test/presentation/pages/settings/settings_menu_page_test.dart:199-214` explicitly enforces zero layout overflow at **`1600×720`** (HD-Ready TV). Spec §7 only tests `1920×1080`.
  - **Architectural Impact:** `sideRail` or `footerBar` could regress the existing `1600×720` test suite. **Fix:** Add `1600×720` (`devicePixelRatio: 1.0`) to `CON-002` and `§7` alongside `1920×1080`.

- **Finding M2 (MEDIUM — Missing `PrimaryScrollController` Isolation Invariant for `IndexedStack`):**
  - **Condition / Requirement:** `REQ-006` & `CON-005`
  - **The Flaw:** `SettingsMenuPage` mounts all 15 sections simultaneously inside `IndexedStack` (`settings_menu_page.dart:221`). If any wrapped `ListView`/`SingleChildScrollView` forgets `controller: controller` or leaves `primary: true`, Flutter attaches multiple `ScrollPosition`s to `PrimaryScrollController` and throws an assertion error.
  - **Architectural Impact:** Runtime crash when opening Settings if a single section omits `controller:` binding. **Fix:** Document explicit invariant in `CON-005`: every scrollable built inside `TvScrollableArea.builder(context, controller)` MUST bind `controller: controller` (setting `primary: false` implicitly) and `Scrollbar` MUST bind the same `controller`.

- **Finding M3 (OPEN POLICY DECISION — Platform Visibility of `▲`/`▼` Cursor Buttons):**
  - **Condition / Requirement:** `REQ-002` & `CON-001`
  - **The Flaw:** Spec assumes `▲`/`▼` buttons appear on **both** Web and Android TV whenever `isScrollable == true`, without confirming whether Android TV APK should stay visually uncluttered (showing `▲`/`▼` only on Web) or show them across both platforms (benefiting Android TV air-mouse/touch users too).
  - **Architectural Impact:** Determines whether `TvScrollableArea` needs a `showCursorControls` / `kIsWeb` visibility gate and whether Android TV Settings keeps full panel width without `sideRail`.

---

## 2. 🧩 Resolved Items & Agreements (The "Grill Me" Log)

- **Item 1 (`Finding M3`):** Platform visibility policy for clickable `▲` / `▼` cursor scroll controls (`sideRail` & `footerBar`).
  - **Proposed Options:**
    - Option A: Cross-platform adaptive — show `▲` / `▼` on both Web and Android TV whenever `isScrollable == true` (wrapped in `ExcludeFocus`).
    - Option B: Web-only for `▲` / `▼` (`kIsWeb` with `@visibleForTesting bool? isWebOverride`), while `AppScrollBehavior` pointer-drag, interactive `Scrollbar`, picker auto-jump, widened `640.w` location picker, `76.h` imam picker `itemExtent`, `shrinkWrap`, and `Tutup`/`Batal` buttons apply across both Web and Android TV.
  - **Engineering Recommendation:** Option B — keeps Android TV APK layout untouched (`0.w` horizontal cost) while giving Smart TV Web browsers full cursor-mode ergonomics.
  - **Agreed Decision:** **Option B** (confirmed by user on 2026-12-09). `TvScrollableArea` MUST gate `▲` / `▼` controls on `widget.isWebOverride ?? kIsWeb` (in addition to `isScrollable == true`), while keeping `Scrollbar`, `trailingFooterWidget` (`Tutup`/`Batal`), `AppScrollBehavior`, and picker auto-jump active on both platforms.

---

## 3. ⚠️ Assumed / Auto-Resolved / Out of Scope (The 20% We Skip)

- **Scenario / Constraint:** Existing `AboutSection` D-Pad test (`test/presentation/pages/settings/sections/about_section_test.dart:206-265`) asserts exact `_scrollStep = 120.0` on `LogicalKeyboardKey.arrowDown`/`arrowUp` and reads `find.byType(SingleChildScrollView)`.
  - **Resolution:** `[Verified & Preserved]` — Passing `_scrollController` into `TvScrollableArea(controller: _scrollController, ...)` keeps `SingleChildScrollView` and `_scrollStep = 120.0` intact for keyboard events while cursor `▲`/`▼` buttons use `TvScrollableArea`'s adaptive step.

---

## 4. 📚 Domain Glossary (`CONTEXT.md`) & ADR Alignment

- **Domain Glossary Updates:** None required (`CONTEXT.md` terms already matched 100%).
- **ADRs Required:** None.

---

## 5. 📝 Next Actions

- Current Spec Readiness Score remains **77 / 100** (< 80, Critical Flaw Veto active until surgical edits are applied to `docs/spec/tv-cursor-scroll-ergonomics-spec.md`).
- **Required Remediation Checklist for `/to-spec`** (Projected Post-Remediation Score: **100 / 100**):
  1. **`C1a`:** Update `_ImamPickerDialog` `itemExtent` in `REQ-005` & `§6.1` from `64.h` to **`76.h`** (matching `_ImamPickerItem`'s verified `~68.h` rendered height).
  2. **`C1b`:** Update `_DropdownPickerDialog` `maxWidth` in `REQ-003` & `[ASSUMPTION-001]` from `520.w` to **`640.w`** so the verified longest city name (`Kabupaten Penukal Abab Lematang Ilir`, 36 chars) renders cleanly on 1 line with `itemExtent: 64.h`.
  3. **`C2`:** Add `final bool shrinkWrap;` (default `false`) to `TvScrollableArea` (`§4.1`, `REQ-002`) specifying `Column(mainAxisSize: MainAxisSize.min)` + `Flexible(fit: FlexFit.loose)` for dialog `footerBar` callers vs `Expanded` for bounded sidebars.
  4. **`M1`:** Add `1600×720` (`devicePixelRatio: 1.0`) small-landscape TV viewport bound to `CON-002` and `§7` alongside `1920×1080`.
  5. **`M2`:** Add explicit `PrimaryScrollController` isolation invariant to `CON-005` (every scrollable inside `TvScrollableArea.builder(context, controller)` MUST bind `controller: controller` across `SettingsMenuPage`'s `IndexedStack`).
  6. **`M3` (Agreed Option B):** Add `@visibleForTesting final bool? isWebOverride;` to `TvScrollableArea` (`§4.1`, `REQ-002`, `AC-002`, `AC-003`, `§6.1`) gating `▲` / `▼` cursor controls on `(widget.isWebOverride ?? kIsWeb) && isScrollable`, while keeping `Scrollbar`, `trailingFooterWidget` (`Tutup`/`Batal`), `AppScrollBehavior`, and picker auto-jump cross-platform.
  7. **`CON-004` (`P1`):** Align `dart format` gate with `docs/ARCHITECTURE.md` §8.3 (`0` unformatted on modified/created files + total repo `<= 15`).
