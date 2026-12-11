# Authoring This Repository

This file governs how to author elelem's own content, the rules and skills under `rules/` and `skills/`. It is never installed by `install.sh` and never ships to a user's `~/.claude/` or `<project>/.claude/`. `README.md` covers using and installing elelem; this file covers building it.

## Two Audiences

`rules/` and `skills/` ship to, and govern, OTHER repositories once a user runs `install.sh` against them. This file governs authoring INSIDE elelem itself: it is what a human or Claude reads while adding or changing a rule or a skill in this tree. The two audiences are never the same repository at the same time. Do not blur them, for example by putting installer or authoring guidance into a rule file, or by putting authoring conventions into `README.md` where an installing user, not an authoring Claude, is the reader.

## The Load Model

Nothing is in context by default. Each file class enters context only under the condition listed below.

| File class                              | In context when                                        |
|-----------------------------------------|--------------------------------------------------------|
| `CLAUDE.md`                             | Always, in this repository                             |
| `rules/common/*.md`                     | Always, once installed                                 |
| `rules/<lang>/*.md`                     | The agent works on a matching file                     |
| `skills/<name>/SKILL.md`                | That skill is invoked                                  |
| Sibling files in a skill folder         | `SKILL.md` instructs a Read                            |
| A section of another skill's `SKILL.md` | The citing `SKILL.md` instructs a Read of that section |

## Canonical Home and Duplication

Content has exactly one canonical home. Finding the same content in two or more places is one of two things:

- **Duplication**, the same content in two or more homes, is a defect whether or not sync notes link the copies. Fix it: pick the canonical home and make every other occurrence a reference to it.
- **Load-bearing structure**, two files sharing a shape (a heading layout, a table skeleton) but carrying different content, is not duplication at all and needs no reconciling.

Where canonical content must reach a dispatched agent, embed a placeholder in the skill's `SKILL.md` prompt template. Fill it at dispatch from the canonical source. Two placeholders use always-on rules:

- `[SEVERITY_TABLE]`: `work-review-request` uses the severity table in `rules/common/code-review.md`.
- `[TEST_VALUE_RULE]`: `work-tdd` uses the Meaningful Assertions section of `rules/common/testing.md` for its auditor.

## Where New Content Belongs

| New content is...                                       | It belongs in...                                              |
|---------------------------------------------------------|---------------------------------------------------------------|
| An iron law, binding on every repo that installs it     | `rules/common/`                                               |
| A procedure, the steps a skill runs                     | `skills/<name>/SKILL.md`                                      |
| Procedural rules that bind only while one skill runs    | that skill's own `SKILL.md`, at the step where they bite      |
| A procedure one skill owns that another skill also runs | the owning `SKILL.md`, which the other skill Reads by section |
| Anything else two or more skills need                   | `rules/common/`, whose always-on presence serves them all     |
| Text pasted verbatim into a dispatched agent            | a prompt template embedded in the dispatching `SKILL.md`      |
| Reference material a skill needs only sometimes         | a sibling file in that skill's folder, read on demand         |

## Installer Blast Radius

`install.sh` copies every file it finds under each selected skill folder, with no extension filter. Anything placed inside a skill folder ships to a user's install, whatever its name or purpose. This is why `evals/` sits outside `skills/`: eval fixtures exercise skills in this repository and MUST NOT be copied out alongside them.

## Verification

There is no test runner for markdown content; a change here is proven by a command, not a test suite.

- A change to a rule or a skill: run `_tests/run_reference_tests.sh`.
- A change to the installer: run `_tests/run_install_claude_tests.sh` and `_tests/run_install_opencode_tests.sh`.

The reference checker only resolves cross-references written as relative paths (`./` or `../`). A bare-prefix reference, for example `rules/common/code-review.md` written without a leading `../`, is invisible to it: a broken one passes silently. The checker is a guard against one class of broken reference, not a complete one.

## Portable Skills

Write instructions for the action the agent needs to take. Keep reviewer prompts as plain text. The installer copies skills unchanged for Claude Code, Codex and OpenCode. Keep any necessary distinctions between built-in agent roles in `rules/common/subagents.md`.

Refer to optional skills by their installed name and identify the section to use when needed. A skill can link to its supporting files and to common rules because they install with it. Keep links in common rules relative to their directory, using `./` for siblings. The installer adjusts those links in the copy embedded in each `AGENTS.md`. Codex and OpenCode use a list of language patterns in that guide to decide which additional files to read.

## Authoring Conventions No Installed Rule Enforces

Two conventions apply to every file under `rules/` and `skills/`, and neither is enforced by anything a user installs; they hold only because this file states them.

- `MUST` / `MUST NOT` / `SHOULD` / `MAY` are used in the RFC 2119 sense.
- Cross-references are written as relative paths from the CITING file's own location, for example `../../rules/common/debugging.md` from inside `skills/debug-investigation/SKILL.md`, so they resolve both from this repository and from an installed tree.

These two conventions previously lived in `README.md`. They have moved here because `README.md` is read by a human setting up the project, not by Claude authoring it, and `CLAUDE.md` is the file that is always in context in this repository.
