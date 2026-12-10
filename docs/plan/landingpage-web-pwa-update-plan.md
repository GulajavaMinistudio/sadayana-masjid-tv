---
goal: "Update Static Landing Page and DKM User Guide for Offline-First Web PWA Support"
version: "1.1.1"
date_created: "2026-12-10"
last_updated: "2026-12-10"
status: "Completed" # Owner browser-verified and approved via TASK-015
spec_ref: "docs/spec/landingpage-web-pwa-update-spec.md"
tags: ["polya", "plan", "tracer-bullets", "vertical-slicing", "landingpage", "web-pwa", "static-web"]
---
<!-- markdownlint-disable -->

# Implementation Plan: Landing Page & User Guide Update for Web PWA Support

> [!IMPORTANT]
> **THE PAUSE RULE & VERTICAL SLICING MANDATE:**  
> All tasks in this plan are organized into **Vertical Feature Slices (Tracer Bullets)** delivering independently verifiable, user-visible static web capabilities across `landingpage/index.html` and `landingpage/panduan.html`. Horizontal layer-by-layer slicing is strictly prohibited.  
> After each phase is verified, execution MUST halt for explicit user approval before proceeding to the next phase. Functional code/markup MUST NOT be written until this plan is approved.

---

## 1. Overview & High-Level Mental Model

This plan sequences the surgical update of the standalone static marketing site and DKM user guide under `landingpage/` (`index.html` and `panduan.html`) to promote and accurately document Miqotul Khoir TV's shipped **Offline-First Web PWA** (`https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`) while keeping **Android TV (Google Play)** as the primary recommended installation path (**Option A**, `D-001`).

- **Strict Scope Isolation (`CON-001`, `CON-002`):** Only `landingpage/index.html` and `landingpage/panduan.html` are modified. `landingpage/assets/css/styles.css`, `landingpage/assets/js/main.js`, `landingpage/assets/img/`, `lib/`, `test/`, `web/`, `android/`, and `pubspec.yaml` remain 100% untouched.
- **Granular Atomic Slices:** Because `landingpage/panduan.html` is 3,601 lines long, Phase 2 and Phase 3 are decomposed into 7 focused **Size S (1-file)** vertical slices so each `/to-code` edit has a minimal diff radius and deterministic verification.

### Topological Navigation & Verification Flow

```text
[Visitor / DKM Operator]
       │
       ├──▶ landingpage/index.html (Phase 1: Land)
       │       ├── Primary CTA (Gold) ──▶ PLAY_STORE_URL (Android TV)
       │       ├── Companion CTA / Nav ─▶ WEB_PWA_URL (target="_blank" rel="noopener noreferrer")
       │       └── Guide Link ──────────▶ landingpage/panduan.html
       │
       └──▶ landingpage/panduan.html (Phase 2 & Phase 3: Core + Expand)
               ├── 3-Mode Intro & 7-Card TOC (#ringkasan) ──▶ #versi-web (slot 6) & #faq (slot 7)
               ├── Core Interaction Flows (#akses-settings, #navigasi-menu, #setup-awal, #keamanan-pin)
               ├── Menu Reference Callouts & Version Fix (#menu-*, #menu-tentang-aplikasi)
               └── Web-Accurate FAQ (#faq: FAQ 1, 3, 6, 7)
                       │
                       ▼
       [Static HTML Integrity Script + 4-Viewport Visual Check + Flutter Baseline Gate]
```

### Canonical Constants & Verbatim Copy Reference (`Spec §1.2, §4.1, §6.1`)

```text
LANDING_CANONICAL_URL       = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/"
GUIDE_CANONICAL_URL         = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid/panduan.html"
PLAY_STORE_URL              = "https://play.google.com/store/apps/details?id=gulajava.mini.miqotul_khoir_tv"
WEB_PWA_URL                 = "https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/"
WEB_NAV_LABEL               = "Versi Web"
WEB_CTA_LABEL               = "Buka Versi Web"
WEB_BADGE_LABEL             = "Versi Web (PWA)"
CURRENT_APP_VERSION_EXAMPLE = "Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3"
AUDIO_UNLOCK_BANNER_COPY    = "Klik layar untuk mengaktifkan suara alarm"
PORTRAIT_GUIDANCE_COPY      = "Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal."
KIOSK_AUTOPLAY_CMD          = "chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/"
```

