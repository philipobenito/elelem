# Subagents

Subagents are read-only. They inspect evidence and return findings to the lead.

## Authorisation

For ticket writes, follow [Ticketing Systems](./ticketing.md). For other tool calls, including dispatches, a user request, an installed rule or an invoked skill must authorise the call. Subagents inherit the task's permission limits.

## Boundaries

- **Privilege.** No `sudo` or elevated-privilege commands; surface elevation needs to the human partner.
- **Model identifiers.** You **MUST NOT** write a model identifier you have not confirmed the current environment exposes; constructing one from a pattern is inventing it.
- **Agent types.** Use a built-in subagent with fresh context. For design review use the planning or exploration role. For code review and test audits use the general-purpose role. In OpenCode these roles are `explore` and `general`. In Claude Code they are `Plan` and `general-purpose`. In Codex start a fresh agent without inheriting the conversation. Never use an installed or plugin-supplied definition.
- **Skills.** Delegated agents do not run skill discovery; the orchestrator owns skill invocation. A skill named in the dispatch prompt is invoked; otherwise none.

## Context Isolation

A delegated agent starts from a clean slate. Provide exactly what it needs: the task, content pasted rather than referenced, acceptance criteria, constraints. You **MUST NOT** tell an agent to discover context you already hold. Inherit the session model unless the user requests another. Wait for the report before acting on it.
