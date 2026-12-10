# Version Control

## Commits

You can commit locally without asking. Include only changes that belong to the requested task.

Use a Conventional Commits subject: `<type>: <description>`.
Choose from `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`, `build`, `style`, or `revert`.
Start the description with a lowercase imperative verb. Keep the whole subject under 72 characters and omit the trailing full stop.

Prefer a subject alone. Add a brief body only when the reader needs more context to understand the reason or consequence. Leave a blank line before the body. If the work has a ticket, reference it in a footer.

Omit co-author lines, AI attribution, and generator bylines from commit messages.

## Pushes

Only the user pushes. If a workflow requires a push, stop and tell the user what to push.

## Destructive Actions

Before a destructive action, get the user's explicit permission for that action and its target.
This includes discarding uncommitted changes, deleting tracked or untracked files, force-deleting branches, dropping stashes, rewriting pushed commits, and deleting pushed tags.
