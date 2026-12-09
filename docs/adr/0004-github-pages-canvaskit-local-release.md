# 0004 - CanvasKit JS Build and Local Release Deployment to Dedicated GitHub Pages Project Site

**Date:** 2026-12-08  
**Status:** Accepted  

## Context
GitHub Pages serves static project sites under a repository subpath (`/miqotul-khoir-tv-masjid-web/`) and does not allow configuring custom HTTP response headers such as `Cross-Origin-Opener-Policy` (`COOP`) and `Cross-Origin-Embedder-Policy` (`COEP`) required for SharedArrayBuffer multithreaded Wasm (`skwasm`). Meanwhile, live mosque displays run 24/7 in unattended kiosk mode (`chromium --kiosk`) where forced mid-prayer reloads on Service Worker updates would disrupt signage, and Android TV release APK size is constrained by an unminified baseline (`D-004` / `VO-003`).

## Decision
- Build the Web target using standard **CanvasKit JS** with custom Service Worker control (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`). Exclude multithreaded `--wasm` (`skwasm`) and GitHub Actions CI workflows from this repository (`REQ-010`).
- Ship relative (`./`) PWA metadata (`web/manifest.json`), `web/.nojekyll` (preventing Jekyll from stripping underscore-prefixed or bundled asset directories), and a subpath-safe custom `web/sw.js` that precaches CanvasKit, bundled fonts/assets, and SQLite worker files (`CON-003`) using **silent background activation** (activating on next reload/restart with zero forced `window.location.reload()` calls — `D-005`).
- Publish releases by building locally and performing a clean manual copy of `build/web/` into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.
- Keep `sqflite_common_ffi` in `pubspec.yaml` `dependencies:` (`D-004`) to preserve Windows release builds while verifying `<= 0` added native-library bytes on Android arm64 release APKs (`VO-003`).

## Consequences
- Works reliably on static GitHub Pages subpath hosting without COOP/COEP headers and passes offline hard-reload verification (`VO-002`).
- Requires maintaining the manual clean-copy release runbook (`docs/DEVELOPMENT_WORKFLOW.md` §4.5) and bumping `swCacheVersion` in `web/sw.js` cleanly across releases.
