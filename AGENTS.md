# Agent Operating Guide

This repo is a single-page OWAS + Snook Table ergonomics assessment tool. Treat it as a product surface, not a throwaway demo.

## Mission

- Improve `auto_ergonomics_assessment.html` as the primary app.
- Preserve the Korean user experience and the OWAS/Snook domain language.
- Keep the app usable by opening the HTML file directly in a browser.
- Prefer small, verifiable changes over broad rewrites.

## Fast Context

- Primary app: `auto_ergonomics_assessment.html`
- Reference examples: `samples/`
- User images for manual checks: `input_images/`
- Original source material: `인간공학 근골격계질환 및 실습 자료OWAS, Snook Tables 편집본_260508_140655.pdf`
- Current prompt/task notes: `prompts/TODO.md`
- Project context: `docs/CONTEXT.md`
- Codex and permission workflow: `docs/CODEX_AGENTIC_YOLO.md`

Some older files display Korean text as mojibake in terminal output. Do not rewrite Korean copy unless you have opened the file with UTF-8 and verified the rendered browser text.

## Development Loop

1. Read `docs/CONTEXT.md` before changing behavior.
2. Inspect the relevant section of `auto_ergonomics_assessment.html`.
3. Make the smallest coherent change.
4. Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools/validate-site.ps1
```

5. Manually open `auto_ergonomics_assessment.html` when layout, image rendering, drag/drop, canvas, or pose detection is touched.

## Quality Bar

- No broken local asset references.
- No visible overlap at common desktop and mobile widths.
- Controls must be complete enough for actual assessment: photo input, demo image path, OWAS values, Snook values, manual correction, and export must remain reachable.
- Use existing vanilla HTML/CSS/JS patterns unless adding a dependency clearly reduces risk.
- If changing formulas, table values, or category thresholds, document the basis in `docs/CONTEXT.md`.

## Permissions

- Safe autonomous commands: file listing, text search, static validation, reading docs, and editing files in this repo.
- Ask before deleting files, changing authentication files, editing files outside this repo, or using full-access Codex modes.
- Network use is acceptable only for existing CDN runtime dependencies or explicit research. Prefer local files for development.

## Agentic Mode

When asked to work autonomously, keep moving until the app is improved and validated. Do not stop at a proposal when the requested work can be implemented locally.

For larger changes, keep a short checklist and update it as work completes:

- Context read
- Implementation done
- Harness passed
- Manual/browser risk noted

