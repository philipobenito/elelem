---
name: debug-investigation
description: Use for reported bugs, errors, crashes, regressions, failing or flaky tests, and behaviour that differs from what was expected. Reproduces the failure, establishes its cause and obtains approval for a minimal fix.
---

# Debugging

Lead the investigation through the steps below in order. Share findings at each step boundary and follow the user's redirection. If you are unsure how much the user wants to steer, invite their input before choosing the next direction. You **MUST NOT** attempt a fix until you have reproduced the failure against the current code, shown what caused it and obtained the user's explicit approval for the fix.

Follow [Record the Base](../work-tdd/SKILL.md#before-the-first-red-record-the-base) before running the reproduction, adding diagnostics, editing files or dispatching a check. Remove your temporary diagnostics before the regression test or handover. Preserve existing edits and report any investigation changes that remain.

## Establish the Failure

Establish the expected behaviour, the observed behaviour, the trigger and, if known, when it last worked. If the intended behaviour is unclear, ask the user.

Run the reported test, command or user action. Capture the input, conditions and output that demonstrate the failure. For an intermittent failure, retain the failing run and record any known seed, timing or order of operations.

If the failure does not occur, check the reported environment, configuration and data. If you still cannot reproduce it, **stop**. Report **Non-reproducible**, list what you tried and ask for the missing conditions.

Investigative delegation is read-only and limited to reproduction variations and the independent checks under **Test the Hypotheses**. For reproduction, delegate only variations that require no changes to the environment setup. Announce them before dispatching with `Agent`. For every delegated check, require the list of files read and the captured output or code excerpt. Inspect the evidence yourself; a result without supporting evidence leaves the check untested. Do not automate the investigation with an inline `Workflow` script.

## Form a Testable Hypothesis

Start with the failing operation, the error or stack trace, its immediate callers and callees, and recent changes to the affected files. Read configuration when the failure points to it. Expand the search only to test a specific hypothesis.

Before testing the leading explanation, consider what else could produce the same failure. For each plausible cause, state the claim, the evidence for it and the observation that would distinguish it.

If five files have been read without such a hypothesis, **stop before reading another**. Count files read by you and by delegates together. Before a parallel check, assign file scopes that fit the remaining allowance across all readers. A delegate unable to list its files counts as reaching the limit. Present the evidence, what it rules out and the open questions. Wait for the user to choose a direction.

## Test the Hypotheses

Present the hypotheses in order of the specificity and recency of their evidence. Break ties by ease of testing. Test the leading hypothesis first. You may dispatch independent checks concurrently within one round: before dispatch, name the checks and show why none depends on another's result or changes its conditions.

Compare each result with its prediction. Record what it confirms, rules out or leaves open, then reassess. A round of checks followed by one reassessment counts as **one round**, regardless of how many checks ran. After three rounds without a confirmed cause, **stop** and report **Budget exhausted**. Hand over the reproduction, findings and open questions. Wait for the user to choose a direction.

Once either the five-file or three-round limit has triggered, any further dispatch in this investigation requires the user's explicit direction.

## Agree the Fix

Cite the code, configuration or data that causes the failure and show how it produces the observed result. For example: “The query returns no record because its filter still uses the old value for pending status.” Name the introducing commit if known.

Propose the smallest change that corrects the cause. Report unrelated findings separately. If the fix touches more than three locations, verify that each change addresses the same cause. If correcting the failure requires several independent changes, a redesign or a new interface, **stop** and report **Escalated**. Take the reproduction, cause and affected modules into [design](../../rules/common/workflow.md#the-design-threshold).

Present the cause and proposed fix together. **Wait for the user's explicit approval of both before implementing.**

## Fix and Verify

1. Use an existing regression test or write one. Observe it fail for the reported reason before applying the approved fix. For an intermittent failure, control the trigger. If the test cannot distinguish the fix from a passing rerun, **stop before implementation**. Report **Blocked** with the captured failure and the condition you cannot reproduce reliably.
2. Apply the approved fix and observe the test pass. Follow [PRUNE: Every Test Earns Its Place](../work-tdd/SKILL.md#prune-every-test-earns-its-place) using the recorded base.
3. Invoke [code review](../work-review-request/SKILL.md) on the uncommitted fix and tests against that base. Proceed only on **Approved**.
4. Follow [verification](../work-verification/SKILL.md). Run the full relevant suite fresh and confirm the regression test, or its named surviving test after pruning, passes.

If review or verification cannot pass, report **Blocked** with the outstanding finding or failed check and the state of the change. You **MUST NOT** commit or report **Fixed** until both pass. Then commit the fix and its regression coverage together with a `fix:` message. Report **Fixed** with the cause, regression test, verification command and result.
