# 🔍 Clarification Report [Review Iteration 1]

> [!SUCCESS]
> **REMEDIATION STATUS: RESOLVED (ITERATIONS 1 & 2 COMPLETE)**
> This specification has been remediated by the Pólya Specification Architect.
> - **Projected Readiness Score:** **100 / 100** (`Completeness 40/40 · Clarity 30/30 · Alignment 30/30`) — Critical Flaw Veto cleared; zero open assumptions, zero ambiguities.
> - **Remediated on:** 2026-12-08 · **Target:** `docs/spec/flutter-web-pwa-spec.md` → version **1.4.0**, status *Revised*.
> - **Iteration 1 edits applied (`E1`–`E7`, v1.2.0 → v1.3.0):** `PlatformBootstrap` moved to `lib/bootstrap/` (`E1`), `StoredSlideshowImage` unified on `Image.memory` via domain port for 0 `dart:io` in `lib/presentation/` (`E2`), viewport split into outer `WebViewportFrame` + inner `WebPortraitGuidanceOverlay` (`E3`), PNG compression moved to Explicit Non-Goals (`E4` / `D-001`), Web Firebase Analytics enabled off critical path with `AC-014` (`E5` / `D-002`), 5 MB per-slot cap promoted to confirmed `CON-004` (`E6` / `D-003`), and factory signatures + measured-delta APK protocol `VO-003` + auto-resolved defaults closed (`E7` / `D-004`–`D-007`).
> - **Iteration 2 grilling edits applied (`R1`–`R3`, v1.3.0 → v1.4.0, ref `docs/audit/flutter-web-pwa-spec-decisions.md`):** silent background SW update policy with zero mid-prayer forced reload (`R1` / `G1` / `D-005`), Web `Escape` key separation on `MainDisplayPage`/`PinGatePage`/`SettingsMenuPage` (`R2` / `G2` / `D-008`), and deterministic policy leaving `pubspec.yaml:57` `sqflite_common_ffi` untouched with `<= 0` Web APK delta (`R3` / `G3` / `D-004`).

**Target Document:** `docs/spec/flutter-web-pwa-spec.md` (v1.2.0 → v1.3.0 → **v1.4.0 Revised**)  
**Canonical Output Path:** `docs/audit/flutter-web-pwa-spec-clarification.md`  
**Readiness Score:** **78 / 100** (Iteration 1) → **96 / 100** (Iteration 2) → **100 / 100 (Post-`R1`–`R3` Remediation)**  
**Status:** ✅ **Fully Remediated (100/100) — Ready for `/to-plan`**

**Audit Date:** 2026-12-07  
**Upstream Discovery:** `docs/discovery/flutter-web-pwa-discovery.md`

---
<!-- markdownlint-disable -->

## 📊 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `34` / 40  
  *Rationale:* Unknown, Data, Condition (`REQ-001`–`REQ-011`, `CON-001`–`CON-007`), all 5 UI States (`§4.3`), 5 negative invariant proofs (`§1.5`), 13 Acceptance Criteria (`AC-001`–`AC-013`), Value Sourcing Table (`§6.1`), Discovery Traceability Matrix (`§1.4`), and Local Release Runbook (`§4.5`) are thoroughly documented. Deductions (`-6`): `REQ-008` leaves the `MaterialApp` / `Directionality` / `MediaQuery` widget-tree nesting undefined (Finding C2), `slideshow_file_storage_service_factory.dart` lacks an explicit function signature in `§4.1` (Finding M2), and 3 owner-owned scope/policy assumptions (`[ASSUMPTION-001]`, `[ASSUMPTION-004]`, `[ASSUMPTION-005]`) remain unconfirmed (Finding M1).
- **Clarity (30%):** `23` / 30  
  *Rationale:* Contracts are strictly typed in Dart, numeric bounds (`5,242,880` bytes, `16/9`, `< 3s`, `< 500ms`) are measurable, and ACs are falsifiable. Deductions (`-7`): `CON-005` contradicts `§7` on whether `lib/presentation/` may contain a `dart:io` file (`stored_slideshow_image_io.dart`) (Finding C1b), `AC-012` APK-size parity does not reconcile the pre-existing `pubspec.yaml:57` drift against `EX-005` (Finding M2), and 5 `[ASSUMPTION-XXX]` + 2 `[CLARIFICATION-XXX]` tags remain unresolved.
