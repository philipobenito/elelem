---
name: work-review-receive
description: Use when addressing code review feedback from a user, pull request, bot or independent reviewer. Checks each finding and returns verified fixes, reasons for declining suggestions and questions that need a decision.
---

# Receiving Code Review

Read the whole batch before changing anything. The user decides the intended behaviour. Check factual claims against the affected code, whoever raised them.

## Assess the Findings

1. Assign each untiered finding a severity using [Severity Discipline](../../rules/common/code-review.md#severity-discipline). Give the tier and the reason.
2. Check the reported behaviour and proposed fix against the affected paths, callers, tests and compatibility constraints. If the finding is valid but the proposed fix would break supported behaviour, explain why and propose a compatible fix. Before expanding or removing apparently unused code, check public entry points and external consumers. If usage remains unknown and the decision depends on it, ask what uses it.
3. Apply [Using Review Evidence](../../rules/common/code-review.md#using-review-evidence). For each finding, give the fix, the evidence for declining it, or the question that would settle it. Cite the code, test, constraint or decision when disputing a Critical or Important finding. Give a specific, checkable reason for declining a Minor suggestion.
4. If anything remains unclear, gather the questions and pause the whole batch before editing. Escalate a conflict with an approved design to the user. Once the batch is understood, implement accepted fixes in severity order and verify each before starting the next.

When replying to a GitHub inline comment, reply in its thread: `gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies -f body='...'`.

## Return Contract

- **Applied.** List each verified fix and each declined suggestion with its reason. For a dispatched review, pass disputed findings and their evidence to [Requesting Code Review](../work-review-request/SKILL.md) for the reviewer follow-up.
- **Clarification required.** Return all open questions to the user before implementing any part of the batch.
- **Pushback pending.** A disagreement with the feedback author needs an answer. Give the disputed finding, evidence and response needed. The lead handles a dispatched review through the **Applied** route above.
- **Escalated.** A finding conflicts with an approved decision. Give the user the decision, the conflicting evidence and the choice required before proceeding.
