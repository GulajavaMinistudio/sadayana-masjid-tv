# 🔭 Project Discovery Draft: Landing Page & User Guide Update for Web PWA Support

**Document Type:** Phase 0 Discovery Draft  
**Target Repository:** `sadayana-masjid-tv` (`landingpage/`)  
**Status:** **Approved for Spec**  
**Architect:** Veteran Principal Fullstack Engineer  

---
<!-- markdownlint-disable -->

## 1. Problem Statement & Business Opportunity (Getting Acquainted)

*Pólya Heuristic: Familiarity and Conception (Pólya, 1945, p. 33). Understand the problem as a whole, its primary purpose, and its overarching value.*

- **The Problem:** The public marketing and documentation site under `landingpage/` (`index.html` and `panduan.html`) currently presents **Miqotul Khoir TV (MKT)** exclusively as a Google Play **Android TV** (and Android tablet/phone) application `[VERIFIED: landingpage/index.html:8-20,160-222,844]` `[VERIFIED: landingpage/panduan.html:203-260]`. Meanwhile, the Flutter codebase has now shipped full **Offline-First Web PWA support** deployed at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18]` `[VERIFIED: docs/ARCHITECTURE.md:22]` as well as **Smart TV Cursor-Mode & Scroll Ergonomics** `[VERIFIED: docs/spec/tv-cursor-scroll-ergonomics-spec.md:16-21]`. As a result:
  1. Visitors (DKM administrators, mosque technicians, prospective users) have **zero visibility or entry point** to launch the Web / PWA version directly from the landing page.
  2. `panduan.html` contains **factually outdated or platform-contradictory instructions** for Web users—most critically claiming `Escape (Back)` opens Settings on the main display `[VERIFIED: landingpage/panduan.html:548,3352]`, omitting Web audio autoplay unlock (`WebAudioUnlockBanner`), omitting Fullscreen toggle, omitting the 5 MB Slideshow upload cap, omitting browser-storage volatility (`WebStorageNotice`), omitting Smart TV cursor-mode `▲`/`▼` scroll controls, and giving Android-only PIN recovery instructions `[VERIFIED: landingpage/panduan.html:3412-3417]`.
  3. `panduan.html` also carries **pre-existing version drift**: it displays `Versi: 1.2.2 (build 5)` `[VERIFIED: landingpage/panduan.html:3254]` while the application is at `1.4.4+15` `[VERIFIED: pubspec.yaml:19]`.
- **Business Value & Why Now:**
  - **Zero-Friction Adoption & Instant Demo:** Mosques using non-Android Smart TVs (WebOS, Tizen, Vidaa), Mini-PCs, Raspberry Pi, laptops, or evaluators who want to preview MKT immediately before installing on an Android TV can launch the Web PWA in one click (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`).
  - **Reduced DKM Support Burden:** Accurate Web PWA guidance (audio unlock prompt, fullscreen/landscape usage, browser storage persistence warning, PIN reset via browser site data, and cursor scroll buttons) prevents predictable user confusion.
- **Target Persona & Users:**
  - **Primary:** DKM (*Dewan Kemakmuran Masjid*) administrators and mosque IT operators evaluating or setting up MKT on Android TV, Smart TV browsers, or Mini-PCs/laptops.
  - **Secondary:** Evaluators/donors/masjid visitors checking the app features and trying the live Web version.

### 1.1 Anti-"Yes-Man" Premise Critique & Failure Inversion

- **Problem vs. Solution Check:** This is purely a **static content, UX positioning, and user documentation** update inside `landingpage/`—not an application feature change. We MUST NOT over-engineer `landingpage/` with a build pipeline, React/Next.js migration, or duplicate developer deployment docs (deployment belongs in `docs/how-to/flutter-web-pwa-guide.md`, not the public DKM landing page).
- **Inversion ("Why Might This Fail?"):**
  1. **Positioning & Audience Confusion:** If the landing page elevates the Web PWA without clarifying *when* to use Android TV vs. Web PWA, DKM operators might assume Web requires a cloud server, or run the Web PWA on a shared browser that gets its site data cleared (losing mosque settings and Slideshow Announcement images), or fail to unlock browser audio autoplay and blame the app for silent alarms.
  2. **Monolith Fatigue in `panduan.html`:** `panduan.html` is already a `3,601`-line (`143.5 KB`) single HTML file `[VERIFIED: landingpage/panduan.html:1-3601]`. Scattering minor Web caveats across all 15 menu sections inconsistently will bloat the file further and increase maintenance drift.
  3. **Canonical / Cross-Site Link Confusion:** The landing page lives at `/miqotul-khoir-tv-masjid/` `[VERIFIED: landingpage/index.html:26]` while the Web PWA app lives at `/miqotul-khoir-tv-masjid-web/` `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18]`. Ambiguous CTA labels (e.g., *"Buka Aplikasi"* without clarifying *"Buka Versi Web (Browser)"*) could confuse users expecting an APK download.