- **Alignment (30%):** `21` / 30  
  *Rationale:* Domain vocabulary matches `CONTEXT.md` 100% with zero `_Avoid_` violations, `lib/domain/` stays pure Dart (`INV-001`), and Discovery traceability is complete. Deductions (`-9`): Placing `PlatformBootstrap` inside `lib/core/platform/` while importing `lib/domain/` (`ErrorReportingService`), `lib/data/` (`CrashlyticsErrorReporter`, `ConsoleErrorReporter`), Firebase, and SQLite directly violates `docs/ARCHITECTURE.md:215` (`lib/core/` allowed dependencies: Flutter only, zero `data`/`domain`/`presentation` imports) (Finding C1a).
- **Critical Flaw Veto:** **Triggered**  
  *(Finding C1a violates the canonical `lib/core/` boundary in `docs/ARCHITECTURE.md:215`, Finding C1b creates a self-contradictory import-purity gate between `CON-005` and `§7`, and Finding C2 specifies a widget nesting order outside `MaterialApp` that throws `No Directionality / MediaQuery widget found` at runtime. Score is `78 / 100` — below the 80-point gate).*

---

## 🧭 5-Axis Structured Interrogation & Epistemic Doubt Matrix

| Interrogation Axis | Coverage & Epistemic Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt (*Examine Your Guess*)** | Standalone Offline-First Web PWA on GitHub Pages (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) using `sqflite_common_ffi_web` + local build is technically sound and matches user intent. However, `[ASSUMPTION-001]` (Firebase Web disabled) and `[ASSUMPTION-005]` (11.55 MB PNG asset compression in-scope vs. deferred) still require explicit owner decisions. | `GAP` |
| **2. User Flows & 5 UI States** | `§4.3` specifies all 5 UI states (`Loading`, `Empty`, `Error`, `Partial`, `Populated`) across Web boot, Slideshow image load, Audio Unlock banner, and Viewport Guard. However, `REQ-008` places `WebViewportGuard` outside `ScreenUtilInit`/`MaterialApp` where `Directionality`, `Theme`, and `MediaQuery` do not yet exist for rendering the portrait banner (Finding C2). | `GAP` |
| **3. Edge Cases & Failure Modes (*Sad Paths*)** | `§1.5` and `§7` cover browser autoplay rejection, IndexedDB Private Mode failure, corrupt/oversized uploads (`5,242,881` bytes), subpath 404s, Wake Lock unavailability, tab-visibility clock recovery (`REQ-007`), and Web mouse/PIN input edge cases (`REQ-011`). | `VERIFIED` |
| **4. Technical Seams & Quality Ratchets** | **Two architectural defects found:** (a) `lib/core/platform/platform_bootstrap*` violates `docs/ARCHITECTURE.md:215` (`lib/core/` = Flutter only, no `data`/`domain` imports); (b) `CON-005` allows `stored_slideshow_image_io.dart` (`dart:io`) inside `lib/presentation/widgets/` while `§7` mandates `0` `dart:io` imports in `lib/presentation/`. Additionally, `pubspec.yaml:57` already has `sqflite_common_ffi` under `dependencies:` (drifting from `EX-005`). | `GAP` |
| **5. Scope Boundaries & Non-Goals** | Five explicit Non-Goals (no backend/cloud sync, no GitHub Actions CI, no multithreaded `--wasm`/Skwasm, no portrait redesign, no Android TV regression) are crisp and well-bounded. | `VERIFIED` |

---

## 1. 🚨 Critical Findings & Blocking Gaps

