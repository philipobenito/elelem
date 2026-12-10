# Testing

## Meaningful Assertions

Start with the behaviour a caller relies on. Name the test for the expected outcome and assert what distinguishes that outcome from a regression. Several assertions can establish one behaviour. Check a count, call sequence or complete object when that detail forms part of the requirement.

Exercise the real code with real inputs. Use mocks only at system boundaries, such as the network, clock, randomness or filesystem outside a temporary directory. Tests must give the same result under the same conditions.

After the work is complete, review the tests together. For each test, ask: if we removed it, what could break without a remaining test failing? Keep it when you can name that regression. Narrow it when it also checks incidental details. Remove it when it protects no intended behaviour or the remaining tests cover everything it protects. If a flaky test provides the only coverage for a behaviour, repair or replace it.

## Test-Driven Development

Use test-driven development (TDD) for new features, bug fixes and changes to externally visible behaviour.

Choose an example from the requirement or reported failure. Use an existing test if it already demonstrates the problem. Otherwise, write one. Before changing production code, run the test and observe it fail because the intended behaviour is missing. A setup error does not establish that failure.

If the example already passes, check whether the requirement is already met or the example misses the problem. If you wrote the production change first, run the behaviour test without that change and observe the expected failure before restoring it.

Make the smallest change that delivers the behaviour. Run the test, keep the suite passing through refactoring, then review what the tests protect. Use [work-tdd](../../skills/work-tdd/SKILL.md) for the cycle and the final test review.

Get explicit approval before skipping TDD for a throwaway prototype, generated code or a configuration file. If the project provides no test framework for the affected files and prescribes a verification command instead, run that command. For a scoped override, follow [the workflow rules](./workflow.md#waiving-a-gate).