- **Simpler Alternative (20% Effort / 80% Value):** Keep the exact existing Bootstrap 5.3.8 static architecture (`index.html`, `panduan.html`, `styles.css`, `main.js`). Add a clear secondary platform entry point (**"Buka Versi Web / PWA"**) across `index.html`, and add a dedicated, self-contained **"Penggunaan di Browser Web (PWA)"** section + targeted deltas in `panduan.html` (plus fixing the stale version string and Web-contradictory FAQ/Escape/audio notes).

---

## 2. The Unknown, Known Data, and Operational Bounds

*Pólya Heuristic: Isolate the principal parts of the problem: What is the unknown? What are the data? What is the condition?*

| Element | Description |
| :--- | :--- |
| **The Unknown** | The exact information architecture, copy, platform-positioning hierarchy, UI components, and documentation updates needed in `landingpage/index.html` and `landingpage/panduan.html` so both **Android TV** and **Web PWA** users receive accurate, non-conflicting guidance without diluting the Android TV primary experience. |
| **Known Data** | • Existing static site: `landingpage/index.html` (918 lines), `landingpage/panduan.html` (3,601 lines), `landingpage/assets/css/styles.css` (553 lines), `landingpage/assets/js/main.js` (63 lines), 24 screenshots (`8` root + `16` guide) `[VERIFIED: landingpage/assets/img/screenshots/README.md:6-44]`.<br>• Shipped Web PWA spec & implementation: `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`, Offline-First Service Worker (`web/sw.js`), IndexedDB SQLite WASM (`sqflite_common_ffi_web` v12), `WebAudioUnlockBanner`, `WebStorageNotice`, `WebViewportFrame` (16:9 letterbox), `WebPortraitGuidanceOverlay`, Fullscreen toggle, 5 MB Slideshow cap, Web `Escape` key guard (`D-008`), and Smart TV cursor-mode `▲`/`▼` scroll buttons (`TvScrollableArea`) `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18,88-125]` `[VERIFIED: docs/spec/tv-cursor-scroll-ergonomics-spec.md:16-21]`.<br>• Current app version: `1.4.4+15` `[VERIFIED: pubspec.yaml:19]`.<br>• Canonical repo architecture map: `docs/ARCHITECTURE.md` (already updated `2026-12-10` `[VERIFIED: docs/ARCHITECTURE.md:4]`). |
| **The Conditions & Invariants** | • **Zero App Code Impact:** Changes must stay strictly within `landingpage/` (zero Dart/Flutter test or APK regressions).<br>• **Zero Build Pipeline:** `landingpage/` uses pure static HTML/CSS/JS + Bootstrap 5.3.8 CDN + Bootstrap Icons 1.13.1 CDN `[VERIFIED: landingpage/index.html:88-98]` — no bundler or framework introduced.<br>• **Brand & Theme Consistency:** Reuse `:root` CSS variables (`--mkt-deep-teal`, `--mkt-primary-teal`, `--mkt-gold`, etc.) in `landingpage/assets/css/styles.css` `[VERIFIED: landingpage/assets/css/styles.css:7-25]`.<br>• **Ubiquitous Language Compliance:** Respect `CONTEXT.md` terminology (`Adzan`, `Iqomah`, `Pre-Adzan`, `Sholat`, `Ihtiyat`, `Standby`, `Slideshow Announcement` / `Slideshow Pengumuman`, `Imam Schedule` / `Jadwal Imam`, `DKM`, `Kemenag SIHAT`, `Jum'at`, `Running Text`, `Treasury` / `Kas Masjid`) `[VERIFIED: CONTEXT.md:5-91]`.<br>• **Accurate Web Behavioral Truth:** Every documented Web behavior (offline capability, `Escape` key, audio unlock, browser storage volatility, 5 MB slideshow cap, kiosk flag) MUST match actual implemented behavior in `lib/` and `web/`. |