---

## 2. 📏 Task Sizing Matrix

Every task is sized to fit cleanly inside one focused `/to-code` ticket with zero context drift.

| Size   | Files Impacted | Scope                                           | Example                                                                   |
| :----- | :------------: | :---------------------------------------------- | :------------------------------------------------------------------------ |
| **XS** |       1        | Single pure rule, link, or config update        | Updating a single static section or version string                        |
| **S**  |      1–2       | Focused user-visible vertical section slice     | Landing Page Option A launch flow (`index.html`) or `#versi-web` section  |
| **M**  |      3–5       | Standard multi-file vertical feature slice      | Multi-page layout + stylesheet + JS interaction                           |
| **L**  |      5–8       | Multi-component subsystem flow                  | Cross-layer feature touching Domain, Data, and UI                         |
| **XL** |       8+       | **Strictly Prohibited (Too Large)**             | Must be decomposed into smaller vertical slices                           |

---

## 3. Phased Implementation Sequence (Vertical Tracer Bullets)

> **EXECUTION DIRECTIVE FOR AI AGENTS (`/to-code` & `/to-code auto`):**  
> - **Interactive Mode (`/to-code`):** Execute ticket by ticket. Run the slice's static integrity verification + `check:task` (`docs/ARCHITECTURE.md` §8.2) at each phase gate, then pause for user confirmation at each `APPROVAL` gate.  
> - **Autonomous Mode (`/to-code auto`):** Advance automatically through verified green tickets until all phases complete or one of the **4 Circuit Breakers** triggers (*Ambiguous Spec*, *3x Verification Failure*, *Ratchet Regression*, or *Untracked Dependency/Architecture Change*).

### Implementation Phase 1: Land — Landing Page Option A Dual-Platform Surface (`landingpage/index.html`)
*Goal: Deliver the complete Option A dual-platform marketing and onboarding experience on `landingpage/index.html` while keeping Android TV (Google Play) as the primary Gold CTA.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-001 | **Landing Page Option A Discovery & Launch Flow** [`index.html`: `<head>` multi-platform SEO (`L8-60`) preserving `LANDING_CANONICAL_URL` & `og:url`; Navbar (`L142-169`) `Versi Web` nav-link (`D-003`); Hero (`L184-223`) `Versi Web (PWA)` badge, updated lead copy distinguishing Android TV (100% offline from installation) vs Web PWA (100% offline after first browser load), Gold Play CTA + `Buka Versi Web` `btn-mkt-outline` + subtle text link `Lihat Fitur`; Bottom CTA (`L818-847`) dual buttons & sub-caption (`Android TV 7.0+` & `Browser Modern / Smart TV (PWA)`); Footer (`L878-895`) `Versi Web` link — all outbound Web links with exact `WEB_PWA_URL`, `target="_blank" rel="noopener noreferrer"`, descriptive text (zero bare `"klik di sini"`), and `aria-hidden="true"` icons] | `REQ-001`, `REQ-002`, `REQ-009`, `CON-003` | `AC-001`, `AC-002` | `-` | 1 (S) | [x] | 2026-12-10 |
| TASK-002 | **Landing Page Multi-Device Value Prop & Dual-Path Onboarding** [`index.html`: `#kenapa` Card 3 (`L305-312`) expanded to TV masjid / Smart TV browser / monitor Mini-PC; `#fitur` Card 6 (`L418-431`) updated to `Navigasi Remote TV, Mouse & Keyboard` covering D-Pad, Smart TV cursor `▲`/`▼`, & Web mouse/keyboard; `#cara-kerja` (`L729-812`) Step 1 split into Path A (Android TV Play Store — Utama) & Path B (Buka Versi Web + install PWA offline with clickable `Buka Versi Web` link), Step 2 remote/keyboard/mouse setup, Step 3 offline autonomous daily updates] | `REQ-001`, `REQ-002`, `REQ-003`, `REQ-009`, `CON-004` | `AC-001`, `AC-002`, `AC-003` | `TASK-001` | 1 (S) | [x] | 2026-12-10 |
| TASK-003 | **VERIFY (`check:task`):** Run static HTML integrity check on `landingpage/index.html` (all `href="#..."` resolve to `id="..."`, every `target="_blank"` has `rel="noopener noreferrer"`, every Web link equals `WEB_PWA_URL`, `canonical`/`og:url` unchanged, zero bare `"klik di sini"`, zero inline `<style>`, zero `CONTEXT.md` forbidden synonyms, `git diff --name-only` non-`docs/` paths strictly `landingpage/index.html` with SDLC updates in `docs/` permitted per `CON-001`) + `dart analyze` (`docs/ARCHITECTURE.md` §8.2) | `REQ-009`, `CON-001`, `CON-003`, `CON-005` | `AC-001`, `AC-009` | `TASK-002` | - | [x] | 2026-12-10 |
| TASK-004 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to proceed to Phase 2 (unless `/to-code auto`) | - | - | `TASK-003` | - | [x] | 2026-12-10 |

