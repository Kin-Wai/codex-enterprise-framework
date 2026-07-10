# Project Claude Code Entry

Use this file as the project-level entry for Claude Code.

## Load Order

1. Read `~/.codex/AGENTS.md` as the global router.
2. Read `.codex/PROJECT.md` when it exists.
3. Load extra `~/.codex/*.md` files only when the task clearly matches the router.

## Token Budget

- Do not read all global rules for safety.
- Do not read templates unless the user asks for a formal design, plan, or review.
- For simple questions and small changes, use lightweight mode: project facts plus directly related files.
- Read or write `.codex/handoffs/` only when the user asks to hand off, resume, or restore context.
- Use Chinese short filenames for user-facing Markdown docs by default.
- Do not force TDD by default; use TDD only when the user asks or the change is high risk.

If `~/.codex/AGENTS.md` is missing, ask the user to run the framework installer before continuing with project-specific assumptions.