---

## 3. Codebase Exploration & Architectural Critique

*Pólya Heuristic: Decomposing and Recombining (p. 75) & Analogy (p. 37). Examine existing components, critique architectural debt, and look for analogous solutions.*

### 3.1 Existing Topography Analysis

- **Relevant Directories & Modules (`landingpage/`):**
  - `landingpage/index.html` (918 lines): Single-page marketing site with sticky navbar, Hero + 16:9 TV mockup (`standby.png`), "Kenapa MKTV?" (3 cards), "Fitur Lengkap" (12 cards), "Tampilan Aplikasi" (8 screenshots), "Cara Pasang & Gunakan" (3 steps + link to `panduan.html`), CTA Akhir, and Footer `[VERIFIED: landingpage/index.html:108-911]`.
  - `landingpage/panduan.html` (3,601 lines): Comprehensive DKM user guide with sticky navbar, Ringkasan + Daftar Isi (6 TOC cards), `#akses-settings`, `#navigasi-menu`, `#setup-awal` (4 wizard steps), `#keamanan-pin`, `#menu-settings` (15 category references with screenshots), `#faq` (5 accordions), Support CTA, and Footer `[VERIFIED: landingpage/panduan.html:107-3595]`.
  - `landingpage/assets/css/styles.css` (553 lines): Clean CSS token architecture (`--mkt-*`) with reusable `.card-mkt`, `.btn-mkt-primary`, `.btn-mkt-outline`, `.badge-mkt`, `.badge-mkt-gold`, `.guide-callout`, `.guide-callout-warn`, `.tv-frame` `[VERIFIED: landingpage/assets/css/styles.css:149-450]`.
  - `landingpage/assets/js/main.js` (63 lines): Navbar scroll blur, smooth anchor scroll with mobile menu collapse, dynamic footer copyright year `[VERIFIED: landingpage/assets/js/main.js:11-63]`.
- **Gap & Content Audit (Current `landingpage/` vs. Shipped Web PWA):**

