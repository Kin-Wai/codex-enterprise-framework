# Changelog

## 1.5.0 - 2026-07-10

- Added project-level skill override guidance for Superpowers workflows.
- Defaulted user-facing Markdown document filenames to Chinese short titles.
- Clarified that TDD is opt-in or reserved for high-risk changes, not the default for every implementation.
- Updated Codex, Claude Code, Gemini CLI, and Cursor entry files with the same skill override preferences.

## 1.4.0 - 2026-07-10

- Added `--uninstall` and `--yes` options to `scripts/setup.sh`.
- Added safe global uninstall with backups before removing framework files.
- Added safe project uninstall for generated AI entry files and Cursor rules.
- Documented uninstall commands, backups, and preserved user files in README.

## 1.3.0 - 2026-07-10

- Added optional multi-session handoff templates and project handoff index support.
- Updated installer to create `.codex/handoffs/README.md` without generating task handoffs by default.
- Documented explicit handoff generation and resume flows in README.
- Added handoff trigger boundaries to global rules and AI entry adapters.

## 1.2.0 - 2026-07-10

- Added lightweight project entry adapters for Codex, Claude Code, and Gemini CLI.
- Updated project installer to create `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md` alongside Cursor rules.
- Consolidated Cursor rules into a single lightweight `00-codex-enterprise.mdc` entry.
- Updated installer to back up and remove legacy Cursor rule files during project installation.
- Refined context loading into lightweight, standard, and full modes to reduce unnecessary token usage.
- Changed templates and output/workflow rules to load only when explicitly needed.
- Split design templates into core and extended files for lower default token cost.

## 1.1.1 - 2026-07-10

- Added context budget rules to `AGENTS.md` to prevent loading all framework rules on every task.
- Updated workflow guidance to use lazy loading and report which rule files were actually loaded.
- Documented token-friendly usage patterns in README.

## 1.1.0 - 2026-07-10

- Added missing global rule files for Database, Redis, RabbitMQ, Review, Performance, Security, and Hyperf.
- Upgraded installer to support global install, project install, custom target paths, backups, and verification.
- Expanded Cursor rule globs beyond PHP files so docs, SQL, config, Composer, and project initialization tasks load the framework.
- Strengthened design, plan, review, and project initialization templates with evidence, acceptance criteria, validation, rollback, and monitoring sections.
- Rewrote README with local installation and day-to-day usage flows.

## 1.0.0 - 2026-07-10

- Initial framework with global router, PHP/ThinkPHP/Git/output rules, templates, Cursor rules, setup script, and example PROJECT.md.
