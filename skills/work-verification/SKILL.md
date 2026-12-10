---
name: work-verification
description: Use when deciding what evidence supports a claim about completed work, observed behaviour or regression coverage.
---

# Verification Before Completion

When the available facts settle the question, explain how the conclusion follows. An early return before a write explains why empty input skips the write. To say why a particular run skipped it, establish that the run took that branch.

For completed work, check the outcome the user asked for. Read the revised passage to check a wording change. Exercise the reported failure conditions to check a fix. Run any checks the project requires.

- **Command results:** Read the exit status and the output that bears on the claim. For tests, confirm which cases ran, failed or were skipped. Report the result for the cases that ran.
- **Regression coverage:** Use the observations from [the TDD cycle](../work-tdd/SKILL.md#run-the-cycle): the test failed for the reported reason without the fix and passes with it.
- **Requirements:** Compare each acceptance criterion with the evidence for it before reporting the whole request complete. Name any unmet or unverified criterion.