### Finding C1a — CRITICAL — `lib/core/platform/platform_bootstrap*` Violates `docs/ARCHITECTURE.md:215`
- **Condition / Requirement:** `§4.1 (#2)` & `§5`: *"Core Platform Seam (`lib/core/platform/`): `platform_bootstrap.dart` + `{stub,io,web}.dart` — isolates `Platform.*`, `sqflite_common_ffi` vs. `sqflite_common_ffi_web`, `SystemChrome`, `Firebase`, `Crashlytics`"* and `PlatformBootstrapContext` holds `ErrorReportingService` (`lib/domain/services/`).
- **The Flaw:** `docs/ARCHITECTURE.md:215` explicitly enforces that `lib/core/` is *"Shared UI primitives | Flutter only | No `data`/`domain`/`presentation` imports (verified)"*. Putting `PlatformBootstrap` in `lib/core/platform/` forces `lib/core/` to import `lib/domain/`, `lib/data/`, Firebase, and SQLite.
- **Architectural Impact:** Breaks the repository's verified layer-boundary invariant and would fail any `lib/core/` import-purity scan in Phase 4 (`/to-review`).
- **Recommended Fix (for `/to-spec` remediation):** Move `PlatformBootstrap` (`platform_bootstrap_{stub,io,web}.dart`) into **`lib/bootstrap/`** (Composition Root tier beside `lib/main.dart`, which is already sanctioned to wire `domain`, `data`, `core`, and `presentation` per `docs/ARCHITECTURE.md:133-134`), while keeping pure-Flutter/browser utilities (`ScreenWakeLockService`, `AudioUnlockController`) in `lib/core/platform/` (zero `data`/`domain`/`presentation` imports).

### Finding C1b — CRITICAL — `CON-005` vs. `§7` Contradiction on `dart:io` in `lib/presentation/`
- **Condition / Requirement:** `CON-005` (`L111`) permits conditional imports in `lib/presentation/widgets/stored_slideshow_image*` (where `stored_slideshow_image_io.dart` imports `dart:io` for `Image.file(File(...))`), while `§7` (`L677`) requires *"Import-purity check confirming ... `lib/presentation/` has `0` direct `dart:io` or `lib/data/` imports."*
- **The Flaw:** Both statements cannot be true simultaneously.
- **Architectural Impact:** Phase 3/4 automated import-purity check will fail against the spec's own implementation.
- **Recommended Fix (for `/to-spec` remediation):** Move the `ImageProvider` factory (`slideshow_image_provider_{stub,io,web}.dart`) out of `lib/presentation/` into `lib/data/services/` (or expose `Future<Uint8List?>` / `ImageProvider` via a composition-root-injected builder) OR explicitly document `stored_slideshow_image_io.dart` as the single conditional-import adapter exception in `§7`. Placing `Image.file` / `FileImage` resolution in `lib/data/` (injected as a `SlideshowImageProvider` / `WidgetBuilder` or `ImageProvider` resolver) keeps `lib/presentation/` at a true **0 `dart:io` imports**!

### Finding C2 — HIGH — `REQ-008` `WebViewportGuard` Nesting Outside `MaterialApp` Causes Missing `Directionality` / `MediaQuery` Crash
- **Condition / Requirement:** `REQ-008` (`L99`): *"On Web, wrap `ScreenUtilInit` from the outside with `WebViewportGuard` (`LayoutBuilder` + centered `AspectRatio(16/9)` + scoped `MediaQuery` override ...) ... On portrait viewports (`width < height`), render a non-blocking dismissible banner recommending landscape/fullscreen orientation."*
- **The Flaw:** In `lib/main.dart:145-221`, `ScreenUtilInit` wraps `MaterialApp`. Placing `WebViewportGuard` **outside** `ScreenUtilInit` means it sits **outside `MaterialApp`**:
  1. `MediaQuery.maybeOf(context)` is `null` outside `MaterialApp` unless constructed from `MediaQueryData.fromView(View.of(context))`.
  2. Rendering a dismissible Indonesian banner (`Text`, `Icon`, `GestureDetector`) outside `MaterialApp` throws `No Directionality widget found` (and lacks `IslamicTheme`).
