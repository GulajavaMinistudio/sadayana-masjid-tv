---
title: "Landing Page & User Guide Update for Web PWA Support"
version: "1.3.0"
date_created: "2026-12-10"
last_updated: "2026-12-10"
status: "Implemented"
discovery_ref: "docs/discovery/landingpage-web-pwa-update-discovery.md"
clarification_ref: "docs/audit/landingpage-web-pwa-update-spec-clarification.md"
decisions_ref: "docs/audit/landingpage-web-pwa-update-spec-decisions.md"
tags: ["polya", "spec", "landingpage", "web-pwa", "documentation", "static-web"]
---
<!-- markdownlint-disable -->

# Technical Specification: Landing Page & User Guide Update for Web PWA Support

## 1. Pólya Phase 1: Understanding the Problem

### 1.1 The Unknown (Goal & Desired State)

Update the static marketing website and user guide under `landingpage/` (`index.html`, `panduan.html`, and supporting `assets/css/styles.css` if needed) so that **Miqotul Khoir TV (MKT)** accurately promotes, links to, and documents its newly shipped **Offline-First Web PWA** (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`), while preserving **Android TV (Google Play)** as the primary recommended installation path (**Option A**).

A complete and successful solution achieves all of the following:
1. **Option A Dual-Platform Positioning in `index.html`:** Android TV (`Download di Google Play`) remains the primary Gold CTA (`btn-mkt-primary`), paired with clear companion **Web PWA shortcuts** (`Buka Versi Web` linking to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) across Hero, Navbar, How-It-Works (`#cara-kerja`), Bottom CTA, and Footer, plus updated SEO metadata and multi-device copy.
2. **Accurate Multi-Platform User Guide in `panduan.html`:** Recognizes **Browser Web / Smart TV (PWA)** as a first-class usage mode alongside **Android TV (Remote)** and **HP / Tablet Touchscreen**, adds a dedicated `#versi-web` guide section, and removes all Web-contradictory statements (notably `Escape` key semantics, audio autoplay unlock, 5 MB Slideshow limit, browser local-storage volatility, Smart TV cursor-mode `▲`/`▼` scroll controls, and Web PIN recovery).
3. **Version Drift Remediation in `panduan.html` (`D-002` / `G1`):** Replaces the hardcoded stale version in `#menu-tentang-aplikasi` (`1.2.2 (build 5)`) with drift-proof illustrative copy (`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`) aligned with `docs/ARCHITECTURE.md:22` and `about_section.dart:172`.
4. **Zero Codebase Side Effects:** Zero modifications to `lib/`, `test/`, `web/`, `android/`, or `pubspec.yaml`; pure static HTML/CSS/JS architecture preserved.

- **Explicit Non-Goals (Out of Scope):**
  - **No Flutter/Dart Application or Web PWA Bundle Changes:** All Web PWA capabilities are already shipped in `lib/` and `web/`; this initiative edits only `landingpage/`.
  - **No Build Tooling or SSG Migration:** Do not introduce Node, Vite, Astro, Eleventy, or partial templating pipelines into `landingpage/`.
  - **No Developer Deployment Runbook in Public Guide:** Build commands (`flutter build web`), `serve_web_subpath.dart`, and `flutterfire configure` remain exclusively in [`docs/how-to/flutter-web-pwa-guide.md`](../how-to/flutter-web-pwa-guide.md), never on the public DKM landing page.
  - **No Live Web PWA Iframe Embed:** Do not embed the 15–18 MB CanvasKit Flutter Web bundle via `<iframe>` inside `index.html` (protects Core Web Vitals / LCP).
  - **No Image Re-encoding / Asset Compression Milestone:** Re-compressing `landingpage/assets/img/logo-mktv.png` (2.45 MB) or the 24 screenshots is out of scope for this milestone.

---

### 1.2 The Data (Inputs, State & Source-Grounded Context)

All existing files, lines, and shipped Web PWA behaviors below are directly verified:

- **Static Landing Page Assets (`landingpage/`):**
  - `landingpage/index.html` (918 lines):
    - SEO & Canonical: `L8-60` (`canonical` and `og:url` point to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/`).
    - Navbar (`L108-171`): Links to `#kenapa`, `#fitur`, `#tampilan`, `#cara-kerja`, `panduan.html` + Gold CTA `Download di Google Play`.
    - Hero (`L178-243`): 3 badges (`100% Offline`, `Kemenag SIHAT`, `Tersedia di Google Play`), lead copy targeting `Android TV` only (`L201-207`), 2 buttons (`Download di Google Play`, `Lihat Fitur`), 16:9 TV mockup displaying `standby.png`.
    - *"Kenapa MKTV?"* (`L249-317`): Card 3 (`L305-312`) says *"Tampilan dirancang untuk layar besar Android TV"*.
    - *"Fitur"* (`L324-528`): Card 6 (`L418-431`) says *"Navigasi Remote TV"* (D-Pad only).
    - *"Tampilan Aplikasi"* (`L535-723`): 8 16:9 screenshots (`standby.png`, `pre-adzan.png`, `iqomah.png`, `settings.png`, `wisdom.png`, `slideshow.png`, `imam-schedule-weekday.png`, `imam-schedule-jumat.png`).
    - *"Cara Pasang & Gunakan"* (`L729-812`): 3 Play Store / remote-only steps + link to `panduan.html`.
    - Bottom CTA (`L818-847`): *"Cukup Android TV..."*, *"Tersedia gratis di Google Play Store • Android TV 7.0+"*.
    - Footer (`L853-911`): `Kebijakan Privasi`, `Panduan Pengguna`, `Google Play`, copyright year `#footer-year`.
  - `landingpage/panduan.html` (3,601 lines):
    - SEO & Canonical (`L8-58`): `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/panduan.html`.
    - Navbar (`L107-173`): Links `#ringkasan`, `#akses-settings`, `#setup-awal`, `#menu-settings`, `#faq` + `Download di Google Play`.
    - Intro & Badges (`L203-260`): `Android TV`, `HP & Tablet`, `Panduan Resmi` (missing Web/Browser mode).
    - Daftar Isi (`L289-470`): 6 TOC cards.
    - `#akses-settings` (`L478-677`): `Android TV / Remote` lists `Back / Escape` (`L548`) as opening Settings; `HP / Tablet Touchscreen` lists tap → 5s ⚙ icon.
    - `#navigasi-menu` (`L683-803`): Two cards (`Android TV / Remote` & `HP / Tablet`), no cursor/mouse/keyboard/scroll-button guidance.
    - `#setup-awal` (`L810-1144`): 4-step wizard guide mentions remote/touchscreen & keyboard `Enter` (`L972-975`), omitting mouse click, Step 1 Web local-storage notice (`WebStorageNotice`), and Step 3 cursor `▲`/`▼` city-picker scroll controls.
    - `#keamanan-pin` (`L1151-1237`): Omits desktop keyboard PIN entry and Web `Escape` back behavior.
    - `#menu-alarm-tanda-waktu` (`L2223`): Mentions `"speaker perangkat Android TV"`.
    - `#menu-slideshow-pengumuman` (`L2708-2839`): No Web 5 MB limit or IndexedDB notice.
    - `#menu-reset-data` (`L3100-3198`): No Web browser site-data persistence note or distinction between in-app `Reset` vs. clearing browser Site Data.
    - `#menu-tentang-aplikasi` (`L3254`): Hardcoded stale `Versi: 1.2.2 (build 5)`.
    - `#faq` (`L3310-3491`): FAQ 1 (`L3352`) states `Escape (Back)` opens settings; FAQ 3 (`L3412-3417`) gives Android-only PIN reset (`Pengaturan Android → Aplikasi → Miqotul Khoir TV Masjid → Hapus Data`).
    - Alternating background rhythm across sections: `#ringkasan` (`section-mkt`) → `#akses-settings` (`section-mkt-alt`) → `#navigasi-menu` (`section-mkt`) → `#setup-awal` (`section-mkt-alt`) → `#keamanan-pin` (`section-mkt`) → `#menu-settings` (`section-mkt-alt`) → `#faq` (`section-mkt`) → `#support` (`cta-section`).
    - Support CTA (`L3496-3529`) & Footer (`L3536-3594`).
  - `landingpage/assets/css/styles.css` (553 lines): CSS custom properties (`--mkt-deep-teal`, `--mkt-primary-teal`, `--mkt-light-teal`, `--mkt-gold`, `--mkt-light-gold`, `--mkt-dark-bg`, `--mkt-surface-dark`, `--mkt-surface-light`, `--mkt-text-primary`, `--mkt-text-secondary`, `--mkt-text-muted`) `[VERIFIED: styles.css:7-25]`; `.btn-mkt-primary`, `.btn-mkt-outline`, `.badge-mkt`, `.badge-mkt-gold`, `.card-mkt`, `.guide-callout`, `.guide-callout-warn`, `.guide-callout-gold`, `.guide-device-badge-tv`, `.guide-device-badge-touch` `[VERIFIED: styles.css:149-482]`.
  - `landingpage/assets/js/main.js` (63 lines): `initNavbarScroll`, `initSmoothScroll` (auto-closes `.navbar-collapse.show` on `#anchor` click), `initFooterYear` `[VERIFIED: main.js:11-63]`.
- **Shipped Application & Web PWA Ground Truth (`lib/`, `docs/`, `pubspec.yaml`):**
  - App Version: `1.4.4+15` (`displayName: 1.4.4`, `displayBuildNumber: 15`) `[VERIFIED: pubspec.yaml:19]`.
  - Web PWA Canonical URL: `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18,76]`.
  - Offline PWA Behavior: CanvasKit JS + `web/sw.js` precaches app shell & assets; 100% offline after first visit; silent background SW updates apply on next reload without forced tab refresh `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:24,96]`.
  - Web `Escape` Key Semantics (`flutter-web-pwa-spec.md D-008`): On `MainDisplayPage` (`isWeb == true`), `Escape` does **not** trigger `_openSettings()` (`[VERIFIED: lib/presentation/pages/main_display_page.dart:195-202]`); on `PinGatePage` (`[VERIFIED: lib/presentation/pages/settings/pin_gate_page.dart:70-72]`) and `SettingsMenuPage` (`[VERIFIED: lib/presentation/pages/settings/settings_menu_page.dart:103-105]`), `Escape` pops back to `MainDisplayPage`. Opening Settings on Web uses `Enter` or clicking anywhere → ⚙ button (5s auto-hide).
  - Fullscreen, Top-Right Controls & Portrait Guidance: `MainDisplayPage` renders top-right circular buttons for Fullscreen (Web-only when supported) and ⚙ Settings that auto-hide after **5 seconds** (`[VERIFIED: lib/presentation/pages/main_display_page.dart:121,309-344]`); portrait browser windows show a dismissible banner (`"Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal."`) `[VERIFIED: lib/presentation/widgets/web_portrait_guidance_overlay.dart:100]`.
  - About Section Display Format: `AboutSection` displays `'Versi ${AppVersion.displayName}  ·  Build ${AppVersion.displayBuildNumber}  ·  GPL v3'` (`1.4.4 · Build 15 · GPL v3`) `[VERIFIED: lib/presentation/pages/settings/sections/about_section.dart:172]`.
  - Audio Autoplay Unlock: When alarm alerts are enabled and browser autoplay is locked, `WebAudioUnlockBanner` shows `"Klik layar untuk mengaktifkan suara alarm"`; any click or keypress unlocks audio `[VERIFIED: lib/presentation/widgets/web_audio_unlock_banner.dart:76]`. Unattended Chromium kiosk hosts can pass `--autoplay-policy=no-user-gesture-required` `[VERIFIED: docs/how-to/flutter-web-pwa-guide.md:117]`.
  - Web Storage & Slideshow Bounds: Settings and up to 3 Slideshow Announcement images persist locally in browser IndexedDB (`slideshow_image_blobs`) with a hard **`5 MB` (`5,242,880` bytes) per-slot ceiling**; clearing browser site data wipes local configuration; blocked IndexedDB (e.g., strict Private/Incognito) displays an actionable Indonesian error screen with *"Coba Muat Ulang"* `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:125,550]` `[VERIFIED: lib/presentation/widgets/web_storage_notice.dart:16-18]`.
  - Web Scroll & Smart TV Cursor-Mode Ergonomics: Mouse/trackpad drag scrolling (`AppScrollBehavior`) + automatic non-overlapping clickable `▲` / `▼` scroll buttons (`TvScrollableArea`) in Settings sidebar, Settings sections, and location/imam picker dialogs `[VERIFIED: docs/spec/tv-cursor-scroll-ergonomics-spec.md:16-21]`.

---

### 1.3 The Condition (Requirements, Constraints & Invariants)

Every requirement and constraint carries a unique traceability ID for `/to-plan` and `/to-code`:

#### Functional Requirements (`REQ-XXX`)

- **REQ-001 (Option A Dual-Platform CTAs & Web PWA Shortcuts `[Discovery §4, §6]`):**
  Keep `Download di Google Play` (`https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv`) as the primary Gold CTA (`btn-mkt-primary`), and add explicit, clickable shortcuts to the Web PWA (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`, `target="_blank" rel="noopener noreferrer"`) using standardized labels (`WEB_NAV_LABEL = "Versi Web"`, `WEB_CTA_LABEL = "Buka Versi Web"`, `WEB_BADGE_LABEL = "Versi Web (PWA)"`):
  1. **Navbar (`#navbarMenu` in `index.html` & `#navbarPanduan` in `panduan.html` — `D-003` / `G2`):** Add a concise `<li class="nav-item"><a class="nav-link" ... target="_blank" rel="noopener noreferrer">Versi Web</a></li>` alongside the existing anchor links (single-line fit across `992px–1440px`, keeping `Download di Google Play` as the sole navbar button).
  2. **Hero (`#beranda` in `index.html`):** Add badge `Versi Web (PWA)`, keep `Download di Google Play` as primary Gold CTA (`btn-mkt-primary btn-lg`), add `Buka Versi Web` as companion CTA (`btn-mkt-outline btn-lg` with `bi-globe` / `bi-box-arrow-up-right`), and render `Lihat Fitur` as a subtle inline anchor link (`btn btn-link ...` / `mkt-text-teal`) rather than a second `btn-mkt-outline` so the two primary actions remain visually uncluttered across desktop and mobile flex wrap.
  3. **How-It-Works (`#cara-kerja` in `index.html`):** Provide a direct `Buka Versi Web` shortcut link inside Step 1's browser path.
  4. **Bottom CTA (`.cta-section` in `index.html`):** Pair `Download Gratis di Google Play` (`btn-mkt-primary btn-lg`) with `Buka Versi Web` (`btn-mkt-outline btn-lg`) and update the sub-caption below to mention both `Android TV 7.0+` and `Browser Modern / Smart TV (PWA)`.
  5. **Footer (`.footer-mkt` in both `index.html` and `panduan.html`):** Add `Versi Web` link in the center navigation column alongside `Kebijakan Privasi`, `Panduan Pengguna`, and `Google Play`.

- **REQ-002 (Multi-Platform SEO & Copy Updates in `index.html` `[Discovery §3.1]`):**
  Update `<title>`, `<meta name="description">`, `<meta name="keywords">`, `og:title`, `og:description`, `twitter:title`, `twitter:description`, Hero lead text (`L201-207`), *"Kenapa MKTV?"* Card 3 (`L305-312`), *"Fitur"* Card 6 (`L418-431` → cover Remote TV, keyboard, & mouse/cursor Smart TV), and Bottom CTA body (`L824-828`) so they communicate clearly that MKT runs natively on **Android TV** AND directly in **Web Browsers / Smart TV / Mini-PC (PWA)**, accurately distinguishing offline semantics (Android TV: 100% offline from installation; Web PWA: 100% offline after the first browser load).

- **REQ-003 (Dual-Path *"Cara Pasang & Gunakan"* in `index.html` `[Discovery §3.1, §6]`):**
  Refactor `#cara-kerja` (`L729-812`) Step 1 and Step 2 so prospective DKM operators immediately see both onboarding paths:
  - **Step 1 (*Pilih Perangkat: Android TV atau Browser Web*):** Install from Google Play on Android TV (recommended for permanent dedicated TVs), OR open `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` directly in Chrome/Edge/Smart TV browser (with optional *"Install App"* PWA for offline use).
  - **Step 2 (*Isi Identitas & Lokasi Masjid*):** Complete the 4-step Setup Wizard via TV remote (Android TV) or keyboard/mouse/remote cursor (Web).
  - **Step 3 (*Tampil Otomatis Setiap Hari*):** Preserved, noting offline autonomous daily schedule updates on both platforms.

- **REQ-004 (`panduan.html` 3-Mode Intro, TOC, Alternating Section Layout & Dedicated `#versi-web` Section `[Discovery §3.1, §4]`):**
  Update `panduan.html` SEO metadata (`L8-58`), Hero badges (`L203-216`: add `Versi Web (PWA)`), and intro (`L251-260`) to recognize **3 operating modes**: `Android TV (Remote)`, `Browser Web / Smart TV (PWA)`, and `HP / Tablet Touchscreen`, plus add the `Buka Versi Web` companion button (`btn-mkt-outline`) beside `Kembali ke Beranda` in `#ringkasan` and in `#support`.
  Add the `#versi-web` TOC card in `#ringkasan` at **position 6** (right before `#faq` at position 7, matching vertical page order) inside `row row-cols-1 row-cols-md-2 row-cols-lg-3 justify-content-center g-3` (`D-004` / `G3`), and place `<section class="section-mkt" id="versi-web">` directly between `#menu-settings` (`section-mkt-alt`) and `#faq` (updating `#faq` from `section-mkt` to `section-mkt-alt` so the alternating light/dark section rhythm remains 100% intact into `#support`). `#versi-web` (*"Panduan Khusus Versi Web (Browser & PWA)"*) MUST cover in plain Indonesian DKM language:
  1. **Cara Akses & Pasang sebagai PWA Offline:** Open the Web URL over internet once; assets & prayer schedules cache locally so subsequent opens run 100% offline; optional browser *"Install App / Tambahkan ke Layar Utama"* for standalone window; silent updates apply on next page reload without interrupting active prayer screens.
  2. **Tampilan 16:9, Fullscreen & Mode Lanskap:** Web keeps exact 16:9 signage proportions; use the **Fullscreen icon** next to ⚙ on the main display (both auto-hide after 5 seconds); on portrait phones/tablets, rotate to landscape or dismiss the bottom guidance banner.
  3. **Penyimpanan Lokal di Browser (Penting untuk DKM):** Settings and Slideshow images live inside the current browser profile (IndexedDB); clearing browser site data erases settings; avoid Private/Incognito mode (if blocked, the app displays a *"Coba Muat Ulang"* storage notice); clarify that no mosque data is uploaded to any cloud server.
  4. **Suara Alarm & Kiosk 24/7:** Explain the first-click *"Klik layar untuk mengaktifkan suara alarm"* prompt and provide the optional Chromium kiosk launch command (`chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) for unattended Mini-PC / Raspberry Pi displays.

- **REQ-005 (Correction of `#akses-settings`, `#navigasi-menu`, `#setup-awal` & `#keamanan-pin` in `panduan.html` `[Discovery §3.1]`):**
  - **`#akses-settings` (`L478-677`):** Add explicit **Browser Web / Laptop / Smart TV** instructions (`Enter` key or click anywhere on the screen → click ⚙ within 5 seconds, alongside the Fullscreen toggle button) and add a clear warning distinguishing **`Escape` behavior**: on Web, `Escape` on the main screen does **not** open Settings (preventing collision when exiting browser fullscreen), whereas `Escape` inside PIN Gate or Settings closes and returns to the main screen (`flutter-web-pwa-spec.md D-008`).
  - **`#navigasi-menu` (`L683-803`):** Add **Browser Web / Cursor Mode** guidance covering direct mouse click, drag/wheel scrolling, keyboard navigation (`Tab`/Arrows/`Enter`/`Escape`), and automatic **`▲` / `▼` scroll buttons** appearing on scrollable menus and city/imam dialogs for Smart TV remotes in pointer/cursor mode.
  - **`#setup-awal` (`L810-1144`):** Note in Step 1 (`L952-980`) that Web users can click `"Mulai Setup"` with a mouse/cursor and will also see a Web-only local browser storage notice (`WebStorageNotice`); note in Step 2 direct keyboard typing; and note in Step 3 (`L1047-1088`) that the Province/City picker dialog jumps automatically to the active choice and provides clickable `▲`/`▼` scroll buttons on Web/Smart TV cursor mode.
  - **`#keamanan-pin` (`L1151-1237`):** Note that Web operators can click the PIN field and type 6 digits directly on a physical keyboard, and press `Escape` to cancel back to the main display.

- **REQ-006 (Targeted Web Callouts in Menu References of `panduan.html` `[Discovery §3.1]`):**
  Update the affected menu reference sections cleanly without bloating unaffected sections:
  1. `#menu-identitas-masjid` (`L1715`) & `#menu-running-text` (`L2347`): Keep Android TV D-Pad note accurate while noting Web/desktop users can click and type directly with a keyboard.
  2. `#menu-alarm-tanda-waktu` (`L2223`): Replace `"speaker perangkat Android TV"` with `"speaker perangkat"` and add a short callout linking to `#versi-web` regarding first-interaction audio unlock on Web browsers.
  3. `#menu-slideshow-pengumuman` (`L2815-2821`): Add a Web callout noting up to **3 slots**, **maximum 5 MB per image** cap, and local IndexedDB storage on Web browsers (`flutter-web-pwa-spec.md D-003 / CON-004`).
  4. `#menu-jadwal-imam` (`L2920`): Note briefly that the Imam picker dialog supports clickable `▲`/`▼` scroll controls in Web/Smart TV cursor mode (`[VERIFIED: docs/spec/tv-cursor-scroll-ergonomics-spec.md:20]`).
  5. `#menu-reset-data` (`L3190-3197`): Add a Web callout clarifying the distinction between the in-app **Reset** button (resets configuration defaults while preserving Slideshow & Imam schedules) vs. clearing **Browser Site Data** (erases all local data including Slideshow images and Imam schedules).

- **REQ-007 (Fix Stale App Version in `#menu-tentang-aplikasi` `[Discovery §3.1; D-002 / G1]`):**
  Update `panduan.html:3254` from stale `Versi: 1.2.2 (build 5) · Lisensi GPL v3` to drift-proof illustrative copy: **`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`** (matching `docs/ARCHITECTURE.md:22` no-literal-version policy and `about_section.dart:172` formatting).

- **REQ-008 (`#faq` Corrections & Web PWA FAQ Additions in `panduan.html` `[Discovery §3.1]`):**
  - Update **FAQ 1** (`L3339-3360`): Clarify that `Escape (Back)` opens settings on Android TV remotes, whereas on **Web Browser** you open settings with `Enter` or by clicking the screen → ⚙ (`Escape` on Web exits Settings/PIN).
  - Update **FAQ 3** (`L3403-3422` *Lupa PIN*): Keep the Android TV *Hapus Data* recovery steps and add **Cara untuk Versi Web (Browser):** clear **Site Data / Cookie & Penyimpanan Situs** specifically for `gulajavaministudio.github.io` in browser settings.
  - Add **FAQ 6** (*Apakah Versi Web tetap bisa digunakan tanpa koneksi internet?*) explaining first-visit PWA caching & 100% offline prayer calculation.
  - Add **FAQ 7** (*Kenapa suara alarm tidak berbunyi saat menggunakan Versi Web?*) explaining browser autoplay policy, clicking the *"Klik layar untuk mengaktifkan suara alarm"* banner, and the optional kiosk flag.

- **REQ-009 (CSS Token Reuse & Accessible Markup `[Discovery §2, §3.1; D-004 / G3]`):**
  All new badges, callouts, cards, and buttons in `index.html` and `panduan.html` MUST reuse existing `:root` CSS variables and utility classes in `landingpage/assets/css/styles.css` (`.badge-mkt`, `.btn-mkt-primary`, `.btn-mkt-outline`, `.card-mkt`, `.guide-callout`, `.guide-callout-warn`), with zero unnecessary CSS classes added (`styles.css` stays untouched). Every outbound link to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` MUST include `target="_blank" rel="noopener noreferrer"`, descriptive anchor text (zero bare `"klik di sini"`), and `aria-hidden="true"` on decorative Bootstrap Icons.

#### Constraints & Invariants (`CON-XXX`)

- **CON-001 (Zero App / Test Regression — Scope Isolation):**
  Zero files outside `landingpage/` (and SDLC docs in `docs/`) may be edited during implementation. Existing `dart analyze`, `flutter test --reporter=expanded` (666 tests), and `web/` PWA files must remain 100% untouched.
- **CON-002 (Zero Build Pipeline — Pure Static Stack):**
  `landingpage/` MUST remain pure static HTML5 + Bootstrap 5.3.8 CDN + Bootstrap Icons 1.13.1 CDN + `assets/css/styles.css` + `assets/js/main.js`. Zero npm, bundlers, or external fonts/scripts added.
- **CON-003 (Canonical vs. Outbound Web PWA URL Invariant):**
  `rel="canonical"` and `og:url` MUST remain `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/` (on `index.html`) and `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/panduan.html` (on `panduan.html`). Every Web PWA app launch link MUST equal exactly `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`.
- **CON-004 (Behavioral Truth & `CONTEXT.md` Ubiquitous Language):**
  Every documented feature, limit, key binding, and UI string MUST match verified app source code (`main_display_page.dart`, `web_audio_unlock_banner.dart`, `web_storage_notice.dart`, `flutter-web-pwa-spec.md`, `tv-cursor-scroll-ergonomics-spec.md`) and `CONTEXT.md` terminology (`Adzan`, `Iqomah`, `Pre-Adzan`, `Sholat`, `Ihtiyat`, `Standby`, `Slideshow Pengumuman`, `Jadwal Imam`, `Jum'at`, `DKM`, `Kemenag SIHAT`).
- **CON-005 (Zero Broken Anchors & Clean Responsive Layout):**
  Every `href="#..."` in `index.html` and `panduan.html` MUST resolve to an existing `id="..."` in that same document, alternating `.section-mkt` / `.section-mkt-alt` bands MUST remain intact, and all added sections/buttons MUST render cleanly without horizontal overflow across mobile (`375px`), tablet (`768px`), compact laptop (`1024px`), and desktop (`1440px`) Bootstrap breakpoints.

---

### 1.4 Condition Sanity Check & Completeness Audit (Pólya, p. 7, 33)

- **Is the condition sufficient to determine the unknown?** **Yes.** Every section of `index.html` and `panduan.html` requiring updates is mapped by exact line numbers (`[VERIFIED]`), Option A CTA hierarchy is owner-confirmed (`2026-12-10`), and every Web PWA behavioral fact is anchored to verified source files.
- **Is it insufficient?** **No.** Every layout, placement, copy, and version-formatting decision (`D-001`–`D-004`) has been confirmed and closed with zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags remaining.
- **Is it redundant or contradictory?** Checked:
  - *Android TV vs. Web `Escape` key contradiction:* Explicitly resolved by splitting Android TV (`Back/Escape` opens Settings) vs. Web (`Escape` exits PIN/Settings; `Enter` or click → ⚙ opens Settings).
  - *Android TV vs. Web PIN reset contradiction:* Explicitly split in `#faq` (`FAQ 3`) and `#menu-reset-data`.
- **Did you use ALL the data?** **Yes.** Every file in `landingpage/`, `pubspec.yaml:19`, `CONTEXT.md`, `flutter-web-pwa-spec.md`, `tv-cursor-scroll-ergonomics-spec.md`, and `flutter-web-pwa-guide.md` was inspected and accounted for.
- **Did you use the WHOLE condition?** **Yes.** Every `REQ-001`..`REQ-009` and `CON-001`..`CON-005` maps directly to Acceptance Criteria (`AC-001`..`AC-009`) in Section 6.

### 1.5 Indirect Proof & Negative Invariant Analysis (Pólya, p. 162–171)

1. **Negative Hypothesis 1 — Broken Subpath or URL Typo on Web PWA Shortcut:**
   - *Assume Violation:* An outbound Web link omits the `-web` suffix (`.../miqotul-khoir-tv-masjid/` instead of `.../miqotul-khoir-tv-masjid-web/`) or lacks trailing slash.
   - *Contradiction & Safe Rejection:* Clicking "Buka Versi Web" loops back onto the landing page itself instead of launching the Web PWA. **Barrier:** Define the single canonical string `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` in `AC-001` and verify every `<a href="...miqotul-khoir-tv-masjid-web/">` occurrence via automated grep during verification.
2. **Negative Hypothesis 2 — Contradictory Web Instructions Left in `panduan.html`:**
   - *Assume Violation:* `#versi-web` documents Web `Escape` and browser site-data reset, while `#akses-settings:548` and `#faq:3352,3415` still claim `Escape` always opens Settings and `Hapus Data` is only in Android Settings.
   - *Contradiction & Safe Rejection:* Web operators following FAQ or `#akses-settings` fail to open Settings or reset a forgotten PIN. **Barrier:** Explicitly update all 3 locations (`#akses-settings`, `FAQ 1`, `FAQ 3`) and verify zero unguarded `Escape`/`Pengaturan Android` Web contradictions remain.
3. **Negative Hypothesis 3 — Navbar Overcrowding on `lg` Desktop Breakpoints (`992px`–`1200px`):**
   - *Assume Violation:* Adding a second large pill button (`Buka Versi Web`) beside `Download di Google Play` inside `.navbar-mkt` wraps the navbar onto two lines on standard 1024px–1200px laptops.
   - *Contradiction & Safe Rejection:* Sticky navbar height doubles and overlaps Hero top padding (`80px`). **Barrier:** Keep the Navbar Web shortcut as a clean `<a class="nav-link" ...>` text link (`Versi Web`) inside `.navbar-nav`, reserving dual buttons (`btn-mkt-primary` + `btn-mkt-outline`) for the Hero and Bottom CTA sections where vertical space wraps cleanly.

---

## 2. Ubiquitous Language & Domain Glossary (`CONTEXT.md`)

All user-facing Indonesian copy and technical terms strictly honor [`CONTEXT.md`](../../CONTEXT.md):

- **Adzan / Pre-Adzan / Iqomah / Sholat:** Canonical spelling (`_Avoid_: Azan, Adhan, pre-adhan, Iqamah, Iqama, salat`).
- **Ihtiyat:** Conservative prayer-time safety margin (`+2` menit default; `_Avoid_: time correction, offset` in prose, though `menu-koreksi-waktu` anchor ID is preserved for existing backward compatibility).
- **Kemenag SIHAT:** Official Ministry of Religious Affairs prayer calculation standard (`Subuh 20°`, `Isya 18°`, `Ihtiyat +2 menit`; `_Avoid_: Kemenag method`).
- **Jum'at:** Friday schedule spelling (`_Avoid_: Jumat` in new prose; preserve existing anchor/captions if already consistent).
- **Slideshow Pengumuman / Jadwal Imam / Kata Mutiara / Mode Hemat Daya / Running Text / Kas Masjid:** Canonical Indonesian feature labels matching `panduan.html` TOC and `CONTEXT.md`.
- **DKM:** *Dewan Kemakmuran Masjid* — the mosque management board operating the signage (`_Avoid_: mosque committee`).
- **Versi Web (PWA):** Browser-based offline-capable runtime of Miqotul Khoir TV hosted at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`.

---

## 3. Assumptions & Open Clarifications

> [!NOTE]
> **All provisional assumptions and grilling tensions are CLOSED in v1.3.0** per [`docs/audit/landingpage-web-pwa-update-spec-clarification.md`](../audit/landingpage-web-pwa-update-spec-clarification.md) and [`docs/audit/landingpage-web-pwa-update-spec-decisions.md`](../audit/landingpage-web-pwa-update-spec-decisions.md) (`G1`–`G3`). Zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags remain.

### 3.1 Resolved Decision Register

| Former ID | Decision ID | Topic | Resolution | Authority | Spec Anchors |
| :--- | :---: | :--- | :--- | :---: | :--- |
| Discovery §6 | `D-001` | Landing page platform positioning | **Option A:** Android TV (Google Play) remains primary Gold CTA; companion Web PWA shortcuts (`Buka Versi Web` / `Versi Web`) added across key surfaces. | Owner (`2026-12-10`) | `REQ-001`, `AC-001` |
| `[ASSUMPTION-002]` / `G1` | `D-002` | `#menu-tentang-aplikasi` version drift (`panduan.html:3254`) | **Option B:** Use drift-proof illustrative copy (`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`) aligned with `ARCHITECTURE.md:22` and `about_section.dart:172`. | Owner (`G1` Option B) | `REQ-007`, `AC-007`, `§6.1` |
| `[ASSUMPTION-001]` / `G2` | `D-003` | Navbar `Versi Web` shortcut format (`index.html`, `panduan.html`) | **Option A:** `<li class="nav-item"><a class="nav-link" ...>` inside `#navbarMenu` and `#navbarPanduan` (keeps single-row `992px–1440px` layout and primary Play CTA focus). | Owner (`G2` Option A) | `REQ-001 (1)`, `§1.5 NH-3`, `AC-001` |
| Audit Item #3 / `G3` | `D-004` | `panduan.html` 7-card TOC ordering & CSS reuse | **Option A:** Place `#versi-web` TOC card at position 6 (before `#faq` at position 7) inside `.row.justify-content-center`; reuse `.badge-mkt` / `.guide-callout` with zero `.guide-device-badge-web` CSS addition. | Owner (`G3` Option A) | `REQ-004`, `REQ-009`, `AC-004` |

---

## 4. Setting Up Equations & Expressive Notation (Pólya, p. 134–141)

*Architectural Pragmatism Check: `landingpage/` is a static 2-page HTML/CSS/JS micro-site (`Standalone Auxiliary Web Surface`). Instead of introducing artificial DTO classes or build scripts, we formalize exact **Content Contracts, Link Invariants, Mutation Matrix, and the 5 UI States**.*

### 4.1 Canonical Content & Link Contracts

```text
LANDING_CANONICAL_URL       = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/"
GUIDE_CANONICAL_URL         = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/panduan.html"
PLAY_STORE_URL              = "https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv"
WEB_PWA_URL                 = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/"
WEB_NAV_LABEL               = "Versi Web"
WEB_CTA_LABEL               = "Buka Versi Web"
WEB_BADGE_LABEL             = "Versi Web (PWA)"
SUPPORT_EMAIL               = "mailto:gulajava.mini@gmail.com"
CURRENT_APP_VERSION_EXAMPLE = "contoh: 1.4.4 · Build 15" // illustrative format from pubspec.yaml:19 & about_section.dart:172
SETTINGS_ICON_AUTOHIDE_SEC  = 5                    // main_display_page.dart:121
MAX_SLIDESHOW_SLOTS         = 3                    // database_helper.dart (slots 1..3)
WEB_SLIDESHOW_MAX_MB        = 5                    // 5,242,880 bytes per slot (flutter-web-pwa-spec.md CON-004 / D-003)
KIOSK_AUTOPLAY_CMD          = "chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/"
```

#### Surface Mutation Matrix (`index.html` & `panduan.html`)

| File | Section / Selector | Current Behaviour | Target Specification | Req ID |
| :--- | :--- | :--- | :--- | :---: |
| `index.html` | `<head>` SEO (`L8-60`) | Android TV only | Add Web / Browser / PWA keywords & description; keep `canonical` & `og:url` intact | `REQ-002`, `CON-003` |
| `index.html` | Navbar (`L142-169`) | 5 anchor links + Play button | Add `WEB_NAV_LABEL` nav-link (`WEB_PWA_URL`, external icon, `noopener noreferrer`) | `REQ-001` |
| `index.html` | Hero (`L184-223`) | 3 badges, Android TV copy, 2 buttons | Add `WEB_BADGE_LABEL` badge, update copy for Android TV + Web (offline after first load on Web), keep Gold Play CTA + add `WEB_CTA_LABEL` (`btn-mkt-outline`) + subtle text link `Lihat Fitur` | `REQ-001`, `REQ-002` |
| `index.html` | `#kenapa` (`L305-312`) | Android TV only in Card 3 | Expand Card 3 to cover TV masjid, Smart TV browser, & layar monitor/Mini-PC | `REQ-002` |
| `index.html` | `#fitur` (`L423-430`) | `Navigasi Remote TV` only | Update card to `Navigasi Remote TV, Mouse & Keyboard` (D-Pad, cursor Smart TV `▲`/`▼`, & mouse/keyboard Web) | `REQ-002` |
| `index.html` | `#cara-kerja` (`L744-800`) | 3 Android TV Play Store steps | Step 1 presents Path A (Android TV Play Store — Utama) & Path B (Buka Versi Web langsung di browser + install PWA offline + link `WEB_PWA_URL`); Step 2 covers remote or keyboard/mouse | `REQ-001`, `REQ-003` |
| `index.html` | `.cta-section` (`L818-847`) | Play button + `Android TV 7.0+` | Keep Gold Play CTA + add `WEB_CTA_LABEL` (`btn-mkt-outline`); update sub-copy for Android TV 7.0+ & Browser/Smart TV PWA | `REQ-001`, `REQ-002` |
| `index.html` | `.footer-mkt` (`L878-895`) | Privacy, Guide, Play Store | Add `WEB_NAV_LABEL` link (`WEB_PWA_URL`) | `REQ-001` |
| `panduan.html` | `<head>`, Navbar, Intro (`L8-266`) | 2 modes (`Android TV`, `HP & Tablet`) | Add 3rd mode (`WEB_BADGE_LABEL`), `WEB_NAV_LABEL` nav-link, `WEB_CTA_LABEL` outline button beside `Kembali ke Beranda` | `REQ-004` |
| `panduan.html` | `#ringkasan` TOC (`L299-469`) | 6 TOC cards | Add `justify-content-center` on `.row`; insert `#versi-web` TOC card at slot 6 (right before `#faq` at slot 7) | `REQ-004`, `D-004` |
| `panduan.html` | `#versi-web` *(NEW, `section-mkt` between `#menu-settings` & `#faq`)* | Does not exist | Dedicated section: PWA offline access/install, silent updates, 16:9 + Fullscreen + portrait guidance, IndexedDB local storage warning + Private Mode recovery, audio unlock & kiosk CLI flag | `REQ-004`, `CON-005` |
| `panduan.html` | `#akses-settings` (`L478-677`) | Remote (`Back/Escape`) & Touchscreen | Add 3rd card/callout for `Browser Web / Smart TV`: `Enter` or click → ⚙ + Fullscreen icon (5s auto-hide); warn that `Escape` on Web main screen does **not** open Settings | `REQ-005` |
| `panduan.html` | `#navigasi-menu` (`L683-803`) | Remote & Touchscreen cards | Add `Browser Web / Smart TV (Cursor & Keyboard)` card: click/drag scroll, `Tab`/Arrows/`Enter`/`Escape`, and `▲`/`▼` scroll buttons | `REQ-005` |
| `panduan.html` | `#setup-awal` & `#keamanan-pin` (`L810-1237`) | Remote / touch / Enter focus | Add Web click + `WebStorageNotice` note on Step 1, Step 3 picker `▲`/`▼` cursor scroll note, and keyboard PIN + `Escape` back note | `REQ-005` |
| `panduan.html` | Menu #1, #6, #7, #11, #12, #14 (`L1715, 2223, 2347, 2815, 2920, 3190`) | Android-only phrasing / missing Web caps | Neutralize `"speaker perangkat Android TV"` → `"speaker perangkat"`; add concise Web callouts for keyboard input, audio unlock, 5 MB / 3-slot Slideshow limit, Imam picker `▲`/`▼` scroll, & in-app Reset vs. Site Data wipe | `REQ-006` |
| `panduan.html` | `#menu-tentang-aplikasi` (`L3254`) | `Versi: 1.2.2 (build 5)` | Update to drift-proof `Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3` | `REQ-007`, `D-002` |
| `panduan.html` | `#faq` (`L3310-3491`, switched to `section-mkt-alt`) | 5 Android/touch-only FAQs (`section-mkt`) | Fix FAQ 1 (`Escape` Web vs Android TV) & FAQ 3 (PIN reset via browser Site Data); add FAQ 6 (Web offline PWA) & FAQ 7 (Web alarm audio unlock) | `REQ-008`, `CON-005` |
| `panduan.html` | `#support` & Footer (`L3504-3578`) | Support Email, Play Store, Footer | Add `WEB_CTA_LABEL` CTA in `#support` and `WEB_NAV_LABEL` link in Footer | `REQ-004`, `REQ-001` |

### 4.2 Database Schema / Persistence Models & Migration Strategy
*Not applicable — `landingpage/` has zero databases or client storage mutations (`CON-001`, `CON-002`).*

### 4.3 Error Contract, Idempotency & 5 UI States Matrix (Static Web Surface)

Because `landingpage/` renders static HTML/CSS enhanced progressively by `main.js` and Bootstrap JS:

| UI State | `index.html` Behavior | `panduan.html` Behavior | Accessibility & Fallback |
| :--- | :--- | :--- | :--- |
| **Loading** | Instant static HTML paint; Hero `standby.png` uses `loading="eager" width="1920" height="1080"` (`CLS = 0`); gallery screenshots use `loading="lazy"`. | Instant static HTML paint; `standby.png` in `#ringkasan` eager, guide screenshots lazy with explicit dimensions. | Zero render-blocking custom JS at `<head>` (scripts loaded at bottom of `<body>`). |
| **Empty** | N/A (all sections statically populated). | Accordion FAQ items collapsed by default (`class="accordion-collapse collapse"`). | `aria-expanded="false"` synced cleanly by Bootstrap Collapse. |
| **Error / Degraded (JS or CDN offline)** | If `main.js` or JS is disabled, all anchor links (`#fitur`, `#cara-kerja`, `panduan.html`, `WEB_PWA_URL`, `PLAY_STORE_URL`) remain 100% navigable native HTML `<a>` tags; `#footer-year` falls back to static `2026`. | Native `#anchor` TOC links and `#versi-web` / `#menu-*` sections remain readable without JS. | All icons marked `aria-hidden="true"` so screen readers announce readable link/button text. |
| **Partial (Mobile / Tablet Viewports)** | Navbar collapses into hamburger menu (`#navbarMenu`); Hero buttons (`Play Store`, `Buka Versi Web`, `Lihat Fitur`) wrap cleanly via `d-flex flex-wrap gap-3`; 3-col cards stack to 1-col (`col-md-4` / `row-cols-1`). | TOC grid stacks `1 → 2 → 3` columns (`row-cols-1 row-cols-md-2 row-cols-lg-3`); platform cards stack cleanly; callout padding tightens at `< 768px` (`styles.css:547-552`). | Minimum touch target height maintained by Bootstrap `.btn` / `.nav-link` / `.accordion-button`. |
| **Populated (Desktop Ideal State)** | Gold primary Play Store CTA + Outline Web PWA CTA clearly contrasted (`--mkt-gold` vs `--mkt-light-teal` on `--mkt-dark-bg`); sticky navbar blur activates on scroll (`> 60px`). | Clear 3-platform badge chips, scannable `#versi-web` cards, accurate Web/Android TV callouts, and interactive FAQ accordions. | Semantic landmarks (`<nav>`, `<section aria-label>`, `<footer>`), visible `:focus` rings, `rel="noopener noreferrer"` on all `target="_blank"` links. |

### 4.4 Observability, Telemetry & SLIs (Static Web Surface)
- **Zero Client Analytics / Tracking Scripts on `landingpage/`:** Preserve privacy-first static delivery (no Google Analytics, cookies, or third-party trackers added to `index.html` or `panduan.html`).
- **SLIs & Quality Signals:** Zero browser console errors/warnings on load, zero broken `#anchor` links or 404 assets, `CLS = 0` via explicit `width`/`height` attributes on every `<img>`, and zero horizontal overflow across `375px`, `768px`, `1024px`, and `1440px` viewports.

---

## 5. Clean Architecture Seams & Component Boundaries

```text
landingpage/  [Standalone Static Web Surface — Zero Build Pipeline]
├── index.html                    # Marketing landing page (Option A: Play Store primary + Web PWA shortcuts)
├── panduan.html                  # DKM user guide (3 modes: Android TV, Web PWA, Touchscreen + #versi-web)
├── assets/
│   ├── css/styles.css            # Single source of truth for CSS tokens (--mkt-*) & component classes
│   ├── js/main.js                # Progressive enhancement (navbar scroll, smooth anchor scroll, footer year)
│   └── img/                      # Unmodified static logo, favicons, and 24 screenshots
└── [ZERO coupling to lib/, web/, android/, or pubspec.yaml]
```

- **CSS Token Boundary (`landingpage/assets/css/styles.css`):** Do not introduce inline `<style>` blocks or duplicate hex colors in HTML when an existing CSS variable or `.guide-*` / `.card-mkt` / `.btn-mkt-*` class exists (`[VERIFIED: styles.css:438-483]`).
- **JS Boundary (`landingpage/assets/js/main.js`):** Preserve progressive enhancement; existing `initSmoothScroll()` (`[VERIFIED: main.js:33-54]`) automatically handles any new internal `#versi-web` anchor links in `panduan.html`, while external `https://...` links bypass `#` interception cleanly.

---

## 6. Acceptance Criteria (Given-When-Then)

- **AC-001 (Option A Positioning & Web PWA Shortcuts — `REQ-001`, `CON-003`):**  
  *Given* a visitor opens `landingpage/index.html` or `landingpage/panduan.html`,  
  *When* inspecting the Navbar, Hero/Intro, How-It-Works (`#cara-kerja`), Bottom/Support CTA, and Footer,  
  *Then* `Download di Google Play` remains the primary Gold button (`btn-mkt-primary`), AND every designated surface provides a working shortcut (`Versi Web` / `Buka Versi Web`) to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` with `target="_blank" rel="noopener noreferrer"`, while `<link rel="canonical">` remains `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/` (and `.../panduan.html`).

- **AC-002 (Multi-Platform SEO & Marketing Copy — `REQ-002`, `CON-004`):**  
  *Given* `landingpage/index.html` `<head>` metadata and body copy (`Hero`, `#kenapa`, `#fitur`, Bottom CTA),  
  *When* reviewing titles, descriptions, keywords, and feature cards,  
  *Then* Android TV, Web Browser / Smart TV (PWA), mouse/keyboard/cursor-mode navigation, and 100% offline operation are accurately represented using `CONTEXT.md` canonical Indonesian terminology.

- **AC-003 (Dual-Path Onboarding in `#cara-kerja` — `REQ-003`):**  
  *Given* a DKM administrator reads `#cara-kerja` in `landingpage/index.html`,  
  *When* viewing Step 1 and Step 2,  
  *Then* Step 1 clearly differentiates Path A (*Pasang di Android TV via Google Play*) and Path B (*Buka langsung Versi Web di Browser & instal sebagai PWA*), with a clickable link to the Web PWA URL.

- **AC-004 (Dedicated `#versi-web` Guide, Ordered TOC & 3-Mode Intro — `REQ-004`, `CON-004`, `D-004`):**  
  *Given* a user opens `landingpage/panduan.html`,  
  *When* reading the intro badges, Daftar Isi (`#ringkasan`), and `#versi-web`,  
  *Then* **Browser Web / Smart TV (PWA)** is listed alongside Android TV and HP/Tablet, Daftar Isi places `#versi-web` at slot 6 (right before `#faq` at slot 7) inside a `.justify-content-center` grid, and `#versi-web` accurately explains offline PWA installation, silent reload updates, Fullscreen + 16:9 + portrait guidance, IndexedDB local browser storage warning + Private Mode recovery, and browser audio unlock + Chromium kiosk `--autoplay-policy=no-user-gesture-required`.

- **AC-005 (Web `Escape` Key, Setup Wizard, PIN & Cursor-Mode Navigation Accuracy — `REQ-005`, `CON-004`):**  
  *Given* a Web operator reads `#akses-settings`, `#navigasi-menu`, `#setup-awal`, and `#keamanan-pin` in `landingpage/panduan.html`,  
  *When* following instructions for setup, PIN verification, opening Settings, and navigating menus,  
  *Then* `#akses-settings` instructs Web users to press `Enter` or click the screen → ⚙ (5s auto-hide, alongside Fullscreen icon) and warns that `Escape` does NOT open Settings on the Web main screen (`flutter-web-pwa-spec.md D-008`), `#navigasi-menu` documents mouse/drag scrolling, keyboard navigation, and Smart TV cursor-mode `▲`/`▼` scroll buttons, `#setup-awal` notes Web Step 1 storage notice + mouse click + Step 3 city-picker `▲`/`▼` scroll buttons, and `#keamanan-pin` notes keyboard PIN entry + `Escape` back.

- **AC-006 (Menu Section Web Callouts & 5 MB Slideshow Limit — `REQ-006`, `CON-004`):**  
  *Given* a DKM operator reads `#menu-identitas-masjid`, `#menu-alarm-tanda-waktu`, `#menu-running-text`, `#menu-slideshow-pengumuman`, `#menu-jadwal-imam`, and `#menu-reset-data` in `landingpage/panduan.html`,  
  *When* checking device-specific caveats,  
  *Then* audio output no longer claims Android TV speaker exclusively, `#menu-slideshow-pengumuman` explicitly states the **3 slots**, **5 MB (`5,242,880` bytes) per-slot limit**, and IndexedDB browser storage on Web, `#menu-jadwal-imam` notes cursor-mode `▲`/`▼` picker scroll controls, and `#menu-reset-data` contrasts the in-app **Reset** button with clearing **Browser Site Data**.

- **AC-007 (Version Drift Resolved — `REQ-007`, `D-002`):**  
  *Given* `#menu-tentang-aplikasi` in `landingpage/panduan.html`,  
  *When* inspecting the displayed version description,  
  *Then* stale `1.2.2 (build 5)` is removed and replaced with drift-proof illustrative copy (`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`, matching `about_section.dart:172` and `ARCHITECTURE.md:22`).

- **AC-008 (Web-Accurate FAQ & PIN Recovery — `REQ-008`):**  
  *Given* `#faq` in `landingpage/panduan.html`,  
  *When* reading FAQ 1, FAQ 3, and the new Web FAQs,  
  *Then* FAQ 1 accurately contrasts Android TV `Escape (Back)` vs. Web `Enter`/click → ⚙, FAQ 3 provides both Android *Hapus Data* and Web browser *Site Data* PIN recovery steps, and dedicated FAQ items cover Web offline PWA operation and browser alarm audio unlock.

- **AC-009 (Static Integrity, Alternating Rhythm, Anchor Completeness & Zero App Regression — `CON-001`, `CON-002`, `CON-005`):**  
  *Given* all edits are confined to `landingpage/`,  
  *When* running HTML link/anchor verification, responsive layout checks (`375px`, `768px`, `1024px`, `1440px`), and `git status` / `dart analyze` / `flutter test --reporter=expanded`,  
  *Then* every `#anchor` resolves to a valid `id`, consecutive sections alternate `.section-mkt` / `.section-mkt-alt` cleanly, zero `target="_blank"` links lack `rel="noopener noreferrer"`, zero horizontal overflow occurs, and `lib/` / `test/` / `web/` remain untouched with 100% passing Flutter checks.

---

### 6.1 Value Sourcing & Positive Input Coverage Table

| Required Output / Displayed Value | AC Ref | Named Source (`File:Line` / `Config` / `Derived`) | Boundary / Edge Variation |
| :--- | :---: | :--- | :--- |
| `WEB_PWA_URL` (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) | `AC-001`, `AC-003`, `AC-004` | Config: `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18,76]` | Trailing slash preserved; `target="_blank" rel="noopener noreferrer"` on every link |
| `PLAY_STORE_URL` (`https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv`) | `AC-001`, `AC-003` | Existing: `[VERIFIED: landingpage/index.html:161]` | Unchanged primary Gold CTA across Navbar, Hero, Bottom CTA |
| `LANDING_CANONICAL_URL` / `GUIDE_CANONICAL_URL` | `AC-001`, `AC-009` | Existing: `[VERIFIED: landingpage/index.html:26]`, `[VERIFIED: landingpage/panduan.html:23]` | Unchanged (distinct from `WEB_PWA_URL`) |
| `CURRENT_APP_VERSION_EXAMPLE` (`contoh: 1.4.4 · Build 15`) | `AC-007` | Derived from `pubspec.yaml:19` (`1.4.4+15`) & `[VERIFIED: about_section.dart:172]` | Illustrative drift-proof wording replaces stale `1.2.2 (build 5)` at `panduan.html:3254` (`D-002`) |
| `SETTINGS_ICON_AUTOHIDE_SEC` (`5` detik) | `AC-005` | Code: `Timer(const Duration(seconds: 5), ...)` `[VERIFIED: main_display_page.dart:121]` | Applies to top-right Settings & Fullscreen circular icons |
| `MAX_SLIDESHOW_SLOTS` (`3`) & `WEB_SLIDESHOW_MAX_MB` (`5 MB`) | `AC-006` | Schema & Config: `CHECK (slot_index BETWEEN 1 AND 3)` + `MAX_WEB_SLIDESHOW_BYTES = 5,242,880` `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:48,125]` | 3 slots max on both platforms; 5 MB/slot cap specific to Web IndexedDB |
| Web `Escape` Key Semantics | `AC-005`, `AC-008` | Code: `[VERIFIED: lib/presentation/pages/main_display_page.dart:195-202]`, `[VERIFIED: pin_gate_page.dart:70-72]`, `[VERIFIED: settings_menu_page.dart:103-105]` | Main screen ignores `Escape` on Web; PIN/Settings pops on `Escape` |
| Web Audio Unlock Copy (`"Klik layar untuk mengaktifkan suara alarm"`) | `AC-004`, `AC-008` | Code: `[VERIFIED: lib/presentation/widgets/web_audio_unlock_banner.dart:76]` | Hidden once clicked/key-pressed or if alerts OFF |
| Chromium Kiosk Flag (`--autoplay-policy=no-user-gesture-required`) | `AC-004` | Guide: `[VERIFIED: docs/how-to/flutter-web-pwa-guide.md:117]` | Optional for unattended mosque Mini-PC/Raspberry Pi |
| Footer Copyright Year (`#footer-year`) | `AC-009` | Runtime JS: `new Date().getFullYear()` `[VERIFIED: landingpage/assets/js/main.js:62]` | Static fallback `2026` in HTML if JS disabled |

---

## 7. Testing Strategy & Verification Bounds

Because `landingpage/` is a static HTML/CSS/JS site with zero Dart code changes:
- **Verification Seams:**
  1. **Static HTML & Integrity Checks (PowerShell / Python script or HTML parser):**
     - Assert every `href="#<id>"` in `index.html` and `panduan.html` matches an `id="<id>"` in the respective file.
     - Assert every `target="_blank"` anchor includes `rel="noopener noreferrer"`.
     - Assert all references to `miqotul-khoir-tv-masjid-web/` match the exact canonical URL (`WEB_PWA_URL`), and `rel="canonical"` remains `.../miqotul-khoir-tv-masjid/`.
     - Assert zero occurrences of stale `1.2.2 (build 5)` remain in `panduan.html`.
     - Assert `git diff --name-only` touches strictly files inside `landingpage/` (plus SDLC docs).
  2. **Browser / Responsive Visual Inspection (`python -m http.server` / local static preview):**
     - Verify `index.html` and `panduan.html` at `375×812` (mobile), `768×1024` (tablet), `1024×768` (compact laptop navbar fit check), and `1440×900` (desktop): zero horizontal scrollbar, clean wrapping of Hero dual CTAs, working FAQ accordions, alternating `.section-mkt` / `.section-mkt-alt` backgrounds, and working `#anchor` smooth scroll + mobile menu collapse.
  3. **Repository Baseline Confirmation:**
     - Confirm `dart analyze` and `flutter test --reporter=expanded` remain untouched/green (`CON-001`).

---

## 8. Architectural Decision Records (ADRs)

- **No New ADR Required:** Updating static HTML/CSS/JS pages under `landingpage/` is a completely reversible content/UI update within an auxiliary folder (`CON-001`, `CON-002`) and introduces zero architectural coupling or irreversible infrastructure commitments.
- **Referenced Accepted ADRs:**
  - [ADR-0004: CanvasKit JS Build & Local GitHub Pages Release](../adr/0004-github-pages-canvaskit-local-release.md) — defines the canonical GitHub Pages Web PWA target URL linked from `landingpage/`.
