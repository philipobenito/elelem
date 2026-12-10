# Code Review

## Mandatory Reviews

You **MUST** request an [independent review](../../skills/work-review-request/SKILL.md) before hand-off, merge to main, opening a pull request, or declaring a major feature complete. Size, apparent simplicity and passing tests do not exempt a change. Ask the reviewer what the implementation missed and what evidence challenges a decision that matters to the agreed goal.

## Using Review Evidence

Respond to the substance of the feedback with evidence, a fix or a question, without thanks or declarations of agreement.

As the implementer, check the evidence against the original goal and the affected code. When new evidence challenges a design decision, you **MUST** reassess it. If a better option emerges, recommend it and explain its benefit and cost, even if the reviewer never suggested it. If you retain the original choice, explain why it still fits. If your recommendation changes the approved design, you **MUST** ask the user before implementing it.

## Severity Discipline

Every finding carries a tier; a tier is a commitment, not a description of how strongly anyone feels:

| Tier          | Test                                                                                                       | If it ships unfixed     |
|---------------|------------------------------------------------------------------------------------------------------------|-------------------------|
| **Critical**  | It breaks behaviour that currently works, loses data, or opens a security hole.                            | Someone is harmed now.  |
| **Important** | It works today, but a requirement is unmet, new behaviour is untested, or a failure is swallowed silently. | The next change breaks. |
| **Minor**     | A concrete improvement with a specific benefit, such as making a unit of measure clear to callers.         | Safe to ship as it is.  |

- **Critical** issues **MUST** be fixed before any further progress
- **Important** issues **MUST** be fixed before the work advances: the next task, a merge, or a completion claim
- For each **Minor** finding, you **MUST** fix it when its benefit justifies the change or decline it with a specific, checkable reason. Its tier alone never justifies deferral.

You **MUST NOT** mark a task complete, proceed, or merge while Critical or Important issues remain unfixed. The failure to guard against when assigning tiers is inflation, because it looks conscientious while it stalls the work: an Important tier is a blocker, so calling a naming preference Important commits you to fixing it before anything else proceeds.

This table is the canonical severity definition: the review skills apply it directly and a dispatched reviewer receives it pasted whole, so an edit here reaches every consumer.
