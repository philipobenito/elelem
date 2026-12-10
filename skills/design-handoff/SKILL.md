---
name: design-handoff
description: Use when the user wants to create tickets, file issues or write a Markdown backlog from an approved design.
---

# Design Handoff

Someone starting from any ticket or the backlog document should be able to find the approved design, see what their piece must deliver and identify its prerequisites. If you cannot establish which design the user approved, stop before drafting.

## Choose the Destination

Use the destination the user named. If it is unsupported or unavailable, explain why and ask whether to use Markdown or another tracker the user chooses.

If the user named no destination, check the available issue-tracking tools and git remote. Ask which tracker the team uses when several are plausible. If none is available, propose a Markdown file in the project root or at the user's chosen path.

Read the chosen destination's section in [Per-System Persistence](./per-system-persistence.md) before drafting. Resolve the repository, project, team or file path and check which parent relationships the destination supports.

## Draft the Handoff

Start with one parent and a flat list of tickets. Offer a group when the design names a component with several deliverables and the group helps distinguish them from other work. Split into separate parents only when each scope can be understood and implemented from its own design. Ask the user when the choice changes how they would pick up the work.

- **Parent:** Keep the full approved design for this scope in the parent body alone, under `## Design`. Use `## Goal` for the outcome and `## Tickets` for the implementation order and references.
- **Group:** Give its purpose in one sentence and list its children.
- **Child:** Name a deliverable that fits one focused session. Include only the design decisions and constraints needed for that deliverable. State its acceptance criteria in observable terms and identify its parent and prerequisites.

Order tickets by their dependencies across the whole set. Resolve cycles with the user while the work is still a draft.

Show the destination, exact titles and bodies (or the complete document), relationships and implementation order under the [ticketing rules](../../rules/common/ticketing.md). Use titles as placeholders for references that do not exist yet. Show any relationships that will use text links. Ask for explicit approval with `AskUserQuestion` before writing; if the destination or draft changes, present the revision for approval.

## Save and Verify

For a document, write the approved file and read it back. For tickets, create each parent before its children and each prerequisite before its dependants. Record the returned references. Fill in parent and group indexes with the confirmed references and verify that each child leads back to its design through native or approved text links.

| Failure                                    | Action                                                                                                                                             |
|--------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| A create or relationship write is rejected | Stop creating tickets. Report what exists and the missing ticket or link. Update the approved indexes with confirmed references.                   |
| A write's outcome is unknown               | Stop and inspect the destination. Report what exists and what remains uncertain. Retry only once the outcome is known and the user asks to resume. |
| An index update fails                      | Report the stale index. If a child also lacks a verified route to its design, identify the affected ticket as incomplete.                          |

If the tracker rejects the requested nesting level, offer a parent reference in the child's body. Show the exact change and obtain approval before writing it.

Report the verified file path or ticket links in implementation order, any text-link fallbacks and any incomplete work. End the handoff with the document path or the first implementation ticket in that order with a verified route to its design. The user can give that reference to [design recovery](../design-recovery/SKILL.md). If no such starting point could be verified, say so.
