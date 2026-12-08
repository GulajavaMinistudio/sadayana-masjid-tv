# 🥊 Pólya Grilling Alignment Log: Flutter Web Offline-First PWA Specification

**Document Type:** Socratic Sparring Decisions Log (`/to-grill-me`)  
**Session Focus:** Phase 1 Technical Specification — `docs/spec/flutter-web-pwa-spec.md` (v1.3.0)  
**Date:** 2026-12-08  
**Upstream Audit:** `docs/audit/flutter-web-pwa-spec-clarification.md`

---
<!-- markdownlint-disable -->

## Key Decisions Settled (`G1`–`G3`)

1. **`G1` — PWA Service Worker (`web/sw.js`) Update Activation Policy (`REQ-005`, `AC-006`):**
   - **Chosen:** **Option A** — Silent background precache + activate cleanly on next reload/restart (never force-reload an active tab).
   - **Rationale:** Mosque displays run unattended 24/7. Forced automatic reloads (`window.location.reload()`) risk interrupting active **Iqomah** or **Pre-Adzan** countdowns and re-locking browser audio autoplay.
   - **Trade-Off Accepted:** A newly deployed GitHub Pages release takes effect on the mosque display only after its next manual refresh or device reboot.

2. **`G2` — Web `Escape` Key Binding on `MainDisplayPage`, `PinGatePage` & `SettingsMenuPage` (`REQ-011`, `AC-013`):**
   - **Chosen:** **Option A** — Platform-appropriate `Escape` semantics on Web (`kIsWeb`):
     - On `MainDisplayPage` (`[VERIFIED: lib/presentation/pages/main_display_page.dart:86-92]`): when `kIsWeb == true`, `LogicalKeyboardKey.escape` MUST NOT call `_openSettings()` (preventing accidental Settings navigation when exiting browser Fullscreen). Operators open Settings via `Enter` or pointer click → Gear icon.
     - On `PinGatePage` and `SettingsMenuPage`: pressing `LogicalKeyboardKey.escape` pops the route back to `MainDisplayPage` (matching desktop browser muscle memory).
     - On Android TV (`!kIsWeb`): existing D-Pad / remote behavior remains 100% unchanged.
   - **Rationale:** Prevents jarring Fullscreen-exit collisions on desktop/mini-PC browsers while preserving exact Android TV remote parity.
   - **Trade-Off Accepted:** Minor `kIsWeb` branch inside `MainDisplayPage` key handler and `Escape` shortcut wrapper on `PinGatePage`/`SettingsMenuPage`.

3. **`G3` — `sqflite_common_ffi` Placement in `pubspec.yaml:57` (`D-004`, `CON-001`, `AC-012`):**
   - **Chosen:** **Option B** — Leave `sqflite_common_ffi: ^2.4.7` under `dependencies:` in `pubspec.yaml:57` untouched so Windows release builds remain supported without breakage.
   - **Rationale:** Preserves existing desktop release build capability. Web dependency impact is governed strictly by **measured delta**: adding `sqflite_common_ffi_web` and `web` MUST contribute **0 extra bytes** (specifically zero newly bundled native libraries) relative to the arm64 release APK measured on pre-change `HEAD`.
   - **Trade-Off Accepted:** Pre-existing `EX-005` note in `docs/ARCHITECTURE.md:297` remains a separate packaging hygiene topic outside this Web PWA milestone (explicitly out of scope).

---

## Assumptions Updated

- **`D-004` (formerly `[ASSUMPTION-002]`):** Updated from conditional restoration (*"restore to `dev_dependencies:` if safe"*) to deterministic rule: **leave `sqflite_common_ffi` in `dependencies:` untouched**; measure `<= 0` net native-SQLite delta from `HEAD` (`VO-003`).
- **`D-005` (formerly `[ASSUMPTION-003]`):** Refined with explicit SW update policy (`G1`): silent background cache, activate on next reload/restart, **zero** `window.location.reload()` interruption.

---

## Actionable Document Diffs for `/to-spec` (`R1`–`R3`)

| Diff ID | Target Section in `docs/spec/flutter-web-pwa-spec.md` | Exact Surgical Update |
| :-: | :--- | :--- |
| **R1** | `REQ-005`, `D-005`, `AC-006` | Add explicit Service Worker update activation policy (`G1`): silent background cache + purge old caches on `activate`, take effect on next reload/restart, MUST NOT force-reload active tabs. |
| **R2** | `REQ-011`, `AC-013`, §5 File Map (`main_display_page.dart`, `pin_gate_page.dart`, `settings_menu_page.dart`), §6.1 Value Sourcing | Add Web `Escape` key contract (`G2`): `kIsWeb` excludes `Escape` from `_openSettings()` on `MainDisplayPage` and binds `Escape` to `Navigator.maybePop()` on `PinGatePage` & `SettingsMenuPage`; Android TV unchanged. |
| **R3** | `D-004`, `CON-001`, `AC-012`, `VO-003`, §1.1 Non-Goals | Lock `G3`: leave `pubspec.yaml:57` (`sqflite_common_ffi` in `dependencies:`) untouched for Windows release compatibility; enforce `<= 0` added bytes from Web dependencies relative to measured `HEAD` arm64 APK baseline. |

- **New ADR Required?** No additional ADR beyond `ADR-0003`, `ADR-0004`, and `ADR-0005` already listed in Spec §8.
