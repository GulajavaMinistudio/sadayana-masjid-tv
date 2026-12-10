---
type: how-to
title: "How to Build, Preview, and Deploy Miqotul Khoir TV Web PWA"
audience: "Flutter developers and DKM maintainers operating or deploying the Web PWA target"
prerequisites: "Flutter SDK (^3.11.0 Dart), Chromium browser, Firebase CLI + FlutterFire CLI (for analytics), and local checkout of GulajavaMinistudio/miqotul-khoir-tv-masjid-web"
---
<!-- markdownlint-disable -->

# How to Build, Preview, and Deploy Miqotul Khoir TV Web PWA

> **Problem:** Static GitHub Pages project sites serve builds from a repository subpath (`/miqotul-khoir-tv-masjid-web/`) with zero `COOP`/`COEP` headers, while browser signage displays require offline persistence (`sqflite_common_ffi_web`), silent Service Worker updates without mid-prayer reloads, and unattended audio/fullscreen ergonomics.

## Prerequisites

- Dart SDK `^3.11.0` & Flutter stable toolchain (`flutter doctor` clean)
- `sqflite_common_ffi_web` (`^1.3.2`) and `web` (`^1.1.2`) installed via `flutter pub get`
- Optional for online `app_open` analytics (`AC-014`): `firebase` CLI authenticated and `flutterfire` CLI installed (`lib/firebase_options.dart` holds `DefaultFirebaseOptions.web`)
- Dedicated GitHub Pages publishing checkout (`GulajavaMinistudio/miqotul-khoir-tv-masjid-web`)

---

## Solution Overview

We compile Miqotul Khoir TV as a **100% client-side CanvasKit JS PWA** with `--pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`, pair it with subpath-relative assets (`web/manifest.json`, `web/.nojekyll`, IndexedDB-backed `web/sqlite3.wasm` + `web/sqflite_sw.js`) and a custom silent-update Service Worker (`web/sw.js`), verify it locally without `COOP`/`COEP` headers using `tools/serve_web_subpath.dart`, and clean-copy `build/web/` to the GitHub Pages repository.

---

## Step-by-Step Recipe

### 1. Run Pre-Release Quality & Architecture Purity Checks

Run the analyzer, full test suite (including `test/analysis/web_architecture_purity_test.dart`), and formatter before building:

```bash
dart analyze
flutter test --reporter=expanded
dart format --output=none --set-exit-if-changed lib test
```

*(Note: Never run `dart format .` at the repository root — it walks `build/` artifacts and fails with `PathNotFoundException`. Always scope to `lib test`.)*

### 2. Sync SQLite Web Worker Assets (After `sqflite_common_ffi_web` Upgrades)

Regenerate `web/sqlite3.wasm` and `web/sqflite_sw.js` whenever `sqflite_common_ffi_web` updates in `pubspec.lock`:

```bash
dart run sqflite_common_ffi_web:setup
```

### 3. Register or Refresh Firebase Web Configuration (Optional Online Analytics)

If targeting a fresh Firebase project or regenerating `lib/firebase_options.dart`, register both Android and Web while preserving `DefaultFirebaseOptions.android` byte-for-byte:

```bash
flutterfire configure --project=mqotulkhoir7 --platforms=android,web --yes
git diff lib/firebase_options.dart
```

Confirm offline telemetry resilience remains intact: `PlatformBootstrapWeb.startTelemetry()` runs post-first-frame inside a `5s` timeout (`kWebTelemetryTimeout`) so offline boots never stall.

> [!NOTE]
> **GitHub Secret Scanning & Firebase Client API Key Restrictions:** Client Firebase `apiKey` values in `lib/firebase_options.dart` (`AIza...`) are non-secret project identifiers compiled into public `main.dart.js` bundles. Instead of hiding them with `--dart-define`, enforce **Application restrictions** (*HTTP referrers*: `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/*` for Web; Android package `gulajava.mini.miqotul_khoir_tv` + SHA-1 for Android) and **API restrictions** in Google Cloud Console (`mqotulkhoir7`), then close GitHub Secret Scanning alerts only after verifying those restrictions are active. See [ADR-0006](../adr/0006-firebase-client-api-key-restrictions.md).

### 4. Bump the Service Worker Cache Version

Before creating a new Web release, increment `CACHE_VERSION` on line 1 of `web/sw.js` (e.g., matching `<app-version>-rN`):

```javascript
const CACHE_VERSION = 'mkt-pwa-v1.4.4+15-r5';
```

Verify that any new bundled assets, shaders, or fonts in `build/web/` are listed in `CORE_PRECACHE_URLS` (`web/sw.js`). `web/sw.js` intentionally omits `self.skipWaiting()` and `self.clients.claim()` so active mosque displays never reload mid-countdown; updates apply cleanly on the next browser reload or restart.

### 5. Build the Self-Contained Subpath Release Bundle

Compile using CanvasKit JS with custom Service Worker control (`--pwa-strategy=none`) and the exact project-site subpath `--base-href`:

```bash
flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"
```

### 6. Preview Locally (Debug Hot-Reload vs. Release Subpath)

- **Quick debug check during development (`/` root, Service Worker inactive):**

  ```bash
  flutter devices
  flutter run -d chrome
  # or
  flutter run -d edge
  ```