| Surface | Current State `[VERIFIED]` | Drift / Gap Against Web PWA & Current App |
| :--- | :--- | :--- |
| **`index.html` SEO & Meta** (`L8-60`) | Title, description, keywords mention *only* `untuk Android TV` | Misses Web / Smart TV browser / PWA discoverability (`jam masjid digital web`, `jadwal sholat browser offline`) |
| **`index.html` Navbar & Hero** (`L160-222`) | Badges: `100% Offline`, `Kemenag SIHAT`, `Tersedia di Google Play`. Copy: *"...untuk Android TV"*. Primary CTA: `Download di Google Play` | No badge/mention of `Versi Web (PWA)` and no `Buka Versi Web` CTA linking to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` |
| **`index.html` "Kenapa?" & "Fitur"** (`L308-311, 424-428`) | Mentions *"layar besar Android TV"* and *"Navigasi Remote TV (D-Pad)"* only | Misses multi-device reach (Smart TV browser, Mini-PC, laptop via PWA) and cursor/mouse/keyboard support (`AppScrollBehavior`, `TvScrollableArea`) |
| **`index.html` "Cara Pasang"** (`L745-798`) | 3 steps assume Play Store install on Android TV (`Pasang di Android TV` → `Setup` → `Tampil Otomatis`) | Needs dual-path clarity: **Android TV (Google Play)** *or* **Browser / Smart TV (Buka Web PWA & Install sebagai Aplikasi)** |
| **`index.html` CTA Akhir & Footer** (`L824-895`) | *"Cukup Android TV..."*, *"Tersedia gratis di Google Play Store • Android TV 7.0+"*, Footer has `Google Play` only | Needs Web PWA URL access alongside Google Play link |
| **`panduan.html` Badges & Intro** (`L203-260`) | Two modes only: `Android TV dengan remote` & `HP / tablet layar sentuh` | Must recognize **3rd mode: Browser Web / Smart TV (PWA)** (desktop/laptop/mini-PC/Smart TV browser) |
| **`panduan.html` `#akses-settings`** (`L548, 571-627`) | Lists `Back / Escape` as opening Settings on remote/keyboard `[L548]` | **Contradicts `D-008` `[VERIFIED: lib/presentation/pages/main_display_page.dart:195-202]`:** On Web, `Escape` on `MainDisplayPage` does NOT open Settings (to avoid colliding with exiting browser Fullscreen); use `Enter` or click screen → Gear icon. Also misses **Fullscreen icon** alongside Gear icon on Web `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:105]` |
| **`panduan.html` `#navigasi-menu`** (`L730-800`) | Covers D-Pad arrows and touch taps only | Misses Web keyboard (`Tab`/`Arrow`/`Enter`/`Escape` to close Settings), pointer drag scrolling, and Smart TV Cursor-Mode `▲`/`▼` buttons `[VERIFIED: docs/spec/tv-cursor-scroll-ergonomics-spec.md:19-21]` |
| **`panduan.html` `#menu-alarm-tanda-waktu`** (`L2223`) | Mentions `speaker perangkat Android TV` | Misses Web browser autoplay block + `WebAudioUnlockBanner` (*"Klik layar untuk mengaktifkan suara alarm"*) `[VERIFIED: lib/presentation/widgets/web_audio_unlock_banner.dart:76]` & optional Chromium kiosk flag |
| **`panduan.html` `#menu-slideshow-pengumuman`** (`L2790-2820`) | No mention of file size ceiling or storage medium on Web | On Web, images are stored in IndexedDB (`slideshow_image_blobs`) with a hard **5 MB (`5,242,880` bytes) per-slot limit** `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:125]` |
| **`panduan.html` `#menu-reset-data` & Setup** (`L930-980, 3160-3197`) | No mention of browser profile storage volatility | Misses Web storage notice (`WebStorageNotice`: clearing browser site data wipes settings & slideshow images) `[VERIFIED: lib/presentation/widgets/web_storage_notice.dart:16-18]` |
| **`panduan.html` `#menu-tentang-aplikasi`** (`L3254`) | Hardcoded stale `Versi: 1.2.2 (build 5)` | App is currently `1.4.4+15` `[VERIFIED: pubspec.yaml:19]` |
| **`panduan.html` `#faq`** (`L3339-3422`) | FAQ 1 says `Escape (Back)` opens settings; FAQ 3 (`Lupa PIN`) gives Android-only path (`Pengaturan Android -> Aplikasi -> Hapus Data`) | Needs Web-accurate answers: `Escape` behavior on Web, how to reset forgotten PIN on Web (clear browser Site Data / IndexedDB for `gulajavaministudio.github.io`), offline PWA reload, and audio muted on Web |

