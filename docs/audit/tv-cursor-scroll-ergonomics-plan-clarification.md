# 🔍 Clarification Report [Review Iteration 1]

> [!SUCCESS]
> **REMEDIATION STATUS: RESOLVED**
> This implementation plan has been remediated by Pólya Tactical Planner (`docs/plan/tv-cursor-scroll-ergonomics-plan.md` → **v1.1.0 Planned**).
> - **Projected Readiness Score:** **100 / 100** (`Completeness 40/40 · Clarity 30/30 · Alignment 30/30`) — Critical Flaw Veto cleared.
> - **Resolved Items:** `TASK-002` (`shrinkWrap`, Option B `isWebOverride ?? kIsWeb`, `maxWidth: 640.w`), `TASK-004` (`_ImamPickerDialog` `itemExtent: 76.h`), `TASK-003..008` (`1600×720` + `1920×1080` coverage, explicit `controller: controller` `IndexedStack` binding, `about_section_test.dart` `_scrollStep = 120.0` preservation), `TASK-009` (Android TV `isWebOverride: false` hide test), and `VERIFY-P4` (scoped `dart format` + `<= 15` repo floor per `docs/ARCHITECTURE.md` §8.3).

**Target Document:** `docs/plan/tv-cursor-scroll-ergonomics-plan.md` (v1.0.0 → **v1.1.0 Planned**)  
**Canonical Output Path:** `docs/audit/tv-cursor-scroll-ergonomics-plan-clarification.md`  
**Readiness Score:** **78 / 100** (Iteration 1) → **100 / 100 (Post-Remediation)**  
**Status:** ✅ **Resolved — Ready for `/to-code`**

**Audit Date:** 2026-12-09  
**Upstream Spec:** `docs/spec/tv-cursor-scroll-ergonomics-spec.md` (`docs/audit/tv-cursor-scroll-ergonomics-spec-clarification.md` — 77/100)

---
<!-- markdownlint-disable -->

## 📊 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `31` / 40  
  *Rationale:* Vertical slicing (4 phases, `TASK-001`–`TASK-009`, zero XL tasks), `VERIFY`/`APPROVAL` gates, Contingency Plan B, Symmetry checks, Assumption extraction, and Rollback strategy are complete. Deductions (`-9`): `TASK-002` omits `shrinkWrap` contract for dialog `TvScrollableArea` usage (inherited Spec Finding C2); `TASK-003..008` omit `1600×720` viewport regression verification (Spec Finding M1); `TASK-008` omits verifying existing `test/presentation/pages/settings/sections/about_section_test.dart` (`VERIFY-P3` runs `settings/`, which covers it, but task description should explicitly cite preserving `about_section_test.dart` D-Pad `120.0` invariant).
- **Clarity (30%):** `22` / 30  
  *Rationale:* Task descriptions, file counts (all Size S–M), `Dep` DAG, and `Ref ID`/`AC Ref` links are crisp and deterministic. Deductions (`-8`): `TASK-004` prescribes `itemExtent: 64.h` for `_ImamPickerDialog` which directly conflicts with `_ImamPickerItem`'s verified `~68.h` rendered height (`imam_schedule_section.dart:1372-1414`, Spec Finding C1a); `TASK-002` specifies `maxWidth: 520.w` without widening for the verified 36-char longest city name (`Kabupaten Penukal Abab Lematang Ilir`, Spec Finding C1b); and `VERIFY-P4` invokes unscoped `dart format --output=none --set-exit-if-changed lib test` without noting the 15-file legacy unformatted ratchet in `docs/ARCHITECTURE.md` §8.3 (Finding P1).
- **Alignment (30%):** `25` / 30  
  *Rationale:* Strict vertical slicing, 100% `Ref ID`/`AC Ref` traceability to Spec, zero horizontal layer-only phases, and Clean Architecture boundaries respected. Deductions (`-5`): upstream Spec Findings `C1a`, `C1b`, `C2`, and `M3` (platform visibility policy for `▲`/`▼`) must be synchronized into `TASK-002` and `TASK-004` before coding begins.
- **Critical Flaw Veto:** **Triggered**  
  *(Inherited Spec blockers `C1a` in `TASK-004` and `C2` in `TASK-002` would fail during Phase 1/2 execution if left unremediated. Score is capped below 80).*

---

## 🧭 5-Axis Structured Interrogation & Epistemic Doubt Matrix

| Interrogation Axis | Coverage & Epistemic Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt (*Examine Your Guess*)** | Phased rollout (Location Picker tracer bullet → Settings Sidebar & Imam Picker → 4 sized Settings section batches → Boundary hardening) is pragmatic and user-value-first. Platform visibility policy (Web-only vs Cross-platform `▲`/`▼`) pending owner confirmation (`Spec Finding M3`). | `GAP` |
| **2. User Flows & 5 UI States** | Covers Setup Wizard pickers, Settings sidebar, Imam picker, and all 15 Settings sections. `TASK-002` must explicitly include `shrinkWrap: true` dialog layout behavior (`Spec Finding C2`). | `GAP` |
| **3. Edge Cases & Failure Modes (*Sad Paths*)** | `TASK-009` covers longest city name, short lists, rapid clicks, and D-Pad isolation; Contingency Plan B handles narrow sections and long names. Missing: `1600×720` viewport check in `TASK-003..008` and explicit `PrimaryScrollController` binding check across `IndexedStack`. | `GAP` |
| **4. Technical Seams & Quality Ratchets** | `TASK-004` contains direct height mismatch (`itemExtent: 64.h` vs `_ImamPickerItem` `~68.h`), and `VERIFY-P4` uses unscoped `dart format --output=none --set-exit-if-changed lib test` which may report pre-existing legacy files per `docs/ARCHITECTURE.md` §8.3 (`<= 15` ratchet floor). | `GAP` |
| **5. Scope Boundaries & Non-Goals** | All tasks stay strictly in Size S–M (2–5 files) with zero XL bloat and zero domain/data leakage. | `VERIFIED` |

