# Flavor Neo Loop

## Purpose

Keep SARView small, honest about its capabilities, and verified before release.

## Cycle

1. **Plan** — update `TODO.md`, record material decisions in `ADRs/`, and define observable acceptance checks in `TESTS.md`.
2. **Build** — make the smallest reversible implementation change.
3. **Verify** — run every relevant command in `TESTS.md`; record the command and result in `PROGRESS.md`.
4. **Independent review** — use a fresh reviewer for architecture, test coverage, and documentation consistency when changes span multiple concerns.
5. **Revise** — fix only the reported deltas, then repeat verification. Stop after three review rounds and document unresolved risk in `OPEN_QUESTIONS.md`.
6. **Release** — follow `DEPLOY.md` only after the checks pass.

## Guardrails

- SARView is a viewer. Do not describe a display stretch as scientific processing.
- Never overwrite source imagery; all renderings are temporary or explicitly exported.
- Do not add package dependencies without recording the decision in an ADR.
- Keep the default path native and lightweight.
