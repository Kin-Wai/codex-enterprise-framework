# Local Install Upgrade Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the framework immediately usable for local installation and first project adoption.

**Architecture:** Keep the existing global-router design. Add the missing V2 rule files referenced by `AGENTS.md`, split global and project installation behavior in `scripts/setup.sh`, and tighten templates so AI output includes evidence, verification, rollback, and operational checks.

**Tech Stack:** Bash, Markdown, Cursor `.mdc` rules, Codex/Cursor project context files.

---

### Task 1: Add Missing Global Rule Files

**Files:**
- Create: `global/DATABASE.md`
- Create: `global/REDIS.md`
- Create: `global/RABBITMQ.md`
- Create: `global/REVIEW.md`
- Create: `global/PERFORMANCE.md`
- Create: `global/SECURITY.md`
- Create: `global/HYPERF.md`

- [ ] **Step 1: Add concrete enterprise PHP rules**

Create each missing file with scoped rules for MySQL 5.6, Redis, RabbitMQ, code review, performance, security, and Hyperf.

- [ ] **Step 2: Verify routing files exist**

Run: `for f in DATABASE REDIS RABBITMQ REVIEW PERFORMANCE SECURITY HYPERF; do test -f "global/$f.md"; done`
Expected: exits with status 0.

### Task 2: Upgrade Installer

**Files:**
- Modify: `scripts/setup.sh`

- [ ] **Step 1: Replace single-mode installer with argument-based installer**

Support:
- `bash scripts/setup.sh`
- `bash scripts/setup.sh --project /path/to/project`
- `bash scripts/setup.sh --no-global --project /path/to/project`

- [ ] **Step 2: Add backup and verification**

Before overwriting existing files, create timestamped backups under `~/.codex/backups/`. After copying, verify required global files and project rule files.

- [ ] **Step 3: Validate installer syntax**

Run: `bash -n scripts/setup.sh`
Expected: exits with status 0.

### Task 3: Improve Templates And Cursor Rules

**Files:**
- Modify: `templates/design.md`
- Modify: `templates/plan.md`
- Modify: `templates/review.md`
- Modify: `templates/init-project.md`
- Modify: `cursor/rules/00-codex-agent.mdc`
- Modify: `cursor/rules/01-project-context.mdc`
- Modify: `cursor/rules/02-output-quality.mdc`

- [ ] **Step 1: Add enterprise delivery fields**

Add acceptance criteria, test plan, impact analysis, rollback, monitoring, evidence requirements, and verification commands.

- [ ] **Step 2: Make Cursor rules trigger outside PHP files**

Expand globs so project initialization, docs, config, SQL, and composer changes also load the framework rules.

### Task 4: Update Docs And Repo Hygiene

**Files:**
- Modify: `README.md`
- Create: `.gitignore`
- Create: `CHANGELOG.md`
- Create: `VERSION`

- [ ] **Step 1: Document local installation path**

Update README with global install, project install, local verification, and day-to-day prompts.

- [ ] **Step 2: Add basic repo hygiene files**

Add `.gitignore`, `CHANGELOG.md`, and `VERSION`.

### Task 5: Verify Local Install Dry Run

**Files:**
- Read: all changed files

- [ ] **Step 1: Run shell syntax check**

Run: `bash -n scripts/setup.sh`
Expected: exits with status 0.

- [ ] **Step 2: Run installer against a temp project**

Run: `tmpdir="$(mktemp -d)"; bash scripts/setup.sh --target "$tmpdir/codex-home" --project "$tmpdir/project"; test -f "$tmpdir/codex-home/AGENTS.md"; test -f "$tmpdir/project/.cursor/rules/00-codex-agent.mdc"`
Expected: exits with status 0.

- [ ] **Step 3: Check required files exist**

Run: `for f in global/{AGENTS,WORKFLOW,LANGUAGE,OUTPUT,GIT,PHP,THINKPHP,DATABASE,REDIS,RABBITMQ,REVIEW,PERFORMANCE,SECURITY,HYPERF}.md templates/{design,plan,review,init-project}.md; do test -f "$f"; done`
Expected: exits with status 0.