---

## 1. 🚨 Critical Findings & Blocking Gaps

- **Finding P1 (MEDIUM — `VERIFY-P4` `dart format` Baseline Ratchet Drift):**
  - **Condition / Requirement:** `VERIFY-P4` — *"Run ... `dart format --output=none --set-exit-if-changed lib test`"*
  - **The Flaw:** Per `[VERIFIED: docs/ARCHITECTURE.md:289]`, the repository's existing formatting ratchet floor is `<= 15` unformatted legacy files across `lib test`. Running `--set-exit-if-changed` across ALL of `lib test` will exit non-zero on untouched legacy files, potentially tripping an unnecessary failure gate unless `VERIFY-P4` distinguishes: (a) `0` unformatted files among all modified/created files (`dart format --output=none --set-exit-if-changed <modified files>`), AND (b) total repo unformatted count `<= 15` (non-regressing).
  - **Architectural Impact:** Prevents false-negative gate failures during `/to-code` without touching unrelated legacy files.

- **Inherited Blockers from Upstream Spec (`docs/audit/tv-cursor-scroll-ergonomics-spec-clarification.md`):**
  - **Finding C1a (`TASK-004`):** Change `_ImamPickerDialog` `itemExtent` from `64.h` to `76.h` (matching `_ImamPickerItem`'s verified `~68.h` rendered height + safe margin).
  - **Finding C1b (`TASK-002`):** Widen `_DropdownPickerDialog` `maxWidth` from `520.w` to `640.w` so `'Kabupaten Penukal Abab Lematang Ilir'` (36 chars) renders cleanly on 1 line with `itemExtent: 64.h`.
  - **Finding C2 (`TASK-002`):** Add `bool shrinkWrap = false` to `TvScrollableArea` (`MainAxisSize.min` + `Flexible(fit: FlexFit.loose)` when `layout == footerBar && shrinkWrap == true`).
  - **Finding M1 (`TASK-003..009`):** Include `1600×720` viewport overflow check alongside `1920×1080`.
  - **Finding M2 (`TASK-005..008`):** Explicitly mandate `controller: controller` binding on every wrapped `ListView`/`SingleChildScrollView` inside `SettingsMenuPage`'s `IndexedStack`.
  - **Finding M3 (`TASK-002`):** Sync platform visibility choice (Cross-platform vs Web-only `▲`/`▼` controls) once user decides.

---

## 2. 🧩 Resolved Items & Agreements (The "Grill Me" Log)

- **Item 1 (`Finding M3`):** Platform visibility policy for clickable `▲` / `▼` cursor scroll controls.
  - **Agreed Decision:** **Option B** (confirmed by user on 2026-12-09) — `▲` / `▼` controls are gated on `(widget.isWebOverride ?? kIsWeb) && isScrollable` in `TvScrollableArea` (`TASK-002`), preserving zero horizontal layout cost on Android TV APK while keeping `AppScrollBehavior`, `Scrollbar`, picker auto-jump, `640.w` location picker, `76.h` imam picker `itemExtent`, `shrinkWrap`, and `Tutup`/`Batal` buttons active on both platforms.

---

## 3. ⚠️ Assumed / Auto-Resolved / Out of Scope (The 20% We Skip)

- **Scenario / Constraint:** `TASK-001` file count is listed as `4 (M)` (`app_scroll_behavior.dart`, `islamic_theme.dart`, `main.dart`, `app_scroll_behavior_test.dart`).
  - **Resolution:** `[Assumed / Auto-Resolved]` — Size M (4 files) complies with the 3–5 file sizing band and cleanly keeps the theme/behavior foundation atomic.

---

## 4. 📚 Domain Glossary (`CONTEXT.md`) & ADR Alignment

- **Domain Glossary Updates:** None required.
- **ADRs Required:** None.

---

## 5. 📝 Next Actions

- Current Plan Readiness Score remains **78 / 100** (< 80, Critical Flaw Veto active until surgical remediation aligns `docs/plan/tv-cursor-scroll-ergonomics-plan.md` with the remediated Spec).
- **Required Remediation Checklist for `/to-plan`** (Projected Post-Remediation Score: **100 / 100**):
  1. **`TASK-002` (`C1b`, `C2`, `M3`):** Add `shrinkWrap` (`MainAxisSize.min` + `Flexible(fit: FlexFit.loose)`), `@visibleForTesting bool? isWebOverride` gating `▲`/`▼` on Web only (Option B), and widen `_DropdownPickerDialog` to `maxWidth: 640.w` + `itemExtent: 64.h`.
  2. **`TASK-004` (`C1a`):** Change `_ImamPickerDialog` `itemExtent` from `64.h` to **`76.h`**.
  3. **`TASK-003`..`TASK-008` (`M1`, `M2`):** Add `1600×720` viewport zero-overflow checks alongside `1920×1080`, explicitly enforce `controller: controller` binding across all 15 `IndexedStack` sections, and note preserving `about_section_test.dart`'s `_scrollStep = 120.0` D-Pad invariant in `TASK-008`.
  4. **`TASK-009` (`M3`):** Add explicit test verifying Android TV (`isWebOverride: false`) hides `▲`/`▼` rail/footer buttons while retaining `Scrollbar` and `Tutup`/`Batal`.
  5. **`VERIFY-P4` (`P1`):** Scope `dart format --output=none --set-exit-if-changed` to modified/created files (`0` unformatted) plus non-regressing repo baseline (`<= 15`, `docs/ARCHITECTURE.md` §8.3).
