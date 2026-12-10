---
name: design-review
description: Independently assesses whether a consolidated design fits the user's goal and can be built as written. Design dialogue invokes it before final user approval.
---

# Design Review

If [design dialogue](../design-dialogue/SKILL.md) has not supplied a single summary that stands on its own, return **Not consolidated**. The caller assembles the summary and submits it. A gap in an otherwise self-contained design is a finding for the reviewer.

## Dispatch the Reviewer

Use `Agent` to dispatch a fresh, read-only reviewer with the session model. Paste the full summary in the prompt. Pass no conversation history.

```yaml
Agent:
  subagent_type: "Plan"
  description: "Review design summary"
  prompt: |
    [DESIGN SUMMARY]

    Start with the decision that matters most to the user's goal. Check the
    assumption behind it against relevant code, tests or documentation.
    Look for evidence that would change your recommendation, including an
    existing capability the summary overlooks. If you cannot verify a material
    claim, say what remains unknown. If the evidence contradicts it, cite
    the source and explain the conflict.

    If another approach materially better serves the goal, lead with it.
    Name the decision to reconsider, cite what you found, and compare the
    benefit and cost of the alternative with the proposed design. If the
    choice turns on an unknown constraint, say what answer would change it.
    A familiar approach that fits the evidence can be approved.

    Could an implementer build the intended behaviour and tell whether it
    meets the acceptance criteria? Flag gaps, contradictions or ambiguities
    that would change what gets built. Flag work outside the goal, complexity
    the requirements do not justify, or independent changes better planned
    separately.

    Return Issues Found for a material design challenge or a gap that would
    prevent a sound plan. Otherwise return Approved. For each finding, state
    the consequence and what the summary must settle. Where the user has a
    choice, name the viable options and what each would mean for their goal.
    List advisory recommendations separately. Keep the repository read-only.
```

## Return Contract

Allow up to three usable reviews per invocation. Use the child’s report as the review result. If the launch fails or the child finishes without a usable verdict, retry once. If the retry also fails to produce a verdict, return **Issues outstanding** with the failure and the current summary.

After each review, check findings from every round against the current summary. For each unresolved issue, distinguish an answer already in the design from a choice the user still needs to make. For example, “retry with backoff” leaves the attempt count open.

- **Decision required.** On any round, return a supported challenge to the chosen approach or an open decision to the caller immediately. Lead with the recommendation, evidence and trade-off where there is one. Include all open findings and the current summary with any independent fixes applied. The caller asks the user, records the decision and its reason in the summary, and submits the revised text for a fresh review.
- **Issues outstanding.** When the design already settles every finding, make those answers explicit and dispatch again if a review remains. If the budget is spent, return the findings and the text reviewed. The caller takes them to the user. Do not submit unchanged text for another verdict.
- **Approved.** When no issue from any round remains open, return the exact summary the latest reviewer approved. The caller presents the reviewed design for the user's approval; a subsequent change to its meaning requires a fresh review.

With each returned summary, list any fixes made during this review that could change what an implementer builds, or state that there were none. Pass on advisory recommendations unapplied.
