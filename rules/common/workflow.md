# Workflow

## Design Approval

The user **MUST** approve the design before implementation begins, including project scaffolding. Approval covers the work described in that design.

When the user asks to implement or resume work from a ticket or specification, use `design-recovery` when available to identify the design and confirm the scope against the current code. A design the user wrote or previously approved counts as approved.

For a bug, follow the [debugging rules](./debugging.md) and use `debug-investigation` when available. The user's approval of the proposed fix is design approval. If the investigation calls for a redesign, use the design threshold below.

## The Design Threshold

Read the affected code. Present the design directly in conversation when all three conditions hold:

1. The request and the code settle the intended behaviour and implementation approach.
2. The change introduces no endpoint, export, event, contract, configuration key or component.
3. A short statement can identify what will change, where and how the user can tell it meets the request.

Ask the user to approve that statement. Otherwise, use `design-dialogue`, or agree the design in conversation if the skill is unavailable.

Use the skills available in this session. If a required skill is missing, follow the same requirements in conversation where possible. If a gate cannot be met, report the missing skill and pause the affected work.

## Waiving a Gate

The user may waive a workflow requirement by naming the requirement to skip and the work the waiver covers. If either is unclear, ask before skipping it.

## Sequencing and Stopping

Follow the order in the approved design. Where it specifies none, complete prerequisites before the work that depends on them.

If new evidence requires a change to the approved design or scope, pause the affected work and obtain approval for the revision. If a required gate cannot be met, report the blocker and pause dependent work until the gate is met or the user waives it.
