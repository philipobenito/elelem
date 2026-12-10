---
name: design-recovery
description: Use when the user asks to implement or resume work from a specific ticket, backlog or design document. Recover the approved design, check what remains against the current code, and confirm the scope with the user.
---

# Design Recovery

## Recover the Approved Design

Open the named document or ticket. Resolve a bare number or key from the project's tracker configuration and git remote. If several destinations fit, ask which one the user means. Read the matching section of [Per-System Fetch](./per-system-fetch.md).

Read the ticket description, comments and replies across all pages, or the referenced document and its linked decisions. Check the ticket's state, reason for closure and any label that affects whether work should proceed. If the ticket was superseded or marked as a duplicate, confirm which ticket to resume.

Find the approved outcome and acceptance criteria for this piece of work. Follow the native parent at each level, using `Part of` or `Epic:` text references when there is no native link. If a text reference points to a different design, show the discrepancy. Stop when you find the design, the links end or a reference repeats. Use blocking relationships and `Depends on` references to identify prerequisites.

Trace decisions to the document, ticket comment or review where they were agreed. A proposal still under discussion remains open. If sources disagree about what was approved, show the conflicting decisions and ask which applies.

Name any broken or circular design link. Ask the user for inaccessible material or for decisions missing from the available sources. Mark decisions they supply in the scope summary. If the design still cannot be established, stop and offer a design session.

## Check What Remains

For related pull requests or merge requests, check the state and read the description, general discussion, review threads and relevant diff. Check the affected entry points, callers and tests on the branch where work will resume. Distinguish behaviour already present there from work on another branch or in an open request. If you find partial work without a linked review, check its git history for a revert or an abandoned approach.

When a requirement depends on third-party behaviour, identify the version in use from the lockfile, vendored code or pinned revision. Read that version's relevant source or tests where available. If you cannot verify the behaviour, name the assumption it leaves open. Follow further tickets, code or history only when they could change the scope, acceptance criteria or assessment of what remains.

## Confirm the Scope

Give the ticket or document reference, the approved outcome and its sources. State which design decisions and prerequisites constrain the work, which assumptions the current code contradicts and which decisions remain open. Show what exists, what remains, how the user can tell it is done and what belongs to sibling tickets.

If unfinished work outside the requested scope blocks this ticket, ask whether to recover the prerequisite first, wait for it or revise the scope. For several tickets, complete one at a time in the agreed order, with prerequisites first. Ask which to take first if the order is open.

Ask for explicit confirmation with `AskUserQuestion` before implementation. If the user asks for more context, investigate, show what you found and ask again, even if the scope is unchanged. Present any revised scope for confirmation.

After confirmation, offer to record any missing decision the user supplied in the ticket or design document. Make that edit only if the user approves it; follow the [ticketing rules](../../rules/common/ticketing.md) for tracker updates. Proceed with the confirmed work once its blockers are resolved.
