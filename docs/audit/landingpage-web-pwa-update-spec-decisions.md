# 🥊 Pólya Grilling Alignment Log: Landing Page & User Guide Update for Web PWA Support

**Document Type:** Socratic Sparring Decisions Log (`/to-grill-me`)  
**Session Focus:** Phase 1 Technical Specification — `docs/spec/landingpage-web-pwa-update-spec.md` (v1.2.0)  
**Date:** 2026-12-10  
**Upstream Audit:** `docs/audit/landingpage-web-pwa-update-spec-clarification.md`

---
<!-- markdownlint-disable -->

## Key Decisions Settled (`G1`–`G3`)

1. **`G1` — `#menu-tentang-aplikasi` Version Drift Prevention (`[ASSUMPTION-002]`, `REQ-007`, `AC-007`):**
   - **Chosen:** **Option B** — Use drift-proof illustrative copy (`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`) in `landingpage/panduan.html:3254` instead of a static snapshot version literal.
   - **Rationale:** Aligns with `docs/ARCHITECTURE.md:22` (avoiding hardcoded version literals in prose docs so minor releases never re-introduce stale guide copy), while still demonstrating the exact format rendered by `AboutSection` (`[VERIFIED: lib/presentation/pages/settings/sections/about_section.dart:172]`).
   - **Trade-Off Accepted:** `panduan.html` serves as an evergreen user manual rather than a live release-version badge.

2. **`G2` — Navbar `Versi Web` Shortcut Format (`[ASSUMPTION-001]`, `REQ-001`, `AC-001`):**
   - **Chosen:** **Option A** — Add `Versi Web` as a clean text nav-link (`<li class="nav-item"><a class="nav-link" ... target="_blank" rel="noopener noreferrer">`) inside `#navbarMenu` (`index.html`) and `#navbarPanduan` (`panduan.html`), keeping `Download di Google Play` (`btn-mkt-primary`) as the single top-right pill button.
   - **Rationale:** Prevents 2-line navbar wrapping at `992px–1199px` (`lg`) viewports and preserves Option A primary CTA focus, while Hero, `#cara-kerja`, Bottom CTA, and Footer provide prominent companion shortcuts.
   - **Trade-Off Accepted:** Top-bar Web shortcut uses text-link weight rather than a secondary button.

3. **`G3` — `panduan.html` TOC 7-Card Layout, Order & CSS Reuse (`REQ-004`, `REQ-009`, `AC-004`):**
   - **Chosen:** **Option A** — Place the `#versi-web` TOC card in vertical page order (position **6**, right before `#faq` at position **7**), apply `justify-content-center` on the `.row` TOC grid (`landingpage/panduan.html:299`) so the 7th card centers cleanly on `md` and `lg` breakpoints, and reuse existing `.badge-mkt` and `.guide-callout` classes without adding unused `.guide-device-badge-web` CSS.
   - **Rationale:** Keeps TOC order 100% consistent with scroll order (`#menu-settings` → `#versi-web` → `#faq`) and avoids dead CSS rules (YAGNI).
   - **Trade-Off Accepted:** Desktop `lg` renders 2 rows of 3 cards + 1 centered card on row 3.

---

## Assumptions Updated

- **`D-002` (formerly `[ASSUMPTION-002]`):** Closed via `G1` (**Option B** — drift-proof illustrative copy `contoh: 1.4.4 · Build 15 · Lisensi GPL v3`, replacing stale `1.2.2 (build 5)`).
- **`D-003` (formerly `[ASSUMPTION-001]`):** Closed via `G2` (**Option A** — `<a class="nav-link">` for `Versi Web` in `#navbarMenu` and `#navbarPanduan`).
- **`D-004` (`G3`):** Closed — TOC card ordering `[1..5, 6: #versi-web, 7: #faq]` + `justify-content-center` + zero new `.guide-device-badge-web` CSS.

---

## Actionable Document Diffs for `/to-spec` (`R1`–`R3`)

| Diff ID | Target Section in `docs/spec/landingpage-web-pwa-update-spec.md` | Exact Surgical Update |
| :-: | :--- | :--- |
| **R1** | `§1.1 #3`, `REQ-007`, `§3`, `§4.1`, `AC-007`, `§6.1`, `§7` | Replace static `1.4.4 (build 15)` mandate with drift-proof illustrative format `Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3` (`D-002` / `G1`). |
| **R2** | `REQ-001 (1)`, `§3` | Close `[ASSUMPTION-001]` into `D-003` (`G2`): lock `Versi Web` as `<li class="nav-item"><a class="nav-link" ...>` in both `#navbarMenu` and `#navbarPanduan`. |
| **R3** | `REQ-004`, `REQ-009`, `§4.1`, `AC-004` | Lock `D-004` (`G3`): TOC card `#versi-web` at slot 6 (before `#faq` at slot 7) inside `.row.justify-content-center`, and reuse existing `.badge-mkt` / `.guide-callout` classes with zero `.guide-device-badge-web` CSS addition. |

- **New ADR Required?** No — routine static HTML/CSS documentation updates under `landingpage/`.
