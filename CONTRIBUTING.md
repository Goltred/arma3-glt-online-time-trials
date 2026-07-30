# Contributing

Thanks for taking an interest in **GLT Online Operational Trials**. This is a public Arma 3 mod repo: contributions are welcome when they go through a clear, reviewable path.

## How to contribute

1. **Fork** the repository and create a branch from `main` for your change.
2. Keep the change focused — one bugfix or one feature per pull request when you can.
3. Open a **pull request** against `main`. Describe what you changed and why.
4. Expect review before merge. Direct pushes to `main` are not the contribution path.

Issues for bugs or clear feature ideas are fine. Prefer a short reproduction (mission setup, RPT lines, SP vs dedicated) over a vague “it broke.”

## Good practices

- **Read before you write.** Start with `README.md` and `AGENTS.md` for architecture, data shapes, and settled design choices. Do not silently reverse those without discussion.
- **Small diffs.** Prefer minimal blast radius. Match existing naming (`heli` in run state, `allowedHelis`, etc.), SQF style, and comment density.
- **Reuse, don’t duplicate.** Extend existing helpers and Eden `#include` patterns instead of parallel copy-paste variants.
- **Public array layouts are contracts.** If you change indices on `GLT_Trials_trials`, `trialsById`, or `GLT_Trials_activeRunsPublic`, update every consumer (`select N`, `param [N, …]`, comments). Grep the repo after layout changes.
- **SQF scoping.** Nested `call { … }` does not see outer `private` variables. Pass data with `params` or a named `GLT_Trials_fnc_*` — see `AGENTS.md`.
- **MP / dedicated mindset.** Registration waits for Eden variables; server-authoritative runs and course visibility matter. Prefer testing dedicated or at least multiplayer when you touch init, registration, ticks, or hide/show.
- **Do not commit secrets or junk.** Keep credentials, Steam keys, local zips, editor temp files, and build artifacts out of the PR. Respect `.gitignore`.
- **License and attribution.** Source is GPL-2.0-or-later. Third-party or Bohemia assets stay under their owners’ rights — if you add external code or assets, include license and attribution in the PR (see `README.md`).
- **Docs only when needed.** Do not expand markdown unless the change introduces a new global contract, Eden object, or breaking layout — then update `AGENTS.md` in the same PR.

## AI agents and vibe-coding

**AI-assisted contributions are accepted and encouraged.**

This project is partly a learning space for how “vibe-coding” works in a niche stack (Arma 3, SQF, Eden, CBA, dedicated MP). Using Cursor, Copilot, Claude, or similar tools to draft and iterate is welcome — the same way much of this codebase was built.

What still matters:

- You (the human) own the PR: you understand the intent, you can explain the change, and you are responsible for what lands.
- Point the agent at `AGENTS.md` and relevant SQF before large edits. Treat that file as project ground truth.
- Prefer agents that **read the repo** and make small, reviewable diffs over paste-in rewrites.
- Call out AI-heavy PRs briefly if it helps review (“agent-assisted refactor of X; I verified Y in-game”).
- Do not let the agent invent new architecture or public array layouts without matching existing consumers and updating docs.

Human-written and AI-assisted work are reviewed the same way: correctness, scope, MP safety, and fit with settled design.

## What usually gets merged faster

- Bug fixes with clear before/after behavior
- Small UX or HUD clarity improvements that match existing wording style
- Eden/config fixes that preserve attribute uniqueness and shared includes
- Tests, repro notes, or RPT-backed diagnostics that help maintainers

## What usually needs discussion first

- New segment types or large Eden surface area
- Changes to enable/disable, course visibility, or run lifecycle
- Persistence / leaderboard schema changes
- Anything that rewrites public trial or active-run row layouts

Open an issue or draft PR early if you are unsure.

## Code of conduct (short)

Be respectful in issues and PRs. Argue about the code, not the person. Abuse or spam will be moderated.