### Implementation Phase 2: Core Experience — User Guide 3-Mode Shell, `#versi-web` & Core Web Flows (`landingpage/panduan.html`)
*Goal: Elevate `landingpage/panduan.html` to a true 3-mode guide (Android TV, Browser Web / Smart TV PWA, HP/Tablet), add the dedicated `#versi-web` guide section, and remove all navigation/setup/PIN Web contradictions.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-005 | **Guide 3-Mode Chrome, Intro & Ordered 7-Card TOC** [`panduan.html`: `<head>` multi-platform SEO (`L8-58`) preserving `GUIDE_CANONICAL_URL`; Navbar (`L107-173`) `Versi Web` nav-link (`D-003`); Intro (`L203-266`) `Versi Web (PWA)` badge + 3-mode intro copy + `Buka Versi Web` outline button beside `Kembali ke Beranda`; `#ringkasan` TOC (`L299-469`) `.row` adds `justify-content-center` and inserts `#versi-web` card at slot 6 before `#faq` at slot 7 (`D-004`); `#support` (`L3504-3529`) adds `Buka Versi Web` CTA; Footer (`L3536-3594`) adds `Versi Web` link] | `REQ-001`, `REQ-004`, `REQ-009`, `CON-003` | `AC-001`, `AC-004` | `TASK-004` | 1 (S) | [x] | 2026-12-10 |
| TASK-006 | **Dedicated `#versi-web` Guide Section & Alternating Band Alignment** [`panduan.html`: insert `<section class="section-mkt" id="versi-web">` between `#menu-settings` (`section-mkt-alt`) and `#faq` (`L3310`), switch `#faq` from `section-mkt` to `section-mkt-alt`; author plain Indonesian DKM guidance reusing `.card-mkt`/`.guide-callout`/`.guide-callout-warn` covering (1) PWA offline access/install & silent reload updates, (2) 16:9 + Fullscreen button (5s auto-hide) + portrait guidance banner (`"Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal."`), (3) IndexedDB local browser storage warning + Private/Incognito *"Coba Muat Ulang"* recovery + zero cloud upload, (4) audio unlock banner (`"Klik layar untuk mengaktifkan suara alarm"`) & optional `KIOSK_AUTOPLAY_CMD`] | `REQ-004`, `REQ-009`, `CON-004`, `CON-005` | `AC-004` | `TASK-005` | 1 (S) | [x] | 2026-12-10 |
| TASK-007 | **Web Settings Access & Smart TV Cursor-Mode Navigation** [`panduan.html`: update `#akses-settings` (`L478-677`, `L548`) with Browser Web / Laptop / Smart TV instructions (`Enter` or click → ⚙ + Fullscreen icon with 5s auto-hide) and explicit `Escape` warning (`Escape` does NOT open Settings on Web main screen; `Escape` closes PIN/Settings per `flutter-web-pwa-spec.md D-008`); update `#navigasi-menu` (`L683-803`) with Browser Web / Smart TV (Cursor & Keyboard) card covering click, drag/wheel scroll, `Tab`/Arrows/`Enter`/`Escape`, and automatic clickable `▲`/`▼` scroll buttons] | `REQ-005`, `REQ-009`, `CON-004` | `AC-005` | `TASK-006` | 1 (S) | [x] | 2026-12-10 |
| TASK-008 | **Web Setup Wizard & Keyboard PIN Flow** [`panduan.html`: update `#setup-awal` (`L810-1144`) Step 1 (`L952-980`: mouse/cursor click on `"Mulai Setup"` + `WebStorageNotice` local browser storage notice), Step 2 (direct keyboard typing), Step 3 (`L1047-1088`: Province/City picker auto-jump + clickable `▲`/`▼` cursor scroll buttons on Web/Smart TV); update `#keamanan-pin` (`L1151-1237`: click PIN field + type 6 digits directly on physical keyboard + press `Escape` to cancel back to main display)] | `REQ-005`, `REQ-009`, `CON-004` | `AC-005` | `TASK-007` | 1 (S) | [x] | 2026-12-10 |
| TASK-009 | **VERIFY (`check:task`):** Run static HTML integrity check on `landingpage/panduan.html` (balanced HTML tags, unique IDs, all `href="#..."` resolve including `#versi-web`, TOC card order slot 6 `#versi-web` → slot 7 `#faq`, consecutive sections alternate `.section-mkt`/`.section-mkt-alt`, every `target="_blank"` has `rel="noopener noreferrer"`, exact `WEB_PWA_URL`, zero bare `"klik di sini"`, zero inline `<style>`, zero `CONTEXT.md` forbidden synonyms, `git diff --name-only` non-`docs/` paths strictly `landingpage/index.html` & `landingpage/panduan.html` with SDLC updates in `docs/` permitted per `CON-001`) + `dart analyze` (`docs/ARCHITECTURE.md` §8.2) | `REQ-009`, `CON-001`, `CON-003`, `CON-005` | `AC-004`, `AC-005`, `AC-009` | `TASK-008` | - | [x] | 2026-12-10 |
| TASK-010 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to proceed to Phase 3 (unless `/to-code auto`) | - | - | `TASK-009` | - | [x] | 2026-12-10 |

