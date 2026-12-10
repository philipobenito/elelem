---
name: work-tdd
description: Use for new features, bug fixes and changes to externally visible behaviour. Drive the change with a failing example, then audit which regressions the finished suite protects.
---

# Test-Driven Development

## Record the Base

Before the first change, record `git rev-parse HEAD` and the paths from `git status --porcelain -uall`. Use the caller's starting commit and file list if supplied. Track which already-changed files you edit so the audit can distinguish your work from existing edits.

## Run the Cycle

1. **Red.** Choose an example from the requirement or bug report. Reuse an existing test, or extend it if the same input can demonstrate the missing outcome. Before adding a test or a parameterised row, ask: what regression would this input and assertion catch that existing examples would miss? Run the example without the production change. If you wrote the change first, set aside only that change until you observe the expected failure, then restore it.
2. **Interpret the result.** Proceed to green when the example fails because the required behaviour is missing. A passing example needs no production change if the requirement is met. If it passes but misses a required outcome, strengthen the assertion or choose an input that exposes the gap. Investigate any unexpected failure and rerun before changing production code.
3. **Green.** Make the smallest change that delivers the required behaviour. Run the example and check that the suite passes.
4. **Refactor.** Keep the suite green as you simplify the code. Return to red for the next missing behaviour.

Exercise behaviour through the interface callers use. Keep test-only setup, inspection and cleanup in test code. When substituting a system boundary, preserve any real side effect the example relies on.

## Audit the Tests

After the last refactor and before code review, audit every test in each file this work touched, including pre-existing tests and inline tests in production files. Use `git diff --name-only <base>` and the individual untracked paths from `git status --porcelain -uall`. Exclude pre-existing changes this work did not touch. Tests in other files can supply evidence of coverage; report any redundancy noticed there separately.

Dispatch a read-only auditor with `Agent`, inheriting the session model with no session history. Supply the agreed behaviours, files and audit scope. Paste [Meaningful Assertions](../../rules/common/testing.md#meaningful-assertions) into `[TEST_VALUE_RULE]`.

```yaml
Agent:
  subagent_type: "general-purpose"
  description: "Audit tests for [CHANGE]"
  prompt: |
    Required behaviours: [BEHAVIOURS]
    Files touched: [FILES]
    Tests to audit: [SCOPE]
    [TEST_VALUE_RULE]

    Read the tests and the production code they exercise. Leave edits and
    test runs to the lead. For each test, give its file, name and verdict:
    KEEP: name the regression that could escape and any rows or assertions to cut.
    REMOVE: explain why the whole test can go.
    For every test, parameterised row or assertion you propose to remove or
    narrow, trace each intended outcome it protects to a surviving test,
    input and assertion that catch the same regression after all edits.
    If it protects no intended outcome, say what it actually checks.
    Keep uncertain cases and say what evidence is missing. For each required
    outcome, including specified failure paths, name a surviving test that
    checks it or report the gap. Report any redundancy noticed outside scope.
```

If `Agent` is unavailable, perform the same audit and report that it was a self-audit.

Verify the surviving inputs and assertions before applying each cut. Remove tests and rows whose intended outcomes are covered elsewhere or which protect no intended outcome. Narrow assertions that check incidental details. Repair or replace a flaky test that provides the only coverage. Preserve existing user edits. If an entire file is redundant, show the evidence and [ask permission to delete that file](../../rules/common/git.md#destructive-actions).

For example, a retry test checks for a value available only on the third attempt. A second test of the same sequence that only checks the third attempt was reached adds no protection. If retries must stop on success, assert exactly three calls alongside the returned value: the code could make a fourth call and still return the third result. An exhaustion case checks the limit after three failures.

For each uncovered requirement, find an existing example or run the cycle for the missing case. For behaviour implemented in this work, observe the example fail without the change and pass with it. Re-audit added or changed tests and any verdict that depended on them. Run the full suite after the audit edits.
