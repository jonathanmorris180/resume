# Plan: Generic Staff/Senior Cover Letter + Per-Application Archive Directory

## Context

Jonathan is applying to senior/staff engineering roles across many companies. The repo (Awesome-CV based) has:
- `cover-letter.tex` — stock template with lorem ipsum body, hardcoded contact info (does **not** use `env.tex` like `resume.tex` does)
- `resume.tex` + `sections/*.tex` — up-to-date resume (DoorDash Sr. SWE, Spotify Sr. SWE, Forcecode founder, Slalom, WOW!)
- A recent "mini cover letter" (Netflix) written in prose — good source material for tone and highlights
- Build: `latexmk`/xelatex, `.latexmkrc` only builds `resume.tex`; deps pinned via `deps`/`lock.sh`; `env.tex` (contact info) and `*.pdf` are gitignored

Goals:
1. Replace lorem ipsum in `cover-letter.tex` with a **generic, tweakable** letter highlighting broadly applicable strengths.
2. Create a gitignored `applications/` directory as an archive of per-company cover letter copies, with LaTeX set up so copies compile from their subdirectory.

## Key Strengths to Highlight (from resume + Netflix letter)

1. **Ads/revenue systems at scale** — Spotify core ads ($1.8B+ ad sales, 30+ Java/Python services, GAM + internal ad server integration); DoorDash ads sales forecasting ($700M+ revenue)
2. **Full-stack backend depth** — Java, Python, Go, TypeScript/React; gRPC/REST/GraphQL; GCP/AWS/Kubernetes; data pipelines (Python/Airflow ETL, Iceberg/S3/Parquet data lake), NoSQL schema design
3. **Production reliability & security** — SLOs-as-code (Terraform), Grafana/ClickHouse dashboards, Chronosphere/Rootly alerting; built the data tool for a major 2025 cybersecurity incident response; $4.4M incident save at Spotify
4. **AI tooling leadership** — drove org-wide AI adoption, harness engineering / software factory practices, 5-10x build-time reduction
5. **Technical leadership & communication** — architecture/strategy for enterprise SaaS migration ($20M+ savings), aligning product/design/10+ partner teams, mentoring, design reviews
6. **Entrepreneurial range** — founded Forcecode (2,700+ users), greenfield + legacy modernization

## Approach

### 1. Rewrite `cover-letter.tex` body

Keep the Awesome-CV template structure/format:
- `\recipient`, `\lettertitle`, `\letteropening` etc. become clearly-marked placeholder blocks with comments (e.g. `% TODO: per-application`) since they must be filled per company
- Refactor contact info to `\input{env.tex}` + `\envaddress`/`\envphone`/`\envemail` macros (matching `resume.tex`) so there's one source of truth
- Letter body using the template's `\lettersection` blocks:
  - **About Me** — generic intro: senior engineer, 6+ years, backend systems at scale in ads/revenue domains; one-line hook with a `[COMPANY]`-style placeholder for the role-specific sentence to tweak
  - **Why Me?** — the meat: condensed paragraphs covering strengths 1–5 above with concrete metrics
  - **Why [Company]?** — short section with LaTeX-commented guidance and a bracketed placeholder paragraph to customize per posting
- Add a header comment block documenting how to use the template (copy into `applications/`, fill placeholders, build)

### 2. Per-application archive: `applications/` directory

- Add `applications/` to `.gitignore`
- Structure: `applications/<company>-<role-slug>/cover-letter.tex` (one dir per application; PDF output lands alongside, already covered by `*.pdf` ignore — but these PDFs live in an ignored dir anyway)
- **Compile mechanics** (decided: scaffold script + symlinks):
  - Helper script `new-application.sh <company> [role-slug]` creates `applications/<company>-<role-slug>/`, copies `cover-letter.tex` into it, and symlinks `awesome-cv.cls` + `env.tex` from the repo root
  - Each application dir compiles standalone: `cd applications/<dir> && latexmk -xelatex cover-letter.tex` (or plain `xelatex`); the `latexrelease` pin and xelatex magic comments travel with the copied file
  - Build artifacts (`*.aux`, `*.log`, `*.pdf`, etc.) land inside the already-gitignored `applications/` dir, so no extra ignore rules needed
- Add `$do = ('resume.tex', 'cover-letter.tex');` to `.latexmkrc` so the generic letter builds with the rest
- Small `applications/README.md`... note: whole dir is gitignored, so usage docs go in the repo-root `README.md` (or header comments in `cover-letter.tex`)

## Files to Modify

- `cover-letter.tex` — rewrite body + env.tex refactor + usage comments
- `.gitignore` — add `applications/`
- `.latexmkrc` — add cover-letter targets / TEXINPUTS depending on chosen option
- `new-application.sh` (new) — scaffold a per-company copy with symlinks to `awesome-cv.cls` and `env.tex`
- `README.md` — document the generic letter + applications workflow

## Steps

- [x] Rewrite `cover-letter.tex`: env.tex input, placeholder recipient/title block, About Me / Why Me / Why [Company] sections with real content
- [x] Verify it compiles (`latexmk -xelatex cover-letter.tex`) and fits on one page
- [x] Set up `applications/` mechanics: `new-application.sh` scaffold script (copy + symlinks)
- [x] Update `.gitignore` and `.latexmkrc`
- [x] Create one sample application dir (e.g. the Netflix one from last week) to prove the workflow compiles end-to-end
- [x] Document workflow in `README.md`

## Verification

- `latexmk -xelatex` at repo root builds `resume.tex` and generic `cover-letter.tex` cleanly
- A copy under `applications/<company>/` compiles to PDF with correct header (env.tex contact info) and no missing-file errors
- `git status` shows nothing under `applications/`
- Generic PDF reads as one page, no lorem ipsum remains

## Decisions (confirmed with user)

1. **Body style**: keep the template's `\lettersection` blocks (About Me / Why Me / Why [Company])
2. **Compile mechanics**: scaffold script + symlinks (`awesome-cv.cls`, `env.tex`); each application dir compiles standalone
3. **Metrics**: keep concrete numbers ($1.8B, $700M, $20M, 5-10x, $4.4M)