### Implementation Phase 3: Expand — Menu Reference Callouts, Version Drift Fix & Web-Accurate FAQ (`landingpage/panduan.html`)
*Goal: Eliminate all remaining Android-only assumptions across Menu References and FAQ, fix stale version drift (`D-002`), and execute full repository verification.*

| Task | Description | Ref ID | AC Ref | Dep | Files | Completed | Date |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| TASK-011 | **Audio, Text Input & Imam Picker Web Callouts** [`panduan.html`: add concise Web keyboard-input notes to `#menu-identitas-masjid` (`L1715`) & `#menu-running-text` (`L2347`); neutralize `"speaker perangkat Android TV"` → `"speaker perangkat"` in `#menu-alarm-tanda-waktu` (`L2223`) + add short callout linking to `#versi-web` for browser audio autoplay unlock; add brief cursor-mode `▲`/`▼` picker scroll note to `#menu-jadwal-imam` (`L2920`)] | `REQ-006`, `REQ-009`, `CON-004` | `AC-006` | `TASK-010` | 1 (S) | [x] | 2026-12-10 |
| TASK-012 | **Web Storage Boundaries & Version Drift Remediation** [`panduan.html`: add Web callout to `#menu-slideshow-pengumuman` (`L2815-2821`) stating max **3 slots**, **5 MB (`5,242,880` bytes) per image** cap, and local IndexedDB storage; add Web callout to `#menu-reset-data` (`L3190-3197`) contrasting in-app **Reset** (keeps Slideshow & Imam schedules) vs clearing **Browser Site Data** (erases all local data); replace stale `Versi: 1.2.2 (build 5)` in `#menu-tentang-aplikasi` (`L3254`) with drift-proof `CURRENT_APP_VERSION_EXAMPLE` (`D-002`)] | `REQ-006`, `REQ-007`, `REQ-009`, `CON-004` | `AC-006`, `AC-007` | `TASK-011` | 1 (S) | [x] | 2026-12-10 |
| TASK-013 | **Web-Accurate FAQ Corrections & PWA FAQ Additions** [`panduan.html` `#faq` (`L3310-3491`): update FAQ 1 (`L3339-3360`: Android TV `Escape (Back)` vs Web `Enter`/click → ⚙, `Escape` exits Settings/PIN on Web); update FAQ 3 *Lupa PIN* (`L3403-3422`: keep Android *Hapus Data* + add Web browser *Site Data / Cookie & Penyimpanan Situs* clearing for `gulajavaministudio.github.io`); add FAQ 6 (`#faq6`: *Apakah Versi Web tetap bisa digunakan tanpa koneksi internet?*) and FAQ 7 (`#faq7`: *Kenapa suara alarm tidak berbunyi saat menggunakan Versi Web?* referencing `"Klik layar untuk mengaktifkan suara alarm"` & `KIOSK_AUTOPLAY_CMD`)] | `REQ-008`, `REQ-009`, `CON-004` | `AC-008` | `TASK-012` | 1 (S) | [x] | 2026-12-10 |
| TASK-014 | **VERIFY (`check:full`):** Execute full verification suite & quality ratchets (`docs/ARCHITECTURE.md` §8.2–8.3): (1) static HTML integrity script across both `index.html` & `panduan.html` (balanced tags, unique IDs, zero broken `#anchor`, zero missing `noopener noreferrer`, zero bare `"klik di sini"`, zero inline `<style>`, zero analytics/tracking scripts, intact `width`/`height` on all `<img>` for `CLS = 0`, intact `#footer-year` `2026` fallback, zero raw-HTML matches for regex `1\.2\.2` or `\(build 5\)` plus positive presence of `contoh: 1.4.4 · Build 15` & `Lisensi GPL v3` inside `#menu-tentang-aplikasi`, zero `"speaker perangkat Android TV"`, zero `CONTEXT.md` forbidden synonyms, exact `WEB_PWA_URL` & canonical URLs, alternating section classes), (2) local HTTP preview responsive check (`375px`, `768px`, `1024px`, `1440px` — zero horizontal overflow, clean Hero button wrap, working FAQ accordions & `#versi-web` smooth scroll), (3) `git diff --name-only` confirms all modified paths outside `docs/` are strictly `landingpage/index.html` & `landingpage/panduan.html` (SDLC doc/checkbox updates under `docs/` permitted per `CON-001`; zero edits to `styles.css`, `main.js`, `lib/`, `test/`, `web/`, `android/`, `pubspec.yaml`), (4) `dart analyze` (`0` issues) + `flutter test --reporter=expanded` (`666/666`) + `dart format --output=none --set-exit-if-changed lib test` (`<= 10` pre-existing, `0` new). *(Note: `flutter build apk --debug` from §8.2 is explicitly waived per `CON-001` once step (3) proves `0` non-`landingpage/` code edits.)* | `REQ-009`, `CON-001`, `CON-002`, `CON-005` | `AC-009` | `TASK-013` | - | [x] | 2026-12-10 |
| TASK-015 | **APPROVAL:** 🛑 Stop and wait for explicit user confirmation to declare implementation plan complete | - | - | `TASK-014` | - | [x] | 2026-12-10 |

