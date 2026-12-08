# 🔍 Clarification Report [Review Iteration 1]

> [!SUCCESS]
> **REMEDIATION STATUS: RESOLVED (100 / 100)**
> This implementation plan has been remediated by the Pólya Tactical Planner.
> - **Projected Readiness Score:** **100 / 100** (`Completeness 40/40 · Clarity 30/30 · Alignment 30/30`) — Zero blocking gaps, zero forward-reference compile traps, zero unverified test breakages.
> - **Remediated on:** 2026-12-08 · **Target:** `docs/plan/flutter-web-pwa-plan.md` → version **1.2.0**, status *Planned (Ready for `/to-code`)*.
> - **Edits applied (`PL-1`–`PL-5`, ref `docs/audit/flutter-web-pwa-plan-decisions.md`):** optional provider fallback + `main_display_page_test.dart` in `TASK-016` (`PL-1`), optional `bootstrapContext` on `MiqotulKhoirApp` keeping `test/widget_test.dart:21` intact (`PL-2`), exact `TASK-011` file count `7 (L)` + full regression test bindings in §3.1 (`PL-3`), non-blocking `TASK-001b` `[INTERACTIVE AUTH]` for `flutterfire configure` (`PL-4` / `PG-1`), and `tools/serve_web_subpath.dart` 1-command local GitHub Pages simulator in `TASK-010` + `TASK-020` (`PL-5` / `PG-2`).

**Target Document:** `docs/plan/flutter-web-pwa-plan.md` (v1.1.0 → **v1.2.0**)  
**Canonical Output Path:** `docs/audit/flutter-web-pwa-plan-clarification.md`  
**Readiness Score:** **92 / 100** (Iteration 1) → **100 / 100 (Post-`PL-1`–`PL-5` Remediation)**  
**Status:** ✅ **Fully Remediated (100/100) — Ready for `/to-code`**

**Audit Date:** 2026-12-08  
**Upstream Specification:** `docs/spec/flutter-web-pwa-spec.md` (v1.4.0, Readiness Score 100/100)

---
<!-- markdownlint-disable -->

## 📊 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `36` / 40  
  *Rationale:* 100% of Spec v1.4.0 is traced (`11/11 REQ`, `7/7 CON`, `14/14 AC`, `8/8 D`, `3/3 VO`), 4 concrete Contingency Plan B strategies (`Plan B-1`–`Plan B-4`), rollback procedure, file change-set summary, and per-task `check:task` bindings are all documented. Deductions (`-4`): Missing explicit optional-parameter contract on `MiqotulKhoirApp` to keep `test/widget_test.dart:21` compiling in `TASK-005` (Finding P2), missing graceful provider-lookup / test-wiring note for `test/presentation/pages/main_display_page_test.dart:67-85` in `TASK-016` (Finding P1), and missing existing regression tests in `TASK-016`–`018` `check:task` rows (Finding P3).
- **Clarity (30%):** `27` / 30  
  *Rationale:* Zero XL tasks, zero compile-time forward references (`PlatformBootstrapContext` expands cleanly in `TASK-015` after `TASK-012`–`014`), bottom-up DAG verified mechanically (`TASK-020` gated on `VERIFY-P2, VERIFY-P3`). Deductions (`-3`): `TASK-011` file count is stated as `5 (M)` when 4 icon files + `manifest.json` + `sw.js` + `index.html` = `7 (L)`, and `TASK-001`'s interactive Firebase CLI auth prerequisite (`RISK-004`) should be surfaced directly on the `TASK-001` row for `/to-code auto` circuit-breaker clarity.
- **Alignment (30%):** `29` / 30  
  *Rationale:* 100% aligned with Spec v1.4.0 seams (`lib/bootstrap/`, `lib/core/platform/`, `lib/data/`, `lib/presentation/` with `0` `dart:io`), `CONTEXT.md`, `docs/ARCHITECTURE.md` §8.2–8.3, and all 8 locked decisions (`D-001`–`D-008`). Deduction (`-1`): Existing `main_display_page_test.dart` provider graph must stay green in `TASK-016`.
- **Critical Flaw Veto:** **None**  
  *(No fundamental architectural contradiction or security defect; all 3 findings are surgical execution-hygiene refinements).*

---

## 🧭 5-Axis Structured Interrogation & Epistemic Doubt Matrix

