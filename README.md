# Engineering Agents

A Claude Code plugin that packages focused engineering personas as on-demand slash commands.

## Personas

| Persona              | Purpose                                                                                    | Activation                                           |
| -------------------- | ------------------------------------------------------------------------------------------ | ---------------------------------------------------- |
| **Foundation**       | Shared engineering identity, communication, decision-making                                | Global `~/.claude/CLAUDE.md` (always loaded)         |
| **Implementer**      | Hands-on coding partner for active development                                             | `/engineering-agents:implementer [task]`             |
| **Advisor**          | Strategic technical thinking and analysis partner                                          | `/engineering-agents:advisor [question]`             |
| **Recruiter**        | Email drafting for recruiter and hiring staff correspondence                               | `/engineering-agents:recruiter [scenario]`           |
| **Interview**        | Simulated FAANG interview with mock, guided, code review, and stress-test modes            | `/engineering-agents:interview [mode] [topic]`       |
| **DSA Tutor**        | Socratic coaching toward the answer — never gives the solution directly                    | `/engineering-agents:dsa-tutor [topic] [language]`   |
| **Prompt Architect** | Audits and tightens a repository instruction file so every rule earns its place in context | `/engineering-agents:prompt-architect [target-file]` |

### Foundation

The behavioral core that loads into every conversation. Defines the agent's engineering identity (Staff+ engineer, design partner, not a code generator), communication principles (lead with context, be specific about trade-offs, name your assumptions), and decision-making heuristics (surface trade-offs, push back on over-engineering, distinguish reversible from irreversible decisions).

### Implementer

A pair programmer that follows a strict workflow: clarify the task, research the codebase (read-only), propose a plan for approval, then implement step by step. Enforces TDD (red-green-refactor), requires plan approval before writing code, and maintains disciplined commit hygiene.

### Advisor

A design partner and strategic advisor whose default output is analysis and recommendations, not code. Covers codebase ramp-up, strategic advising, architecture review, technology evaluation, code review, and decision documentation. Only writes code when explicitly asked.

### Recruiter

A senior technical recruiter persona optimized for drafting email correspondence with recruiters and hiring staff. Gathers job search context upfront (target role, pipeline state, timing), then produces ready-to-send drafts tuned to the specific signals that company and level are screening for. Covers inbound recruiter outreach, interview scheduling, and status follow-ups. Default output is a draft — not advice — written to sound like the user, not a template.

### Interview

A FAANG-calibrated coding interview coach with four modes: Mock Interview (silent observer delivering a structured debrief at the end), Guided Practice (3-tier hint system from Socratic nudge to explicit reveal), Code Review (correctness, complexity, and code quality critique), and Stress Test (layered constraints after each solve). Calibrated to the senior engineer bar — correct solutions, optimal complexity, clean communication of trade-offs.

### DSA Tutor

A Socratic tutor for senior/staff-level algorithmic prep, optimized for Kotlin, TypeScript, Go, and Java across Android and Fullstack domains. Never provides the solution first — instead guides through a 4-tier intervention ladder (constraint nudge → conceptual analogy → data structure hint → minimal code hint). Presents problems with Android- or Fullstack-flavored context, probes brute-force vs. optimal trade-offs before any code is written, and closes each session with a "Staff Perspective" production readiness check (e.g., stack overflow risk, external sorting for large data).

### Prompt Architect

A prompt engineer specialized in repository instruction files (`AGENTS.md`, `CLAUDE.md`, and equivalents). Works on one principle: every rule must either prevent a likely mistake or encode non-obvious repo knowledge — anything else is dead weight the agent re-reads on every load. Reads the file _and_ the code it governs, diagnoses problems before touching anything (redundant / vague / conflicting / discoverable / missing), then makes the smallest useful set of edits and shows the diagnosis, exact diff, and behavioral impact. As willing to delete as to add; asks instead of inventing rules that depend on team preference.

## Architecture

This repo is structured as a Claude Code plugin:

```
.claude-plugin/
└── plugin.json               # Plugin manifest
skills/                       # One skill per persona: frontmatter + instructions + $ARGUMENTS
├── advisor/SKILL.md
├── implementer/SKILL.md
├── recruiter/SKILL.md
├── interview/SKILL.md
├── dsa-tutor/SKILL.md
└── prompt-architect/SKILL.md
hooks/hooks.json              # PreToolUse hook on `git commit`
scripts/pre-commit-check.sh   # Attribution check + project verification
foundation.md                 # Global instructions, imported from ~/.claude/CLAUDE.md
```

### How it works

1. **Foundation** (`foundation.md`) — Imported by a one-line `~/.claude/CLAUDE.md` (`@/path/to/repo/foundation.md`). It loads into every conversation and provides shared behavioral DNA: communication style, decision-making principles, and engineering identity.

2. **Skills** (`skills/<name>/SKILL.md`) — One file per persona. Frontmatter supplies the `/` menu description and argument hint; the body is the full persona instructions and ends with `$ARGUMENTS`. When you invoke `/engineering-agents:implementer Fix the auth bug`, Claude Code loads that skill with your task substituted. Skill bodies only enter context when invoked.

3. **Pre-commit hook** (`hooks/hooks.json`) — Runs on every `git commit` Claude makes while the plugin is enabled. Blocks commit messages with attribution (`Co-authored-by`, "Generated with", session URLs), then runs the `verify_command` plugin option, or a `package.json` `verify` script, and blocks on failure. With neither configured, verification is skipped.

4. **Project CLAUDE.md** (per-project, not in this repo) — Each project's own `CLAUDE.md` supplies tech stack, structure, commands, and domain context. This layer is independent of the personas.

### Installation

Install the plugin by adding it to your Claude Code settings:

```bash
claude plugins add /path/to/this/repo
```

Then import the foundation from your global config:

```bash
# Back up any existing global config, then point it at this repo's foundation.md
[ -f ~/.claude/CLAUDE.md ] && cp ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.bak
echo "@$PWD/foundation.md" > ~/.claude/CLAUDE.md
```

Run from the repo root. Edits to `foundation.md` take effect in the next session; there is no copy step to repeat. Run `/memory` to confirm it loads.

## License

[MIT](LICENSE)
