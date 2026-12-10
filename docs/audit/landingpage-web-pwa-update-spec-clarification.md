# 🔍 Clarification Report [Review Iteration 1]

> [!SUCCESS]
> **REMEDIATION STATUS: RESOLVED (ITERATIONS 1 & 2 COMPLETE)**
> This specification has been remediated by the Pólya Specification Architect following Socratic sparring (`docs/audit/landingpage-web-pwa-update-spec-decisions.md`).
> - **Projected Readiness Score:** **100 / 100** (`Completeness 40/40 · Clarity 30/30 · Alignment 30/30`) — Critical Flaw Veto: None; zero open assumptions, zero ambiguities.
> - **Remediated on:** 2026-12-10 · **Target:** `docs/spec/landingpage-web-pwa-update-spec.md` → version **1.3.0**, status *Revised*.
> - **Grilling edits applied (`R1`–`R3`, v1.2.0 → v1.3.0):** drift-proof illustrative version wording (`D-002` / `G1`), Navbar `Versi Web` `<a class="nav-link">` contract (`D-003` / `G2`), and ordered TOC `[1..5, 6: #versi-web, 7: #faq]` + `.justify-content-center` + pure CSS reuse (`D-004` / `G3`).

**Target Document:** `docs/spec/landingpage-web-pwa-update-spec.md` (v1.2.0 → **v1.3.0 Revised**)  
**Canonical Output Path:** `docs/audit/landingpage-web-pwa-update-spec-clarification.md`  
**Readiness Score:** **93 / 100** (Iteration 1) → **100 / 100 (Iteration 2 — Post-`R1`–`R3` Remediation)**  
**Status:** ✅ **Fully Remediated (100/100) — Ready for `/to-plan`**

---
<!-- markdownlint-disable-->

## 📊 Score Breakdown (Quality Gate Rubric)

- **Completeness (40%):** `37` / 40  
  *Rationale:* The Unknown, Data (`[VERIFIED: file:line]`), Condition (`REQ-001`–`REQ-009`, `CON-001`–`CON-005`), Surface Mutation Matrix, 5 UI States Matrix, Observability/SLIs (`§4.4`), Acceptance Criteria (`AC-001`–`AC-009`), and Value Sourcing Table (`§6.1`) are all specified. Minor non-blocking items (-3): `[ASSUMPTION-002]` leaves future manual version sync open, and `panduan.html` 7-card TOC grid ordering / orphan-row behavior (`row-cols-lg-3`) is left implicit.
- **Clarity (30%):** `27` / 30  
  *Rationale:* Canonical URLs, exact label constants (`WEB_NAV_LABEL`, `WEB_CTA_LABEL`, `WEB_BADGE_LABEL`), numeric bounds (`5 MB`, `3 slots`, `5s` auto-hide), and exact `Escape` semantics are crisp and non-tautological. Minor interpretation flexibility (-3): `[ASSUMPTION-001]` (Navbar `Versi Web` text link vs. pill), Hero tertiary `Lihat Fitur` link styling, and TOC card ordering (6th vs. 7th slot).
- **Alignment (30%):** `29` / 30  
  *Rationale:* 100% aligned with `CONTEXT.md` terminology (`Adzan`, `Iqomah`, `Pre-Adzan`, `Sholat`, `Ihtiyat`, `Jum'at`, `DKM`, `Kemenag SIHAT`), `docs/ARCHITECTURE.md` scope boundaries (zero Dart/Flutter impact), `ADR-0004`, and verified runtime code (`main_display_page.dart`, `about_section.dart`, `web_audio_unlock_banner.dart`, `web_storage_notice.dart`). Minor alignment note (-1): `REQ-009` mentions `.guide-device-badge-web` alongside `styles.css:464-482`, whereas `panduan.html` currently uses `.badge-mkt` / `.guide-callout` (`[VERIFIED: panduan.html:204,617]`) rather than `.guide-device-badge-*`.
- **Critical Flaw Veto:** `None`  
  *(Zero contradictory requirements, zero security/architecture violations, zero codebase reality mismatches.)*

---

## 🧭 5-Axis Structured Interrogation & Epistemic Doubt Matrix

