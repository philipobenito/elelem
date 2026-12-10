# Workflow

## Design Before Implementation

You **MUST NOT** write production code or scaffold a project until your human partner explicitly approves the design. Trivial changes get trivial designs, still presented and still approved.

### The Design Threshold

The change's own evidence picks between two paths. The inline path applies only when all three hold, judged on code you have read rather than the feel of the request:

1. **Fully determined.** The request plus the code you have read fixes every remaining choice.
2. **No new surface.** No new endpoint, export, event, contract, configuration key, or component.
3. **Glanceable.** The whole design fits in a statement the user can read at a glance.

Where any criterion fails, or you cannot tell, the change is above the threshold: if classifying it takes real investigation, that difficulty is itself the verdict.

Below the threshold, present a short design statement (what changes, where, the acceptance criteria) and get explicit approval before any edit; no skill, no plan mode. Above it, use `design-dialogue` if available. Otherwise, agree the design in conversation.

### Approval

What counts: an explicit yes to a presented design, a ticket or specification the user wrote or previously approved, or the fix approach approved inside `debug-investigation`. What does not: silence, an unreviewed "looks fine", or your own unconfirmed interpretation.

### Bug Fixes

Bug fixes need an approved design too, at minimum the reproduction approach and the module that will change. Approval comes from `debug-investigation`'s own fix-approval phase. Return to design only when the fix outgrows the [Minimal Fix Principle in Phase 6](../../skills/debug-investigation/SKILL.md#phase-6-identify-root-cause) and needs decomposing.

## Waiving a Gate

User instructions say *what* to do; these rules say *how*. Casual phrasing ("just add X") does not waive the design step, TDD, review, or verification; only an explicit, scoped opt-out does ("skip TDD for this prototype"), and you **MUST** confirm it before acting on it. You **MUST NOT** invoke a rule or skill to override an explicit user instruction; the user is in control.

## Sequencing and Stopping

Complete changes in the design's order; where unspecified, foundations first, then features, integration, polish. You **MUST NOT** reorder tasks to make progress look faster or to avoid a harder task. Stop and consult your human partner when the design proves wrong mid-implementation, a blocked subagent changes the scope, a verification failure implicates the design, or you are about to bypass any rule in these instructions; "one small thing first, tell them after" is not acceptable.