- **Architectural Debt & Seam Vulnerabilities in `landingpage/`:**
  1. **Duplicated Chrome & Hardcoded Version Literals:** Navbar, Footer, and CTA sections are copy-pasted across `index.html` and `panduan.html`, and `panduan.html:3254` hardcodes `1.2.2 (build 5)` manually.
  2. **Heavy Uncompressed Logo Asset:** `landingpage/assets/img/logo-mktv.png` is `2.45 MB` `[VERIFIED: file listing]` even though it is rendered at `36×36` and `28×28` px `[VERIFIED: landingpage/index.html:121-122,864-865]`. (Optimizing image assets is an orthogonal improvement that can be kept out of scope or noted as optional follow-up.)
  3. **Canonical URL Target:** `landingpage/index.html:26` and `landingpage/panduan.html:23` point to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/` — must remain intact, while outbound links to the Web PWA target `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`.

### 3.2 Analogous Solutions & Prior Art

- **Internal Analogies:**
  - `docs/how-to/flutter-web-pwa-guide.md` already documents the exact Web PWA operational behaviors (subpath URL, offline SW reload, `WebStorageUnavailableException`, 5 MB slideshow cap, `WebAudioUnlockBanner`, `WebPortraitGuidanceOverlay`, `Escape` semantics, `--autoplay-policy=no-user-gesture-required`) `[VERIFIED: docs/how-to/flutter-web-pwa-guide.md:112-150]` — serving as a verified factual source that must be translated into **plain, non-jargon Indonesian DKM prose** for `landingpage/`.
  - `landingpage/panduan.html` already uses `.guide-callout` and `.guide-callout-warn` and two-column platform cards (`Android TV / Remote` vs `HP / Tablet Touchscreen`) `[VERIFIED: landingpage/panduan.html:494-627]` — an established visual pattern we can cleanly extend for Web/Browser without inventing new CSS frameworks.
- **External Analogies:** Dual-distribution utility sites (e.g., native TV/mobile app + zero-install Web PWA companion) highlight the native app for permanent dedicated hardware while offering an immediate **"Buka Versi Web"** CTA + short **"Pakai di Browser / Smart TV"** comparison/guide card.

---

## 4. Candidate Architectures & Trade-Off Matrix

*Pólya Heuristic: The Inventor's Paradox (p. 121) — Evaluate whether a more general architectural abstraction provides a cleaner, more maintainable solution than narrow ad-hoc modifications.*

| Dimension | Option A: Minimal Patch (Links Only) | Option B: Dual-Platform Landing + Modular Web PWA Guide Section | Option C: Full Site Rebuild (SSG / Shared Partials + Interactive Demo Embed) |
| :--- | :--- | :--- | :--- |
| **Summary** | Add a "Buka Versi Web" button in Hero/Footer of `index.html` and 1 FAQ item in `panduan.html`. | Keep pure static Bootstrap 5.3.8 HTML/CSS/JS; update `index.html` positioning, Hero/Features/How-It-Works/CTA/Footer/SEO for Android TV + Web PWA; add a dedicated `#versi-web` section in `panduan.html` plus targeted Web callouts in affected sections (`#akses-settings`, `#navigasi-menu`, `#menu-alarm-tanda-waktu`, `#menu-slideshow-pengumuman`, `#menu-reset-data`, `#menu-tentang-aplikasi`, `#faq`). | Introduce Vite/Astro/Eleventy or iframe embed of the Web PWA inside `landingpage/` to eliminate navbar/footer duplication and show a live preview. |
| **Structure & Maintainability** | Leaves `panduan.html` with factual bugs (`Escape` key, Android-only PIN reset, stale `1.2.2`, silent Web audio confusion). | Cleanly separates Web-specific behaviors into one scannable `#versi-web` section + concise callouts where behavior diverges, preserving existing CSS tokens and zero build tools. | High tooling overhead for a 2-page static site; iframe embedding CanvasKit Flutter WASM (~15–18 MB) on the landing page would severely degrade LCP/Core Web Vitals. |
| **Complexity & Risk** | Very low effort; **high UX confusion risk**. | Moderate, well-bounded effort; **low technical risk**, zero build dependencies. | High complexity, introduces Node/build toolchain into a Flutter repo. |
| **Reversibility (Two-Way Door?)** | Trivial | Easy (`git diff` across 2–3 static files) | Hard to revert once build toolchain is introduced |
| **Recommendation** | Rejected (incomplete & leaves contradictory docs) | **[RECOMMENDED]** | Rejected (over-engineered & hurts landing page load speed) |

---

## 5. Technical Feasibility Spikes & Open Risks

*Pólya Heuristic: Auxiliary Problem (p. 50). Can we introduce an easier, temporary stepping stone or prototype to resolve high-risk unknowns?*

- **Technical Unknown 1 — Live Web PWA URL Availability & Redirect Behavior:**
  - **Spike / Verification:** Confirm `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` is live (or ready to be published from `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`) before deploying updated `landingpage/` links, and decide whether outbound Web CTA opens in a new tab (`target="_blank" rel="noopener noreferrer"`).
  - **Findings:** Verified canonical URL and `--base-href "/miqotul-khoir-tv-masjid-web/"` in `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:18,75-77]`.
- **Technical Unknown 2 — Visual Asset / Screenshot Coverage for Web Mode:**
  - **Spike / Verification:** Check if `landingpage/` needs a new Web-specific screenshot (e.g., Web browser frame showing Fullscreen button or `WebAudioUnlockBanner`) or if existing 16:9 app screenshots (`standby.png`, `settings.png`, etc.) remain accurate because the Web UI renders the identical 16:9 `1920×1080` canvas `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:103]`.
  - **Findings:** Visual parity is identical inside the 16:9 canvas `[VERIFIED: docs/spec/flutter-web-pwa-spec.md:241]`; existing screenshots remain valid, with an optional browser-frame/icon callout if desired later.
