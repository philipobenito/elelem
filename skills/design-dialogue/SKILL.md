---
name: design-dialogue
description: Turns a proposal into a reviewed design the user approves. Use for work above the design threshold or when the user asks to design together, walk through a design or pressure-test an idea.
---

# Design Dialogue

Use the [workflow rules](../../rules/common/workflow.md) to route bugs, work from an existing ticket or specification, and changes below the design threshold.

Keep the design in conversation. Use plan mode if available. When the user controls the switch, suggest `/plan` in Codex. In OpenCode, choose Plan from `/agents` or cycle agents with `Shift+Tab` by default. Continue read-only if the mode is unavailable.

## Understand the Change

Read the affected code, documentation and relevant history. For new code, look at nearby implementations and project conventions. If the brief contains changes the user could approve independently, agree how to split them. Report unrelated findings separately.

Say in one sentence how much detail you plan to cover so the user can correct you. Capture a settled proposal briefly, normally with at most one clarifying question. When the area is unfamiliar to the user, point to the files and explain the conventions behind the decision. Ask one question at a time about anything you still need to recommend an approach. Use the interactive question tool for choices when available, otherwise ask in conversation.

## Test the Recommendation

Use each finding to decide what to investigate or ask next.

1. **Make a recommendation.** Name the decision that matters most to the user and the fact in the brief or code that favours your choice. If the usual approach fits, say why. If two approaches are viable and the evidence favours neither, present both, explain the trade-off and ask which the user prefers.
2. **Try to overturn it.** Test the strongest objection that would make you choose differently. Check what the code can settle and cite the file. If the choice turns on a user constraint or preference, explain the trade-off and ask.
3. **Follow the answer.** Explain what changes or why the recommendation holds. If the approach changes, test the revision once. Carry the result into the next decision or acceptance test it affects. Stop investigating when further detail would change neither what gets built nor how the user would judge it.

For a streamed CSV export, read the importer before asking about partial files. If it commits each row as it arrives, a dropped connection can leave half an import applied. Ask whether a partial import is acceptable. If the user needs the whole import to succeed or fail together, the failure test should interrupt the stream after a valid row and verify that no rows from that import were committed.

## Agree the Design

Group related decisions and ask for approval on each group before moving on. A settled proposal can be agreed in one block.

Consolidate the design into one summary that an implementer can use without the conversation. State the goal, scope and acceptance criteria: how will the user tell the change meets the goal? Name the constraint or trade-off that determined the approach. Describe the architecture, components, interfaces, data flow, error handling and tests that matter to the change.

Invoke `design-review` on the summary and follow its return contract. When you show the user a revised summary, point out each review fix that could change what gets built. When the review returns **Approved**, present the reviewed summary and ask the user to approve it explicitly. If they only say “looks fine”, confirm that they approve the design before proceeding. If they change its meaning, submit the revision for review before asking again.

After approval, leave plan mode with the approved summary. If the user controls the mode, wait for them to enable changes before writing. Ask whether to create tickets first or start implementation. For tickets, invoke `design-handoff`; for implementation, proceed with the approved design.