---

## 4. Contingency Plan B (Have Two Strings to Your Bow)

*Pólya Heuristic: Prepare concrete fallbacks with explicit pivot triggers before mutating markup.*

- **Risk / Failure Point 1 — Navbar Line-Wrapping on Compact Laptop Viewports (`992px`–`1024px`):**
  - **Primary Strategy (Plan A):** Add `<li class="nav-item"><a class="nav-link" ...>Versi Web</a></li>` inside `#navbarMenu` (`index.html`) and `#navbarPanduan` (`panduan.html`) alongside existing links (`D-003`).
  - **Contingency Strategy (Plan B):** Tighten navbar link horizontal padding slightly via Bootstrap utility classes (`px-lg-2`) on `.nav-link` items (still zero `styles.css` mutation), or shorten `"Panduan"`/`"Versi Web"` icon spacing so the navbar remains strictly single-row from `992px` upward.
  - **Trigger Condition:** Visual inspection at `992px` or `1024px` shows `.navbar-nav` wrapping onto 2 lines or colliding with the Gold `Download di Google Play` CTA.

- **Risk / Failure Point 2 — Hero 3-Action Wrapping on Narrow Mobile (`375px`) or Desktop (`1200px`):**
  - **Primary Strategy (Plan A):** Render `Download di Google Play` (`btn-mkt-primary btn-lg`) + `Buka Versi Web` (`btn-mkt-outline btn-lg`) in the primary `d-flex flex-wrap gap-3` row, with `Lihat Fitur` as a subtle inline anchor link (`btn btn-link ...`) (`REQ-001`).
  - **Contingency Strategy (Plan B):** Place `Lihat Fitur ↓` on its own compact `mt-3` text-link row directly beneath the two action buttons so the two platform CTAs always share equal horizontal balance on every viewport.
  - **Trigger Condition:** At `375px` or `1024px`, the third link awkwardly orphans beside the second button or visually competes with `Buka Versi Web`.