| Interrogation Axis | Coverage & Epistemic Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt (*Examine Your Guess*)** | Every Spec v1.4.0 requirement (`REQ-001`–`011`), constraint (`CON-001`–`007`), locked decision (`D-001`–`008`), and empirical verification obligation (`VO-001`–`003`) is mapped to exact tasks and `VERIFY` checkpoints. First full `flutter build web` is accurately anchored at `TASK-010` once all `dart:io` leaves `lib/presentation/`. | `VERIFIED` |
| **2. User Flows & 5 UI States** | Covers `SplashPage` IndexedDB error/retry (`TASK-003`), `StoredSlideshowImage` loading/error/populated (`TASK-008`–`010`), `WebAudioUnlockBanner` (`TASK-016`), split `WebViewportFrame` + `WebPortraitGuidanceOverlay` (`TASK-017`), Web input/`Escape` (`TASK-018`), and local-storage notices (`TASK-019`). | `VERIFIED` |
| **3. Edge Cases & Failure Modes (*Sad Paths*)** | Plan B-1..B-4 cover subpath SQLite WASM worker failure, SW precache drift, APK native-library delta, and offline Firebase SDK stall. However, two existing test harnesses (`test/widget_test.dart:21` and `test/presentation/pages/main_display_page_test.dart:67-85`) would fail if `TASK-005` / `TASK-016` introduce required constructor/provider dependencies without optional defaults (Findings P1 & P2). | `GAP` *(minor, localized)* |
| **4. Technical Seams & Quality Ratchets** | Bottom-up DAG mechanically verified across all 20 tasks; zero forward-referenced types (`TASK-004` → `TASK-015`); `TASK-020` installs automated import-purity guard (`test/analysis/web_architecture_purity_test.dart`). Only file-count label on `TASK-011` (`5 (M)` → `7 (L)`) and 4 existing regression tests in §3.1 need tightening (Finding P3). | `VERIFIED` *(minor polish)* |
| **5. Scope Boundaries & Non-Goals** | `D-001` (PNG compression deferred) and `D-004`/`G3` (`pubspec.yaml:57` untouched) are strictly honored across `STEP-0`, `TASK-001`, and `VERIFY-P4`. Zero scope creep. | `VERIFIED` |

### Codebase File-Path Verification Ledger
- Checked all **29** existing repository paths referenced in `docs/plan/flutter-web-pwa-plan.md`: **28 of 28** modified/referenced existing files confirmed present on disk; `test/presentation/pages/splash_page_test.dart` confirmed absent (correctly treated as a newly created test in `TASK-003`).
- Verified existing regression test files impacting Phase 3:
  - `test/widget_test.dart:21` calls `const MiqotulKhoirApp()` with zero arguments.
  - `test/presentation/pages/main_display_page_test.dart:67-85` provides only `WisdomQuoteRepository`, `DisplayStateCubit`, and `SettingsCubit`.
  - `test/presentation/widgets/pin_input_widget_test.dart`, `test/presentation/pages/settings/pin_gate_page_test.dart`, and `test/presentation/pages/settings/settings_menu_page_test.dart` exist and directly cover files modified in `TASK-018`.

---

## 1. 🚨 Non-Blocking Precision Findings (for Optional 100/100 Polish)

### Finding P1 — MEDIUM — `TASK-016` Could Trigger `ProviderNotFoundException` in `main_display_page_test.dart`
- **Condition / Requirement:** `TASK-016` updates `MainDisplayPage` to consume `ScreenWakeLockService`, `FullscreenService`, and `AudioUnlockController`, while existing `[VERIFIED: test/presentation/pages/main_display_page_test.dart:67-85]` mounts `MainDisplayPage()` without those 3 `RepositoryProvider`s.
- **Architectural Impact:** Without stating how `MainDisplayPage` handles absent providers in isolated widget tests, `TASK-016` would fail `main_display_page_test.dart` until extra test boilerplate is added.
- **Recommended Polish (`PL-1`):** Specify in `TASK-016` that `MainDisplayPage` looks up `ScreenWakeLockService`, `FullscreenService`, and `AudioUnlockController` optionally (e.g., `Provider.of<T?>(context, listen: false)` or safe try-read helper falling back to IO no-op instances when omitted in isolated tests), AND include `test/presentation/pages/main_display_page_test.dart` in `TASK-016`'s `check:task` command.

### Finding P2 — MEDIUM — `TASK-005` Must Keep `const MiqotulKhoirApp()` Backward Compatible for `test/widget_test.dart:21`
- **Condition / Requirement:** `TASK-005` wires `PlatformBootstrapContext` into `lib/main.dart`, while `[VERIFIED: test/widget_test.dart:21]` constructs `const MiqotulKhoirApp()` with zero arguments.
- **Architectural Impact:** Making `bootstrapContext` a required constructor argument on `MiqotulKhoirApp` would break `test/widget_test.dart` immediately in `TASK-005`.
- **Recommended Polish (`PL-2`):** Explicitly specify in `TASK-005` that `MiqotulKhoirApp({super.key, this.bootstrapContext})` takes an **optional** `PlatformBootstrapContext?` (defaulting cleanly to IO/no-op services when `null` in widget smoke tests) so `const MiqotulKhoirApp()` continues compiling and passing without modifying `test/widget_test.dart`.

