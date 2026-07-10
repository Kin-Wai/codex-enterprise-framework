# Changelog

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
