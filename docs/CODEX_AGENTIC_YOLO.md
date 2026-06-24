# Codex Agentic YOLO Workflow

This document describes how to run Codex more autonomously while keeping a recoverable workflow.

## Default Interactive Mode

Use this for normal development:

```powershell
codex -C "C:\Users\82106\Desktop\오와스 스눅테이블" --sandbox workspace-write --ask-for-approval on-request
```

This lets the agent edit the repo and request approval only when it needs broader access.

## Non-Interactive Agent Run

Use this when the task is clear and should run to completion:

```powershell
codex exec -C "C:\Users\82106\Desktop\오와스 스눅테이블" --skip-git-repo-check --sandbox workspace-write --ask-for-approval never "Improve the OWAS/Snook app, run tools/validate-site.ps1, and summarize changes."
```

This avoids approval prompts but keeps the agent inside the workspace sandbox.

## Full YOLO Mode

Use only inside an external sandbox, disposable VM, or repo copy:

```powershell
codex exec -C "C:\Users\82106\Desktop\오와스 스눅테이블" --skip-git-repo-check --dangerously-bypass-approvals-and-sandbox "Implement the requested change, validate it, and summarize exactly what changed."
```

This disables Codex approval prompts and sandboxing. It is fast, but it can modify files outside the project if the prompt or commands go wrong.

## Recommended Harness

Run the static harness after every change:

```powershell
powershell -ExecutionPolicy Bypass -File tools/validate-site.ps1
```

The harness checks:

- Required project files.
- HTML structure.
- Local asset references.
- Sample image references.
- Basic presence of OWAS, Snook, canvas, upload, and script logic.

It does not replace browser testing for layout, pose detection, drag/drop, or canvas drawing.

## Permission Policy

Pre-approved for autonomous work:

- Read files in this repo.
- Edit files in this repo.
- Run `rg`, `Get-ChildItem`, `Get-Content`, and the validation harness.
- Open local HTML manually when the environment allows it.

Requires explicit human approval:

- Delete files.
- Edit `C:\Users\82106\.codex\auth.json`, `cap_sid`, session DBs, or logs.
- Use `--dangerously-bypass-approvals-and-sandbox`.
- Install global packages or modify system PATH.
- Upload user files or use network services beyond existing CDN runtime dependencies.

## Codex Config Notes

Current useful CLI flags discovered locally:

- `--sandbox read-only|workspace-write|danger-full-access`
- `--ask-for-approval untrusted|on-failure|on-request|never`
- `--skip-git-repo-check`
- `--dangerously-bypass-approvals-and-sandbox`
- `-c key=value` for temporary config overrides

Prefer command-line overrides for YOLO runs instead of permanently weakening `~/.codex/config.toml`.