- **Technical Unknown 3 — `panduan.html` Version Maintenance (`1.2.2` vs `1.4.4+15`):**
  - **Findings:** `panduan.html:3254` currently states `1.2.2 (build 5)` while `pubspec.yaml:19` is `1.4.4+15`. Either update to `1.4.4 (build 15)` or rephrase the guide copy generically (e.g., *"Menampilkan nomor versi aplikasi aktif, contoh: `1.4.4 (build 15)` · Lisensi GPL v3"*) so minor releases don't immediately make `panduan.html` inaccurate.

---

## 6. Strategic Recommendation & Handoff to Specification

- **Selected Architectural Path:** **Option B (Dual-Platform Positioning + Modular Web PWA Guide Section)** — keep `landingpage/` 100% static HTML/CSS/JS, position **Android TV (Google Play)** as the primary Gold CTA and **Versi Web PWA (Browser / Smart TV / Mini-PC)** (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) as the companion Outline CTA and direct shortcut across key navigation/conversion surfaces (`index.html` Hero, How-It-Works, Bottom CTA, Footer, and optional Navbar link; plus `panduan.html` Web section, Support CTA, and Footer), and update `panduan.html` with a dedicated Web PWA guide section + surgical corrections to `Escape`, audio unlock, 5 MB slideshow limit, browser storage volatility, cursor scroll arrows, PIN recovery, and stale version `1.2.2`.
- **Owner-Confirmed Positioning Decisions (`2026-12-10`):**
  1. **Product Positioning Hierarchy (Option A Confirmed):** Google Play (`Android TV`) remains the **primary Gold CTA** for permanent 24/7 mosque installations, paired with a companion **"Buka Versi Web (PWA)"** outline CTA and explicit shortcuts to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`.
  2. **Open Decisions Deferred to `/to-spec`:** Exact Navbar shortcut placement (text nav-link vs. hero/CTA/footer only), `panduan.html` version label wording (`1.4.4 (build 15)` vs. generic illustrative example), and whether `logo-mktv.png` (`2.45 MB`) compression stays out of scope.
- **Domain Vocabulary Candidates (`CONTEXT.md`):**
  - Existing `CONTEXT.md` already covers all core mosque terms. Candidate terms from Web PWA specs (if needed for future `CONTEXT.md` sync): **Web PWA** (offline-capable browser runtime of MKT), **Cursor Mode** (Smart TV browser pointer mode), **Audio Unlock Banner** (first-gesture audio activation prompt).

### 6.1 Downstream Readiness Checklist (for `/to-prd` or `/to-spec`)
- [x] **The Unknown:** Scope of `index.html` and `panduan.html` updates for Web PWA is clearly bounded.
- [x] **The Data:** Every file in `landingpage/`, shipped Web PWA features (`flutter-web-pwa-spec.md`), cursor scroll features (`tv-cursor-scroll-ergonomics-spec.md`), and exact `pubspec.yaml` version are verified.
- [x] **The Condition:** Pure static HTML/CSS/JS, `CONTEXT.md` terminology, zero Dart code impact, accurate Web behavioral fidelity.
- [x] **Owner Confirmation:** Option A positioning + direct Web PWA shortcuts confirmed (`2026-12-10`); ready for `/to-spec` or `/to-prd`.

### 6.2 Forking Handoff Actions (`/to-prd` or `/to-spec`)
Choose the downstream path matching your project's workflow:

- **Path A (Optional Product Requirements — User Stories & SMART AC):**
  ```text
  /to-prd @docs/discovery/landingpage-web-pwa-update-discovery.md Formulate Product Requirements Document (PRD) detailing user stories and acceptance criteria based on this Discovery Draft.
  ```

- **Path B (Direct Technical Specification — Fast-Track Blueprint):**
  ```text
  /to-spec @docs/discovery/landingpage-web-pwa-update-discovery.md Formulate formal technical specification, content/section blueprint, and acceptance criteria based on this approved Discovery Draft.
  ```