- **Architectural Impact:** Implementing `REQ-008` verbatim causes an immediate startup crash on Web portrait viewports.
- **Recommended Fix (for `/to-spec` remediation):** Split cleanly into two layers:
  1. Outer `WebViewportFrame` (outside `ScreenUtilInit` / `MaterialApp`): uses `View.of(context)` + `MediaQueryData.fromView(view)` + `Directionality(textDirection: TextDirection.ltr)` + `LayoutBuilder` to compute the largest 16:9 box and inject `MediaQuery(data: baseData.copyWith(size: boxSize))` into `ScreenUtilInit` → `MaterialApp` (zero text rendered outside `MaterialApp`).
  2. Inner `WebPortraitGuidanceOverlay` (inside `MaterialApp.builder` where `Theme`, `Directionality`, and `Overlay` exist): inspects the raw window aspect ratio (`View.of(context).physicalSize`) and renders the dismissible portrait banner safely.

### Finding M1 — MEDIUM — Unconfirmed Owner Decisions (`[ASSUMPTION-001]`, `[ASSUMPTION-004]`, `[ASSUMPTION-005]`)
- **Condition / Requirement:** Three product/scope assumptions remain open in `§3`:
  - `[ASSUMPTION-005]`: Whether optimizing the 11.55 MB uncompressed PNGs (`assets/images/`) is included in this Web PWA milestone or deferred.
  - `[ASSUMPTION-001]`: Whether Firebase Analytics stays completely disabled on Web (v1) or gets configured via `flutterfire configure`.
  - `[ASSUMPTION-004]`: Confirmation of the 5 MB per-slot Slideshow Announcement upload cap on Web.
- **Architectural Impact:** Changes first-load download size (~6–8 MB vs. ~15–18 MB), Android APK headroom, Firebase setup work, and validation error thresholds.

### Finding M2 — MEDIUM — Pre-existing `pubspec.yaml:57` Drift (`EX-005`) & Unspecified Factory Signature
- **Condition / Requirement:** `CON-001` & `AC-012` require Android arm64 release APK size not to exceed the `EX-006` baseline (`43,240,139` bytes), yet `pubspec.yaml:57` currently already declares `sqflite_common_ffi: ^2.4.7` under `dependencies:` (contrary to `docs/ARCHITECTURE.md:297` `EX-005`). Also, `§5` lists `slideshow_file_storage_service_factory.dart` without specifying its Dart signature in `§4.1`.
- **Architectural Impact:** Without stating how `AC-012` handles the pre-existing `pubspec.yaml:57` placement (fix it back to `dev_dependencies:` vs. measure delta from current `HEAD`), the release gate in `/to-code` will be ambiguous.

---

## 2. 🧩 Resolved Items & Agreements (The "Grill Me" Log)

*Decisions made during Socratic interrogation with concrete A/B technical choices:*

- **Item 1 — `[ASSUMPTION-005]` PNG Asset Compression (`assets/images/`, 11.55 MB):**
  - **Proposed Options:**
    - Option A: Compress/convert `assets/images/` PNGs to WebP/optimized PNG inside this Web PWA milestone (drops first-load to ~6–8 MB and reclaims Android APK ratchet headroom).
    - Option B: Defer asset compression to a separate plan/session; keep this milestone focused strictly on Web & PWA functionality.
  - **Engineering Recommendation:** Option A (dual Web first-load + Android APK benefit).
  - **Agreed Decision:** **Option B (Owner Confirmed)** — Asset compression is explicitly moved to **Explicit Non-Goals (Out of Scope)** for this Web PWA milestone and deferred to a separate future plan/session. First-load budget in `CON-007` will reflect unoptimized assets (~15–18 MB initial download, instant offline reload thereafter).
