# elelem

Install rules and workflow skills for Claude Code, Codex and OpenCode v2.

## Quick Start

```sh
./install.sh
```

Choose a harness, a project or user installation, language packs and skills. Common rules always install. Language packs start unselected and skills start selected. Running the installer again for the same target updates its selections and removes files you deselect.

## Codex and OpenCode

Both harnesses discover [the same skills](https://opencode.ai/docs/skills) in `.agents/skills/`. The installer copies each selected skill directory unchanged, including supporting files. It leaves `opencode.json`, `opencode.jsonc` and `config.toml` alone.

### Project Scope

Choose Codex, OpenCode or both. All three choices install the same files, so one project installation serves both harnesses.

```text
<project>/
├── AGENTS.md
└── .agents/
    ├── rules/
    │   ├── common/
    │   └── python/
    └── skills/
        └── work-tdd/
            └── SKILL.md
```

The installer adds a marked section to `AGENTS.md`. Keep your own text outside the markers. OpenCode uses [AGENTS.md in preference to CLAUDE.md](https://opencode.ai/docs/instructions) in the same directory. Codex gives a non-empty `AGENTS.override.md` priority over `AGENTS.md`.

### User Scope

Choose Codex, OpenCode or both to select which guides to install.

- Codex reads `$CODEX_HOME/AGENTS.md`, normally `~/.codex/AGENTS.md`.
- OpenCode reads `$XDG_CONFIG_HOME/opencode/AGENTS.md`, normally `~/.config/opencode/AGENTS.md`.

Both use `~/.agents/rules/` and `~/.agents/skills/`. Adding a second guide or changing selections updates all guides for that user installation. Both harnesses can discover the shared skills even if you install only one guide.

### How Rules Load

The managed section contains the common rules in full. It tells the agent to read the selected language rules when working on matching files. This depends on the agent following the instructions. The installer checks that the project guide fits within [Codex’s default 32 KiB budget](https://developers.openai.com/codex/guides/agents-md/). Additional nested guides also count towards the project budget.

Links inside each skill resolve from its own directory. For example, `../../rules/common/testing.md` from `.agents/skills/work-tdd/SKILL.md` reaches `.agents/rules/common/testing.md`. The installer adjusts links in the embedded rules for each guide’s location.

### Existing Files

Keep the installer checkout and its ignored `.elelem-manifests/` directory. It records the installed files and managed section for each target. The shared installer stops if a destination file is unmanaged or an installed file or section has changed. Save any local changes and move conflicting files aside before retrying. Leave unrelated skills in place.

OpenCode’s native skill directories take precedence over `.agents/skills/`. If you have an existing native elelem installation, use `./uninstall.sh` to remove it first. Check the OpenCode configuration for unused instruction globs afterwards. OpenCode can also discover skills from `.claude/skills/` when an ID is absent from `.agents/skills/`.

## Claude Code

Choose user scope for `~/.claude/` or project scope for `<project>/.claude/`. The installer copies rules under `rules/` and skills under `skills/`. Claude Code loads common rules unconditionally and uses the language rules’ `globs:` frontmatter for matching files.

User-scope path activation has a [known issue](https://github.com/anthropics/claude-code/issues/21858). Prefer project scope if you rely on language packs.

## Uninstalling

```sh
./uninstall.sh
```

Review the removal plan for each target. Select **Proceed with removal** to confirm. An unselected prompt leaves that target in place.

A project has one shared guide. User guides can be removed separately. The last removal for a target removes its managed rules and skills. Text outside the managed section and unrelated files remain. The uninstaller also recognises `.elelem-manifest-claude` and `.elelem-manifest-opencode`. It never edits OpenCode configuration.

## Writing a New Language Pack

Create `rules/<language>/<topic>.md` and start the file with the only frontmatter format that is known to work reliably:

```yaml
---
globs: pattern1, pattern2, pattern3
---
```

Critical rules (per [claude-code#17204](https://github.com/anthropics/claude-code/issues/17204)):

- Field name MUST be `globs`, not `paths`
- Value MUST be a single unquoted string of comma-separated glob patterns
- Do NOT use a YAML list (`- "**/*.ts"`), quoted strings, or JSON array syntax; they silently fail to match
- A single-pattern value is fine: `globs: **/*.php`

Working:

```yaml
#file: noinspection YAMLUnresolvedAlias
---
globs: **/*.ts, **/*.tsx, **/*.js
---
```

Broken:

```yaml
---
paths:
  - "**/*.ts"
  - "**/*.tsx"
---
```

## Verification

Start a new session in the target project. For Codex, inspect `codex debug prompt-input` for common rule text and the installed skill names. For OpenCode, check the skill picker and ask which instructions apply. For Claude Code, run `/memory`.
