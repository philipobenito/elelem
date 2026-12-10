---
name: work-review-request
description: Requests independent code review before committing to main, opening a pull request or handing over completed work. Use for pre-ship review of a branch, diff or working tree and for confirmation that blocking findings are resolved.
---

# Requesting Code Review

## Establish the Review Range

Match the comparison to the requested scope. Pin commit references to SHAs and read supporting files at the target revision for committed work.

- **Single commit:** Compare the commit with its parent. For a root commit use `git show --root "$target"`; for a merge commit establish which parent the caller intends to compare.
- **Cumulative change:** Use the supplied or recorded starting commit as the base. For branch work without one, use the merge base of the target (`HEAD` for the working tree) and the intended base branch. For a committed target use `git diff "$base" "$target"`.
- **Working tree:** Use `git diff "$base"` and `git status --porcelain -uall`. Compare with the [starting file list](../work-tdd/SKILL.md#before-the-first-red-record-the-base) when available. Identify the tracked changes and individual untracked files belonging to the task, including task edits in previously dirty files. Give the reviewer those boundaries and the untracked paths to read directly.

If the boundary cannot be established, return **Range unknown**. If the agreed range contains no task changes, return **Nothing to review**.

## Dispatch the Reviewer

Identify available models by reading the values the `Agent` tool's `model` parameter accepts. Choose a low-cost tier for a local change or a mid-tier for cross-file reasoning, at least as capable as the model that produced the work. Escalate one tier when a report shows the reviewer missed a material interaction. When model selection is unavailable, inherit the session model and say so.

Dispatch a read-only reviewer with `Agent`. Fill the prompt with the agreed requirements, the exact diff command and scope for this round. Paste the [severity table](../../rules/common/code-review.md#severity-discipline) in full. Pass no session history.

```yaml
Agent:
  subagent_type: "general-purpose"
  description: "Review [CHANGE]"
  prompt: |
    Goal, acceptance criteria and relevant design decisions: [REQUIREMENTS]
    Target, diff command, scope and untracked files to read: [RANGE]
    Review scope for this round: [WHOLE CHANGE OR FINDINGS TO CONFIRM]

    Keep the repository read-only; leave builds and test runs to the lead.
    On the first review, compare the diff with each acceptance criterion.
    Flag out-of-scope changes. Follow relevant failure, compatibility,
    security and data-loss paths, and check whether the tests would catch
    a regression. What evidence challenges a decision that matters to the goal?

    On confirmation, review only the listed findings, their fixes and any
    behaviour those fixes affect. Say whether the evidence resolves each finding.

    [SEVERITY_TABLE]

    Return Issues Found if any Critical or Important finding remains;
    otherwise return Approved. Give the tier, file:line, consequence and
    suggested correction for each finding, including Minor findings.
    List advisory recommendations separately. For an uncertain design
    concern, say what evidence would settle it.
```

## Act on the Report

Allow three usable reviewer reports per invocation. If a launch fails or the completed report lacks a usable verdict, retry once at the next available tier or the same tier. Failed attempts do not count towards the three reports. If the third report returns **Issues Found**, return **Issues outstanding** with the open findings before making further fixes.

1. Assess the evidence, including recommendations, against the [agreed goal and design](../../rules/common/code-review.md#using-review-evidence). If it warrants a design change, pause with the trade-off and all open findings. If the user changes the design, carry those findings into a full review of the revised implementation.
2. Process all findings in the lead session through [Receiving Code Review](../work-review-receive/SKILL.md). Continue on **Applied**. For **Clarification required** or **Escalated**, take the questions to the user; for **Pushback pending**, take the dispute to its author. Resume when the decision is known. On a final **Approved** report, decline an optional complex Minor change before editing if no review remains to cover it; record that reason.
3. After fixes, run the project's [verification command](../work-verification/SKILL.md) against the updated target. A **simple** fix is mechanical, local, adds no behaviour beyond the finding, and leaves error handling, concurrency, security and public interfaces unchanged. If you cannot show from the code why it resolves the finding, treat it as **complex**.
4. After **Issues Found**, send every blocking finding back to an independent reviewer with the fix or the evidence for declining it, even when no code changed. Include every complex fix since the last review, at any tier. After **Approved**, send back only complex fixes and their effects. Use the updated range for confirmation; identify precisely what changed if fixes now live in the working tree rather than the original commit.

## Return Contract

- **Approved.** The latest reviewer verdict in this invocation is **Approved**. Reviewers have confirmed the resolution of every blocking finding and reviewed every complex fix. Every Minor finding was fixed or declined. Return the reviewed range, any simple fixes outside the review with their justification and fresh verification result, and each declined Minor finding with its reason. Pass on advisory recommendations unapplied and explain the conclusion on any challenged design decision.
- **Issues outstanding.** Return the open findings and the reason review stopped. If a required review exceeds the budget, a new invocation requires a changed target. If the dispatch retry yields no usable verdict or verification fails, the caller may restart on the same target once that failure is resolved. Carry forward all open findings.
- **Nothing to review.** No task changes were reviewed. The caller locates the intended changes before proceeding.
- **Range unknown.** Ask the user for the missing base, target or scope before dispatch.

Approval covers the reviewed content and the listed, verified simple fixes. Any other change to that content requires a fresh full review.