- **Item 2 — `[ASSUMPTION-001]` Firebase on Web (`mqotulkhoir7`):**
  - **Proposed Options:**
    - Option A: Disable Firebase completely on Web (no `Firebase.initializeApp`, no Analytics, zero external JS SDK).
    - Option B: Enable Firebase Analytics on Web by registering a Web App in Firebase project `mqotulkhoir7` (via `flutterfire configure` → `DefaultFirebaseOptions.web`), logging `app_open` with `platform: 'web'` non-blocking/offline-safe; Crashlytics remains IO-only (unsupported on Web).
  - **Engineering Recommendation:** Option A (leaner v1 bundle, zero Firebase Console setup).
  - **Agreed Decision:** **Option B (Owner Confirmed)** — Enable Firebase Analytics on Web (`mqotulkhoir7`) strictly off the critical path: wrapped in non-blocking `try/catch` so 100% offline PWA boot NEVER fails or stalls when network is absent. Crashlytics remains IO-only behind `ErrorReportingService`. Requires adding `DefaultFirebaseOptions.web` in `lib/firebase_options.dart` (via `flutterfire configure` or Firebase Console Web config).
- **Item 3 — `[ASSUMPTION-004]` Web Slideshow Announcement Per-Slot Upload Size Ceiling:**
  - **Proposed Options:**
    - Option A: `5 MB` (`5,242,880` bytes) per slot (max `15 MB` across 3 slots).
    - Option B: `2 MB` per slot (max `6 MB` total).
    - Option C: `10 MB` per slot (max `30 MB` total).
  - **Engineering Recommendation:** Option A (`5 MB` per slot — accommodates Full HD mosque posters while protecting IndexedDB quota and browser RAM).
  - **Agreed Decision:** **Option A (Owner Confirmed)** — Lock hard per-slot ceiling at `5 MB` (`5,242,880` bytes) on Web, rejecting `> 5,242,880` bytes with typed `SlideshowStorageException(fileTooLarge)`.

---

## 3. ⚠️ Assumed / Auto-Resolved / Out of Scope (The 20% We Skip)

*Edge cases and secondary details resolved automatically to maintain forward momentum:*

- **`[CLARIFICATION-001]` — `AboutSection` Version Copy on Web:**
  - **Resolution:** `[Assumed / Auto-Resolved]` — Keep identical `AppVersion.displayName` (`pubspec.yaml` version) across Android TV and Web to preserve 100% parity with `test/analysis/app_version_consistency_test.dart`.
- **`[CLARIFICATION-002]` — `GlassmorphismCard.useBlur` Default on Web:**
  - **Resolution:** `[Assumed / Auto-Resolved]` — Keep `useBlur: true` default on Web for visual parity with Android TV; existing `useBlur` toggle remains available if performance profiling on target devices warrants adjustment later.
- **`[ASSUMPTION-003]` — Flutter `3.47.6` Custom Subpath-Safe Service Worker (`web/sw.js`):**
  - **Resolution:** `[Assumed / Auto-Resolved]` — Build with `--pwa-strategy=none` and precache explicit `build/web/` paths via custom `web/sw.js`; mechanically verified in Spike #2 before release.
- **Pre-existing `pubspec.yaml:57` (`sqflite_common_ffi`) vs. `EX-005` Reconciliation (`[ASSUMPTION-002]` / Finding M2):**
  - **Resolution:** `[Assumed / Auto-Resolved]` — Audit `pubspec.yaml:57` at the start of Phase 3; measure Android arm64 APK size before and after adding `sqflite_common_ffi_web` to guarantee **zero net APK size regression** attributable to Web dependencies (and restore `sqflite_common_ffi` to `dev_dependencies:` if safe, or document measured baseline clearly).

---

## 4. 📚 Domain Glossary (`CONTEXT.md`) & ADR Alignment