- **Risk / Failure Point 3 — Browser Visual Preview Tooling Unavailable in Sandbox:**
  - **Primary Strategy (Plan A):** Serve `landingpage/` locally via `python -m http.server` inside a single command (per Windows sandbox rule) and inspect DOM/computed layout across `375px`, `768px`, `1024px`, `1440px`, or ask the user to inspect in their browser if headless rendering is unavailable.
  - **Contingency Strategy (Plan B):** Run an automated Python HTML/DOM parser script (`html.parser`) validating tag balance, Bootstrap grid classes (`row-cols-*`, `d-flex flex-wrap`, `col-lg-*`), image `width`/`height` attributes, anchor targets, `rel="noopener noreferrer"`, and alternating `.section-mkt`/`.section-mkt-alt` sequence, then present the exact local preview command for final user visual sign-off.
  - **Trigger Condition:** No headless browser binary is installed in the local shell environment.

---

## 5. Symmetry, Invariants & Problem Variation (Pólya, p. 199–214)

- **Symmetric Navigation & Bidirectional Contracts:**
  - `index.html` $\leftrightarrow$ `panduan.html` (both share identical `WEB_PWA_URL`, `PLAY_STORE_URL`, `WEB_NAV_LABEL = "Versi Web"`, and `WEB_CTA_LABEL = "Buka Versi Web"` conventions).
  - `#ringkasan` TOC card `href="#versi-web"` $\leftrightarrow$ `<section id="versi-web">` (and `#menu-alarm-tanda-waktu` callout `href="#versi-web"` $\leftrightarrow$ `#versi-web`).
  - `Bootstrap Collapse` open $\leftrightarrow$ close (`aria-expanded="false"` ↔ `"true"`, unique `#faq6`/`#faq7` IDs never colliding with `#faq1`–`#faq5`).
  - Alternating visual rhythm invariant: every adjacent `<section>` pair in `panduan.html` strictly alternates `section-mkt` $\leftrightarrow$ `section-mkt-alt` (`#menu-settings` [`section-mkt-alt`] → `#versi-web` [`section-mkt`] → `#faq` [`section-mkt-alt`] → `#support` [`cta-section`]).
- **Variation of the Problem (Boundary & Degraded-Mode Checks):**
  - *Viewport Variation:* Verify zero horizontal overflow and clean wrapping at `375px` (mobile), `768px` (tablet), `1024px` (compact laptop), and `1440px` (desktop).
  - *No-JS / Offline CDN Variation:* Verify all `<a>` links (`WEB_PWA_URL`, `PLAY_STORE_URL`, `panduan.html`, `#versi-web`) remain native HTML anchors functional without JS.
  - *Terminology Variation:* Verify zero non-canonical terms (`Azan`, `Adhan`, `Iqamah`, `salat`, `mosque committee`) introduced across new Indonesian copy (`CONTEXT.md`).