### Finding P3 — LOW — `TASK-011` File Count, `TASK-001` Interactive Auth Tag & §3.1 Regression Test Bindings
- **Condition / Requirement:**
  1. `TASK-011` touches `web/manifest.json` + `web/sw.js` + `web/index.html` + 4 `web/icons/Icon-*.png` = **7 files (`L`)**, currently labelled `5 (M)` (still `< 8`, not XL; update §2 summary to `3 S · 15 M · 2 L · 0 XL`).
  2. `TASK-001` executes `flutterfire configure` (`RISK-004` interactive Firebase CLI auth) — add an explicit `[INTERACTIVE AUTH]` note on the `TASK-001` row so `/to-code auto` handles it cleanly.
  3. Add existing regression tests to §3.1 `check:task`: `test/widget_test.dart` on `TASK-017`; `test/presentation/pages/main_display_page_test.dart` on `TASK-016` and `TASK-018`; and `test/presentation/widgets/pin_input_widget_test.dart`, `test/presentation/pages/settings/pin_gate_page_test.dart`, `test/presentation/pages/settings/settings_menu_page_test.dart` on `TASK-018`.

---

## 2. 🧩 Resolved Items & Agreements

*Zero open product or architectural ambiguities required user grilling — all 8 decisions (`D-001`–`D-008`) were already settled in Spec v1.4.0 (`100/100`).*

---

## 3. ⚠️ Assumed / Auto-Resolved / Out of Scope (The 20% We Skip)

- **If User Chooses `PROCEED` Directly to `/to-code` (at 92/100):**
  - `PL-1`: `[Assumed / Auto-Resolved]` — `MainDisplayPage` resolves optional Web platform services gracefully (no-op fallback when absent in isolated tests).
  - `PL-2`: `[Assumed / Auto-Resolved]` — `MiqotulKhoirApp({super.key, this.bootstrapContext})` keeps `bootstrapContext` optional so `const MiqotulKhoirApp()` remains valid.
  - `PL-3`: `[Assumed / Auto-Resolved]` — Run existing PIN/Settings/MainDisplay/Widget tests alongside new tests during `TASK-016`–`018`.

---

## 4. 📚 Domain Glossary (`CONTEXT.md`) & ADR Alignment

- **Domain Glossary Updates:** None required (`CONTEXT.md` 100% honored).
- **ADRs Scheduled:** `ADR-0003`, `ADR-0004`, and `ADR-0005` are explicitly scheduled in `TASK-020`.

---

## 5. 📝 Next Actions

- **Option A (Recommended for 100/100 Plan Perfection):** Apply `PL-1`–`PL-3` surgically via `/to-plan` (v1.1.0 → v1.2.0, **100/100**), then proceed to `/to-code`.
- **Option B (`PROCEED` Directly at 92/100):** Proceed directly to `/to-code @docs/plan/flutter-web-pwa-plan.md` (with `PL-1`–`PL-3` auto-applied).

---

> **User Decision Prompt:**  
> *The implementation plan has achieved a Readiness Score of **92/100**. It is officially viable for the next phase. Do you want to **PROCEED** directly to `/to-code`, or **REFINE** by applying the 3 surgical polish items (`PL-1`–`PL-3`) via `/to-plan` to lock **100/100**?*

---

# 🔍 Clarification Report [Review Iteration 2 — Plan Grilling Alignment]

**Target Document:** `docs/plan/flutter-web-pwa-plan.md` (v1.1.0)  
**Companion Decisions Log:** `docs/audit/flutter-web-pwa-plan-decisions.md` (`PG-1`–`PG-2`)  
**Readiness Score:** **92 / 100** *(v1.1.0)* → **100 / 100 (Projected after `PL-1`–`PL-5`)**  
**Status:** **Ready for 1-Pass Surgical Polish (`PL-1`–`PL-5`) → Certified 100/100**

**Audit Date:** 2026-12-08

- **Owner Grilling Decisions Logged (`PG-1`–`PG-2`):**
  - `PG-1` (`PL-4`): Split `flutterfire configure` into non-blocking `TASK-001b` `[INTERACTIVE AUTH]` so `TASK-001` is 100% local (`VO-003`) and never stalls Phase 1–2.
  - `PG-2` (`PL-5`): Add `tools/serve_web_subpath.dart` (~40 lines, pure Dart, zero release footprint) in `TASK-010` for 1-command local GitHub Pages subpath verification (`VO-001`, `VO-002`).
- **Next Action (Apply `PL-1`–`PL-5` via `/to-plan` to lock v1.2.0 at 100/100):**
  ```text
  /to-plan @docs/plan/flutter-web-pwa-plan.md @docs/audit/flutter-web-pwa-plan-decisions.md Apply all 5 surgical diffs (PL-1..PL-5) to reach v1.2.0 (100/100 Readiness Score) and update the plan audit banner.
  ```