- **Production PWA & subpath verification (`/miqotul-khoir-tv-masjid-web/`, zero `COOP`/`COEP`):** Serve `build/web/` locally at `http://localhost:8080/miqotul-khoir-tv-masjid-web/` with the pure-Dart static helper:

  ```bash
  dart run tools/serve_web_subpath.dart
  ```

  Pass a custom port as the first argument if `8080` is occupied (`dart run tools/serve_web_subpath.dart 8089`).

### 7. Clean-Copy to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`

In your local clone of `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web`:

1. Delete stale files from the previous build **while preserving** `.git/`, `.nojekyll`, `README.md` (if present), and `CNAME` (if configured).
2. Copy the full contents of `build/web/` into the repository root.
3. Verify `index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`, `main.dart.js`, `canvaskit/`, `icons/`, and `assets/` exist at root.
4. Commit and push to the Pages publishing branch (`main`).

*(Keep `pubspec.yaml` desktop dependencies intact and verify Android arm64 APK builds stay free of new Web native libraries when touching shared dependencies.)*

### 8. Launch Unattended Mosque Kiosk Display (Optional Mini-PC / Raspberry Pi)

To bypass browser first-gesture autoplay blocks after automated power reboots while keeping 24/7 signage running:

```bash
chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/
```

Without the `--autoplay-policy` flag, `MainDisplayPage` renders `WebAudioUnlockBanner` whenever Pre-Adzan or Pre-Iqomah audio alerts are enabled until the **DKM** operator clicks or presses any key.

---

## Verification & Testing

1. **Bundle Completeness Check:** Confirm all 39 precached files referenced by `web/sw.js` exist in `build/web/`:

   ```bash
   ls build/web/
   ```

   Expected core entries:
   - `index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `flutter_bootstrap.js`, `main.dart.js`, `sqlite3.wasm`, `sqflite_sw.js`, `canvaskit/`, `icons/`, `assets/`

2. **Interactive Persistence & Offline Check (`http://localhost:8080/miqotul-khoir-tv-masjid-web/`):**
   - Complete the 4-step Setup Wizard (Mosque identity, seeded city from 514 records, **Ihtiyat** / **Iqomah** preview).
   - Optionally open Settings (`Enter` on display or click the top-right settings icon) and upload a PNG/JPG/WebP image (`<= 5 MB`) into **Slideshow Announcement**.
   - Reload the browser tab (`F5`): confirm the app skips Setup Wizard and loads directly into **Standby** from IndexedDB SQLite.
   - Open Chromium DevTools -> **Application -> Service Workers** (confirm `./sw.js` is `activated`) and **Network -> Offline** -> hard reload: confirm full offline boot with bundled Poppins fonts and computed **Kemenag SIHAT** times.

---

## Common Pitfalls & Edge Cases

- **Returning Visitors Still See an Old UI After Deployment:** Because `web/sw.js` uses silent background updates (zero `skipWaiting()`), the first load after publishing serves the prior cache while installing the new `CACHE_VERSION`; the second reload activates it. Always bump `CACHE_VERSION` before building.
- **Browser Storage Blocked (Private / Incognito Mode):** When IndexedDB throws `SecurityError`, `DatabaseHelper` throws `WebStorageUnavailableException`, and `SplashPage` shows an Indonesian recovery screen with a *"Coba Muat Ulang"* action instead of freezing.
- **Oversized Slideshow Upload (> 5 MB / `5,242,880` bytes):** `SlideshowFileStorageServiceWebImpl.importImage()` rejects uploads exceeding `5,242,880` bytes with `SlideshowStorageErrorCode.fileTooLarge` before persisting or touching existing slot data.
- **Mobile Portrait Browsers:** `WebViewportFrame` centers signage in a 16:9 letterbox and calls `WebViewportFrame.syncScreenUtil(context)` while `WebPortraitGuidanceOverlay` shows a dismissible landscape banner (`48×48` close target).
- **Web vs. Android TV `Escape` Key:** On Web, `Escape` exits Settings/`PinGatePage` (`Navigator.maybePop()`) and does not open Settings from `MainDisplayPage` (preventing accidental Settings popups when exiting browser fullscreen).

---

## Related References

- [Technical Specification (`flutter-web-pwa-spec.md`)](../spec/flutter-web-pwa-spec.md)
- [Implementation Plan (`flutter-web-pwa-plan.md`)](../plan/flutter-web-pwa-plan.md)
- [Repository Architecture Map (`ARCHITECTURE.md`)](../ARCHITECTURE.md)
- [Development Workflow Runbook (`DEVELOPMENT_WORKFLOW.md`)](../DEVELOPMENT_WORKFLOW.md)
- [Code Review & Iteration 2 Re-Audit (`flutter-web-pwa-review.md`)](../reviews/flutter-web-pwa-review.md)
- [ADR-0003: IndexedDB SQLite WASM & BLOB Storage](../adr/0003-sqflite-web-sqlite-wasm-blobs.md)
- [ADR-0004: CanvasKit JS Build & Local GitHub Pages Release](../adr/0004-github-pages-canvaskit-local-release.md)
- [ADR-0005: Composition-Root `lib/bootstrap/` Tier & Memory Slideshow](../adr/0005-bootstrap-tier-and-memory-slideshow.md)
- [ADR-0006: Firebase Client API Key Restrictions & Committed Config Policy](../adr/0006-firebase-client-api-key-restrictions.md)