| Interrogation Axis | Coverage & Epistemic Verification | Status |
| :--- | :--- | :---: |
| **1. Goal & Premise Doubt (*Examine Your Guess*)** | Verified Option A positioning (`Android TV` primary Gold CTA + `Web PWA` companion shortcuts), honest first-load vs. cached offline distinction (`REQ-002`), and `#menu-tentang-aplikasi` drift (`[ASSUMPTION-002]` trades dynamic automation for manual `1.4.4 (build 15)` parity). | `[VERIFIED]` |
| **2. User Flows & 5 UI States** | Static HTML/CSS/JS 5 UI States (`Loading`, `Empty`, `Error / Degraded`, `Partial`, `Populated`) and keyboard/ARIA accessibility invariants explicitly documented in `§4.3`. | `[VERIFIED]` |
| **3. Edge Cases & Failure Modes (*Sad Paths*)** | Covered via Negative Invariant Analysis (`§1.5` NH1–NH3): Web subpath `-web/` typo guard, `Escape` & PIN-reset contradictions eliminated across `#akses-settings`/`FAQ 1`/`FAQ 3`, and Navbar `992px–1199px` wrap prevention. | `[VERIFIED]` |
| **4. Technical Seams & Quality Ratchets** | Zero changes outside `landingpage/` (`CON-001`), pure static Bootstrap 5.3.8 stack (`CON-002`), canonical vs. Web PWA URL separation (`CON-003`), alternating `.section-mkt` / `.section-mkt-alt` rhythm preserved (`CON-005`). | `[VERIFIED]` |
| **5. Scope Boundaries & Non-Goals** | Non-goals explicitly exclude Flutter/Dart edits, SSG/npm build tools, developer runbooks, live CanvasKit iframe embeds, and PNG asset compression (`§1.1`). | `[VERIFIED]` |

---

## 1. 🚨 Critical Findings & Blocking Gaps

*None.* Zero blocking contradictions or architectural defects were detected. The following **3 minor non-blocking items** are flagged for the User Decision Prompt (`PROCEED` vs. `REFINE`):

1. **`[ASSUMPTION-002]` — Static Version Literal vs. Drift-Proof Wording (`docs/spec/landingpage-web-pwa-update-spec.md:196`):**
   - *Observation:* Updating `panduan.html:3254` from `1.2.2 (build 5)` to `1.4.4 (build 15)` fixes today's drift, whereas `docs/ARCHITECTURE.md:22` avoids restating literal versions in prose so future releases don't drift again.
   - *Impact:* Non-blocking; either `1.4.4 (build 15)` (matching `pubspec.yaml:19`) or illustrative/generic copy works cleanly.
2. **`[ASSUMPTION-001]` — Navbar `Versi Web` Link Placement (`docs/spec/landingpage-web-pwa-update-spec.md:192`):**
   - *Observation:* Adding a 6th `<a class="nav-link">` (`Versi Web`) keeps the sticky navbar single-line on `992px–1440px` viewports without competing with `Download di Google Play`.
   - *Impact:* Non-blocking; easily verified visually at `1024px` and `1440px`.
3. **Minor Layout Polish — `panduan.html` 7-Card TOC Grid & Unused `.guide-device-badge-*` (`REQ-004`, `REQ-009`):**
   - *Observation:* Adding a 7th TOC card inside `row-cols-lg-3` (`panduan.html:299`) places card 7 alone on row 3 on desktop, and ordering it right before `#faq` (position 6) matches vertical page order (`#menu-settings` → `#versi-web` → `#faq`). Also, `panduan.html` currently uses `.badge-mkt` / `.guide-callout` (`[VERIFIED: panduan.html:204,617]`), so adding `.guide-device-badge-web` is unnecessary unless `.guide-device-badge-*` is adopted.
   - *Impact:* Non-blocking visual/CSS detail.

---

## 2. 🧩 Resolved Items & Agreements (The "Grill Me" Log)

*Upstream Discovery Decisions Carried Forward (Confirmed `2026-12-10`):*
- **Item 1:** Landing Page Platform Positioning (`index.html`)
  - **Proposed Options:** Option A (Android TV Gold Primary CTA + Web PWA Companion Shortcuts) vs. Option B (Equal Dual Primary).
  - **Agreed Decision:** **Option A Confirmed** — Android TV remains primary Gold CTA with direct shortcuts to `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`.

*(Awaiting User Decision on **PROCEED** vs. **REFINE** for the 3 minor non-blocking items above.)*

---

## 3. ⚠️ Assumed / Auto-Resolved / Out of Scope (The 20% We Skip)

