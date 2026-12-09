# 0005 - Composition-Root `lib/bootstrap/` Tier and Pure-Memory `StoredSlideshowImage` Seam

**Date:** 2026-12-08  
**Status:** Accepted  

## Context
Adapting Miqotul Khoir TV for Web required branching on platform APIs (`dart:io` `Platform.*`, desktop `sqflite_common_ffi`, `sqflite_common_ffi_web`, system orientation locks, Firebase Analytics vs. Crashlytics, Web Wake Lock / Fullscreen / Autoplay unlock) and eliminating all `dart:io` `File` / `Image.file` imports from `lib/presentation/` (`slideshow_layout.dart`, `slideshow_preview_page.dart`, `slideshow_section.dart`). Placing bootstrap orchestration in `lib/core/` would violate the invariant keeping `lib/core/` free of `domain`/`data`/`presentation` imports (`docs/ARCHITECTURE.md:215`), and wrapping `ScreenUtilInit`/`MaterialApp` in a single banner-rendering viewport widget would crash before `Directionality`/`MediaQuery`/`Theme` are mounted.

## Decision
- Introduce a dedicated Composition Root tier in **`lib/bootstrap/`** (`platform_bootstrap_{contract,factory_stub,factory_io,factory_web}.dart`) imported **exclusively by `lib/main.dart`** (`CON-005`). On Web, `startTelemetry()` executes Firebase Analytics `logAppOpen` strictly post-first-frame inside an unawaited 5-second timeout (`D-002`) so offline cold starts never block UI boot.
- Keep **`lib/core/platform/`** strictly limited to Flutter SDK + isolated `dart:js_interop` / `package:web` calls inside `*_web.dart` variants (`ScreenWakeLockService`, `FullscreenService`, `AudioUnlockController`), with zero imports from `domain`, `data`, or `presentation`.
- Decouple error reporting in `lib/data/` behind pure-Dart `ErrorReportingService` + conditional factory (`CrashlyticsErrorReporter` IO / `ConsoleErrorReporter` Web), injecting autoplay notifications into `AudioAlertServiceImpl` via a plain `onAutoplayBlocked` callback wired in `lib/main.dart`.
- Extend `SlideshowFileStorageService` with `readImageBytes(String storedPath)` and render all slideshow surfaces through platform-agnostic **`StoredSlideshowImage`** (`Image.memory` + `gaplessPlayback: true`), reducing `lib/presentation/` to **0 `dart:io` imports and 0 conditional imports**.
- Split 16:9 viewport framing into outer `WebViewportFrame` (scoped `MediaQuery` from `View.of(context)`, zero text) and inner `WebPortraitGuidanceOverlay` mounted inside `MaterialApp.builder`.
- Enforce all layer boundaries mechanically via `test/analysis/web_architecture_purity_test.dart`.

## Consequences
- Clean Architecture layers (`domain`, `core`, `data`, `presentation`, `bootstrap`) remain strictly unidirectional and verifiable by automated tests.
- All 6 Cubits and 2 Domain use cases run unchanged across Android TV, Desktop, and Web; browser-specific UX notices remain cleanly isolated behind `kIsWeb` and `lib/core/platform/`.
