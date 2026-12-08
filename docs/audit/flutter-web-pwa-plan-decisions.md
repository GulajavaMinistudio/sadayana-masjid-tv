# 🥊 Pólya Grilling Alignment Log: Flutter Web PWA Implementation Plan

**Document Type:** Socratic Sparring Decisions Log (`/to-grill-me` — Lens 4: Plan Execution)  
**Session Focus:** Phase 2 Implementation Plan — `docs/plan/flutter-web-pwa-plan.md` (v1.1.0)  
**Date:** 2026-12-08  
**Upstream Audit:** `docs/audit/flutter-web-pwa-plan-clarification.md`

---
<!-- markdownlint-disable -->

## Key Plan Execution Decisions Settled (`PG-1`–`PG-2`)

1. **`PG-1` — Decouple Interactive `flutterfire configure` From `TASK-001` (`REQ-001`, `D-002`, `RISK-004`):**
   - **Chosen:** **Option A** — Keep `TASK-001` 100% local (`pubspec.yaml` + `pubspec.lock` + `dart run sqflite_common_ffi_web:setup` + `VO-003` arm64 APK delta, 4 files, Size M) and split `flutterfire configure --project=mqotulkhoir7 --platforms=android,web` (`lib/firebase_options.dart`, `firebase.json`, 2 files, Size S) into a dedicated non-blocking ticket **`TASK-001b`** tagged `[INTERACTIVE AUTH]`.
   - **Rationale:** Prevents Firebase CLI login/auth setup from stalling Phase 1–2 (`TASK-003`–`011`) or prematurely tripping `/to-code auto` circuit breakers. `PlatformBootstrapFactoryWeb.startTelemetry()` already wraps `DefaultFirebaseOptions.currentPlatform` / `.web` inside a non-blocking `try/catch` (`AC-014`), so offline/local development continues smoothly until `TASK-001b` is run (before `VERIFY-P4`).
   - **Trade-Off Accepted:** Live online Web Analytics logging (`AC-014` online leg) is verified once `TASK-001b` completes prior to `VERIFY-P4` (offline resilience leg is unit-tested in `TASK-004`).

2. **`PG-2` — Reusable Local Subpath Static Server Helper `tools/serve_web_subpath.dart` (`VO-001`, `VO-002`, `REQ-010`):**
   - **Chosen:** **Option A** — Add a lean (~40 lines) pure-Dart helper script `tools/serve_web_subpath.dart` (strictly in `tools/`, zero release APK/Web footprint per `docs/ARCHITECTURE.md:220`) inside `TASK-010` (making `TASK-010` 4 files, Size M) to serve `build/web/` locally at `http://localhost:8080/miqotul-khoir-tv-masjid-web/` with zero `COOP`/`COEP` headers via `dart run tools/serve_web_subpath.dart`.
   - **Rationale:** Gives both the maintainer and `/to-code` agents a deterministic, zero-dependency, 1-command local GitHub Pages simulator for `VO-001`, `VO-002`, and every future Web release before copying `build/web/` into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.
   - **Trade-Off Accepted:** Adds 1 small pure-Dart utility file under `tools/` (must pass `dart analyze` with `0` warnings/infos so it never regresses the §8.3 analyzer floor).

---

## Consolidated Actionable Diffs for `/to-plan` (`PL-1`–`PL-5`)

Combining Iteration 1 Audit Findings (`P1`–`P3`) + Plan Grilling Decisions (`PG-1`–`PG-2`):

| Diff ID | Source | Exact Surgical Update in `docs/plan/flutter-web-pwa-plan.md` |
| :-: | :---: | :--- |
| **PL-1** | Finding P1 | `TASK-016`: Specify optional provider lookup on `MainDisplayPage` (falling back to IO no-op when omitted in isolated tests) + add `test/presentation/pages/main_display_page_test.dart` to `TASK-016` `check:task`. |
| **PL-2** | Finding P2 | `TASK-005`: Specify optional `PlatformBootstrapContext? bootstrapContext` on `MiqotulKhoirApp({super.key, this.bootstrapContext})` so `test/widget_test.dart:21` (`const MiqotulKhoirApp()`) keeps compiling & passing untouched. |
| **PL-3** | Finding P3 | Fix `TASK-011` file count (`5 (M)` → `7 (L)`), update §2 sizing summary counts, and add existing regression tests (`widget_test.dart`, `main_display_page_test.dart`, `pin_input_widget_test.dart`, `pin_gate_page_test.dart`, `settings_menu_page_test.dart`) to §3.1 `check:task` rows for `TASK-016`–`018`. |
| **PL-4** | `PG-1` | Split `flutterfire configure` (`lib/firebase_options.dart`, `firebase.json`) out of `TASK-001` into non-blocking `TASK-001b` `[INTERACTIVE AUTH]` (2 files, S; prerequisite for `VERIFY-P4` online `AC-014` leg). `TASK-001` stays 100% local (4 files, M). |
| **PL-5** | `PG-2` | Add `tools/serve_web_subpath.dart` (pure-Dart local subpath server, `0` analyzer warnings) to `TASK-010` (4 files, M), reference `dart run tools/serve_web_subpath.dart` in `TASK-010`, `TASK-011`, `VERIFY-P2`, `VERIFY-P4`, and include it in `docs/DEVELOPMENT_WORKFLOW.md` (`TASK-020`). |