*Pending confirmation via User Decision Prompt (`PROCEED` will lock these defaults automatically):*
- **Navbar `Versi Web` Link (`[ASSUMPTION-001]`):** Pending confirmation / auto-resolve as `<a class="nav-link" target="_blank" rel="noopener noreferrer">Versi Web</a>` inside `#navbarMenu` and `#navbarPanduan`.
- **Version Literal in `#menu-tentang-aplikasi` (`[ASSUMPTION-002]`):** Pending confirmation / auto-resolve as explicit `1.4.4 (build 15)` matching `pubspec.yaml:19` and `about_section.dart:172`.
- **TOC Card Ordering & CSS Reuse:** Pending confirmation / auto-resolve to place the `#versi-web` TOC card right before `#faq` (matching page order) and reuse existing `.badge-mkt` / `.guide-callout` classes without adding unused `.guide-device-badge-web` CSS.

---

## 4. 📚 Domain Glossary (`CONTEXT.md`) & ADR Alignment

- **Domain Glossary Updates:** None required in `CONTEXT.md` (all canonical terms `Adzan`, `Pre-Adzan`, `Iqomah`, `Sholat`, `Ihtiyat`, `Kemenag SIHAT`, `Jum'at`, `Slideshow Pengumuman`, `Jadwal Imam`, `DKM` are respected in `docs/spec/landingpage-web-pwa-update-spec.md` §2).
- **ADRs Required:** None (static auxiliary web pages under `landingpage/`; aligns with accepted [ADR-0004](../adr/0004-github-pages-canvaskit-local-release.md)).

---

## 5. 📝 Next Actions

- Score is **93 / 100** (`>= 80` Quality Gate Passed). Await user choice between **PROCEED** (auto-resolve minor items and proceed to `/to-plan`) or **REFINE** (interrogate `[ASSUMPTION-002]` / `[ASSUMPTION-001]` / TOC layout one question at a time).

---

---

## 🔍 Clarification Report [Review Iteration 2]

**Target Document:** `docs/spec/landingpage-web-pwa-update-spec.md` (**v1.3.0 Revised**)  
**Decisions Log:** `docs/audit/landingpage-web-pwa-update-spec-decisions.md`  
**Readiness Score:** **100 / 100**  
**Status:** ✅ **Ready for `/to-plan` (Score 100/100)**

### 📊 Iteration 2 Score Breakdown

- **Completeness (40%):** `40` / 40  
  *Rationale:* All 3 minor gaps from Iteration 1 (`D-002` drift-proof version wording, `D-003` Navbar link contract, `D-004` TOC ordering & centered 7th card) are closed and explicitly specified alongside `REQ-001`–`REQ-009`, `CON-001`–`CON-005`, `AC-001`–`AC-009`, 5 UI States (`§4.3`), Observability/SLIs (`§4.4`), and Value Sourcing (`§6.1`).
- **Clarity (30%):** `30` / 30  
  *Rationale:* Zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags remain. Every label, anchor, URL, CSS class reuse rule, and responsive breakpoint is deterministic.
- **Alignment (30%):** `30` / 30  
  *Rationale:* 100% aligned with `CONTEXT.md`, `docs/ARCHITECTURE.md` (`L22` version policy & zero Flutter/Dart coupling), `ADR-0004`, and verified runtime source files.
- **Critical Flaw Veto:** `None`

### 🧩 Iteration 2 Resolution Summary (`G1`–`G3`)

| Decision ID | Topic | Agreed Resolution | Spec Anchor |
| :---: | :--- | :--- | :--- |
| `D-002` / `G1` | `#menu-tentang-aplikasi` version drift (`panduan.html:3254`) | **Option B:** Drift-proof illustrative copy (`Nomor versi & build aktif (contoh: 1.4.4 · Build 15) · Lisensi GPL v3`) | `REQ-007`, `AC-007`, `§6.1` |
| `D-003` / `G2` | Navbar `Versi Web` shortcut format (`index.html`, `panduan.html`) | **Option A:** `<li class="nav-item"><a class="nav-link" ...>` keeping `Download di Google Play` as sole top-bar button | `REQ-001 (1)`, `AC-001` |
| `D-004` / `G3` | `panduan.html` TOC 7-card order & CSS reuse | **Option A:** TOC slot 6 (`#versi-web`) before slot 7 (`#faq`) inside `.row.justify-content-center`; reuse `.badge-mkt` & `.guide-callout` (`styles.css` untouched) | `REQ-004`, `REQ-009`, `AC-004` |

> **Handoff Ready:**  
> Specification approved at **100/100**. Invoke `/to-plan @docs/spec/landingpage-web-pwa-update-spec.md` to decompose into vertical tracer bullets.
