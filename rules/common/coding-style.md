# Code Style

## Consistency

Before creating a file, inspect files that perform the same role and check how the project runs them. You **MUST** follow established patterns, including the language, interpreter and tooling for that role, unless the user requests or approves a departure. If continuous integration scripts run under `sh`, write the next one for `sh`, even if Python is available. Use the project's configured formatters and linters.

## Comments

Include comments that a language rule requires. Otherwise, comment only when code alone cannot explain an external workaround or measured optimisation. Cite the issue or benchmark. In tests, allow only required comments and regression ticket references.

Use docblocks only for project generators, framework requirements, published API examples or contracts that types cannot express.

## Functions and Naming

Give each function one purpose that its name describes. Use full words unless an abbreviation is ubiquitous. Name booleans as predicates, such as `isActive`.

## YAGNI

Implement only what the task requires. Handle failures the requested behaviour can encounter. Omit unrequested flags and speculative abstractions. Report unrelated issues without fixing them.

## Dependencies

You **MUST NOT** add a runtime or development dependency without explicit user approval. Explain why existing tools are insufficient and give the package name, version, licence, maintenance status and approximate size.

For a new dependency, check the package registry and prefer the latest stable release compatible with the project. If proposing an older release, explain why in the approval request.

## Security

Validate untrusted input at trust boundaries. Encode output as its destination requires. Use parameterised queries. You **MUST NOT** commit credentials, keys or personal data. Use environment variables or a secret store for secrets. Warn the user if a change risks committing them.