- **SOLID & Boundary Checks at Blueprint Stage:**
  - *Single Responsibility (SRP):* `index.html` owns marketing/conversion & high-level onboarding; `panduan.html` owns operational DKM documentation; `styles.css` remains the sole CSS token source (zero inline `<style>` blocks).
  - *Zero Coupling (`CON-001`):* `landingpage/` maintains zero imports, build steps, or shared state with `lib/`, `web/`, or `test/`.

---

## 6. Risks & Extracted Assumptions

*Spec Assumption Scan (`docs/spec/landingpage-web-pwa-update-spec.md` v1.3.0 §3): **Zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags remain** — all prior assumptions (`D-001`–`D-004`) were closed by the owner during `/to-clarify` and `/to-grill-me`.*

- **[RISK-001] Accidental HTML Tag Imbalance in 3,601-Line `panduan.html`:** Editing multiple sections in a large static HTML file risks unclosed `<div>` or `<section>` tags or duplicate accordion IDs (`#faq6`/`#faq7`). — *Mitigation:* Split `panduan.html` edits into 7 small Size S tickets (`TASK-005`–`TASK-008`, `TASK-011`–`TASK-013`) and run an automated HTML parser check (`TASK-009`, `TASK-014`) asserting balanced tags and unique IDs.
- **[RISK-002] Subtle URL Drift Between Landing Canonical and Web PWA URL:** Confusing `.../miqotul-khoir-tv-masjid/` (landing page canonical) with `.../miqotul-khoir-tv-masjid-web/` (Web PWA launch URL) would create a self-referential loop (`NH-1`). — *Mitigation:* Mechanically grep and assert exact URL counts and `rel="canonical"` preservation in `TASK-003`, `TASK-009`, and `TASK-014`.
- **[RISK-003] Leftover Android-Only Contradictions in `panduan.html`:** Updating `#versi-web` without updating `#akses-settings`, `FAQ 1`, `FAQ 3`, or `#menu-alarm-tanda-waktu` leaves conflicting guidance (`NH-2`). — *Mitigation:* Dedicated tickets (`TASK-007`, `TASK-011`, `TASK-013`) explicitly target every verified line from Spec §1.2 and assert zero stale `1.2.2 (build 5)` or `"speaker perangkat Android TV"` occurrences remain in `TASK-014`.

---

## 7. Rollback & Recovery Strategy

Because all edits are strictly confined to two static HTML files (`landingpage/index.html`, `landingpage/panduan.html`) with zero database migrations, zero dependency changes, and zero Flutter build impact:
1. Revert uncommitted changes to a single file: `git checkout -- landingpage/index.html` or `git checkout -- landingpage/panduan.html`.
2. Revert committed slice(s): `git revert HEAD~N..HEAD` (never destructive force-push).
3. Re-run `dart analyze` and `git status` to confirm clean repository state.

---

## 8. 🚩 Pre-Flight Self-Correction Checklist (Anti-Patterns)

- [x] **No Horizontal Slicing:** Tasks are vertical user-visible slices across `index.html` and `panduan.html`, never grouped artificially by technical layer.
- [x] **No Bloated Tasks (XL):** Every implementation task is Size **S (1 file)** with a tightly bounded section scope (max 1 file per task).
- [x] **Strict Traceability:** Every functional task maps explicitly to `REQ-001`..`REQ-009` / `CON-001`..`CON-005` and `AC-001`..`AC-009`.
- [x] **Deterministic Dependencies:** Every `Dep` entry points strictly to previously scheduled tasks in bottom-up order.
- [x] **Mandatory Verification & Approval:** Every phase ends with `VERIFY` (`check:task` / `check:full`) and `APPROVAL` pause gates.