- **Domain Glossary Updates:** None required (`CONTEXT.md`'s 20 canonical terms are already 100% consistent with `docs/spec/flutter-web-pwa-spec.md`).
- **ADRs Required:** `ADR-0003` (`sqflite_common_ffi_web` + schema v12 `slideshow_image_blobs`) and `ADR-0004` (CanvasKit JS + local build to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`) remain valid candidates for formalization in `docs/adr/`.

---

## 5. 📝 Next Actions & Concrete Remediation Checklist (for `/to-spec`)

Because the current un-remediated spec (`v1.2.0`) carries a Readiness Score of **78 / 100 (< 80, Critical Flaw Veto Triggered)**, invoke `/to-spec` to apply these **7 surgical remediations (`E1`–`E7`)**:

| ID | Target Finding / Decision | Exact Surgical Remediation Required in `docs/spec/flutter-web-pwa-spec.md` |
| :-: | :--- | :--- |
| **E1** | Finding C1a (`lib/core/` violation) | Move `PlatformBootstrap` (`platform_bootstrap_{stub,io,web}.dart`) from `lib/core/platform/` to **`lib/bootstrap/`** (Composition Root tier beside `lib/main.dart`). Keep only pure-Flutter/browser utilities (`ScreenWakeLockService`, `AudioUnlockController`, zero `domain`/`data` imports) in `lib/core/platform/`. |
| **E2** | Finding C1b (`CON-005` vs. `§7` contradiction) | Move IO/Web image provider resolution (`slideshow_image_provider_{stub,io,web}.dart`) into **`lib/data/services/`** (exposed via composition-root-injected port/builder or `SlideshowFileStorageService` + `Image.memory` / IO `FileImage` adapter) so `lib/presentation/` has a true **0 `dart:io` imports**, aligning `CON-005` and `§7`. |
| **E3** | Finding C2 (`REQ-008` `MaterialApp` crash) | Split `WebViewportGuard` into (1) outer `WebViewportFrame` (outside `ScreenUtilInit` / `MaterialApp`, using `MediaQueryData.fromView(View.of(context))` + `Directionality`, zero UI text) and (2) inner `WebPortraitGuidanceOverlay` (inside `MaterialApp.builder` where `Theme` and `Directionality` exist). |
| **E4** | Owner Decision #1 (`[ASSUMPTION-005]` → Option B) | Move PNG asset compression (`assets/images/`, 11.55 MB) into **§1.1 Explicit Non-Goals (Deferred to separate plan/session)** and update `CON-007` to reflect unoptimized first-load weight (~15–18 MB) with instant offline reload thereafter; close `[ASSUMPTION-005]`. |
| **E5** | Owner Decision #2 (`[ASSUMPTION-001]` → Option B) | Update `REQ-001`, `CON-007`, `§4.1`, `§4.4`, `AC-001`, and `AC-003` so Web initializes **Firebase Analytics** (`mqotulkhoir7`) via `DefaultFirebaseOptions.web` (`flutterfire configure`) wrapped in non-blocking offline-safe `try/catch`, logging `app_open` (`platform: 'web'`); Crashlytics remains IO-only; close `[ASSUMPTION-001]`. |
| **E6** | Owner Decision #3 (`[ASSUMPTION-004]` → Option A) | Promote the `5 MB` (`5,242,880` bytes) per-slot Web Slideshow upload ceiling from provisional assumption to confirmed constraint in `CON-004`; close `[ASSUMPTION-004]`. |
| **E7** | Finding M2 (Factory signature + `EX-005` baseline) | Add explicit Dart signature `SlideshowFileStorageService createSlideshowFileStorageService(DatabaseHelper dbHelper)` to `§4.1`, close `[CLARIFICATION-001]` & `[CLARIFICATION-002]` with auto-resolved defaults, and clarify `AC-012` Android APK size measurement against current `HEAD` + `pubspec.yaml:57` (`EX-005`) audit. |

- **Expected Post-Remediation Readiness Score:** **96 / 100** (Critical Flaw Veto cleared, all 3 owner decisions locked, zero layer violations).

---

# 🔍 Clarification Report [Review Iteration 2]

**Target Document:** `docs/spec/flutter-web-pwa-spec.md` (v1.3.0 Revised)  
**Canonical Output Path:** `docs/audit/flutter-web-pwa-spec-clarification.md`  
**Decision Companion Log:** `docs/audit/flutter-web-pwa-spec-decisions.md`  
**Readiness Score:** **96 / 100** *(v1.3.0 verified)* → **100 / 100 (Projected after `R1`–`R3`)**  
**Status:** **Ready to Proceed (Score >= 80 — Critical Flaw Veto Cleared)**

**Audit Date:** 2026-12-08

---

## 📊 Iteration 2 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `39` / 40  
  *Rationale:* All 7 Iteration 1 remediations (`E1`–`E7`) are verified applied in v1.3.0; all 11 REQs, 7 CONs, 14 ACs, 7 resolved decisions (`D-001`–`D-007`), and 3 empirical verification obligations (`VO-001`–`VO-003`) are cleanly wired. Remaining `-1`: Service Worker update activation policy (`G1`) and Web `Escape` key behavior (`G2`) were newly surfaced during `/to-grill-me` and are queued as `R1`–`R2`.
- **Clarity (30%):** `28` / 30  
  *Rationale:* Zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags; zero stale symbol references; factory signatures (`§4.1 #6`) and test re-targeting rules (`§4.1 #4`) are explicit. Remaining `-2`: `D-004` still carries a conditional phrase (*"performed only if safe"*) now deterministically settled by `G3` (`R3`), and `G1`/`G2` behavioral contracts await surgical insertion (`R1`–`R2`).
- **Alignment (30%):** `29` / 30  
  *Rationale:* `lib/bootstrap/` cleanly restores `lib/core/` purity (`docs/ARCHITECTURE.md:215`), `lib/presentation/` is verified at `0` `dart:io` and `0` conditional imports, and `CONTEXT.md` compliance is 100%. Remaining `-1`: `CON-001` / `D-004` note regarding `pubspec.yaml:57` vs. `EX-005` will be 100% aligned once `R3` locks Option B.
- **Critical Flaw Veto:** **None**  
  *(All Iteration 1 critical findings C1a, C1b, and C2 are fully closed).*

---

## 🧭 Iteration 2 — 5-Axis Verification Summary

| Interrogation Axis | Iteration 2 Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt** | All 3 owner product decisions (`D-001`–`D-003`) + 3 grilling decisions (`G1`–`G3`) are explicitly locked with zero contradictions. | `VERIFIED` |
| **2. User Flows & 5 UI States** | Split `WebViewportFrame` + `WebPortraitGuidanceOverlay` (`E3`) resolves the `MaterialApp`/`Directionality` crash; `G2` closes Web `Escape` key collision on Fullscreen & Settings. | `VERIFIED` *(pending `R2`)* |
| **3. Edge Cases & Failure Modes** | `AC-014` covers offline Web Firebase Analytics timeout (`5s`); `G1` locks zero mid-prayer SW auto-reload. | `VERIFIED` *(pending `R1`)* |
| **4. Technical Seams & Quality Ratchets** | `lib/bootstrap/`, `lib/core/platform/`, `lib/data/services/`, and `StoredSlideshowImage` obey every Clean Architecture rule; `G3` removes `pubspec.yaml:57` ambiguity. | `VERIFIED` *(pending `R3`)* |
| **5. Scope Boundaries & Non-Goals** | PNG compression (`D-001`) and `EX-005` restructuring (`G3`) are cleanly fenced out of scope. | `VERIFIED` *(pending `R3`)* |

---

## 📝 Iteration 2 Next Actions

> **User Decision Prompt:**  
> *The document has achieved a Readiness Score of **96/100** (and will reach **100/100** once the 3 surgical grilling diffs `R1`–`R3` from `docs/audit/flutter-web-pwa-spec-decisions.md` are applied). Do you want to apply `R1`–`R3` via `/to-spec` first to lock **100/100**, or **PROCEED** directly to `/to-plan`?*

- **Recommended (Lock 100/100 in 1 fast surgical pass):**
  ```text
  /to-spec @docs/spec/flutter-web-pwa-spec.md @docs/audit/flutter-web-pwa-spec-decisions.md Apply the 3 surgical diffs (R1-R3) to reach v1.4.0 (100/100 Readiness Score) and update the audit banner.
  ```
- **Or Proceed Directly to Planning:**
  ```text
  /to-plan @docs/spec/flutter-web-pwa-spec.md
  ```
