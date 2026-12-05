---
title: Test Design
description: "Test design that ties a specific behavior to evidence that it works."
---

How to turn a risk into a check: name the failure, then the observation that shows it did not happen. Which boundary to test at is in [Test Types](001-test-types.md).

## Write the check as arrange, act, assert

```text
Risk: an invalid save partially changes a work item.
Arrange: seed one made-up item with a known status and timestamp.
Act: send a save that must be rejected.
Assert: the response says why it was rejected; a fresh read shows both values unchanged.
```

- **Keep the setup small.** Every extra fixture is another way for the check to fail for the wrong reason.
- **Assert where users depend on the result.** An HTTP `200` does not show persistence: read from a fresh session, or after a restart when restart persistence is the claim.
- **Read state back after a rejection.** A rejected request alone does not show there was no side effect.

## Use synthetic inputs, never private data

- **Use small fixtures with stable IDs, known timestamps and explicit expected values.** A failure then points at one value.
- **Give each run a fresh database or directory.** Tests then pass in any order.
- **Cover the edge cases the feature has.** Missing, empty and zero values; valid and invalid transitions; duplicate submissions or concurrent edits when that is a risk.
- **Stub an external service to test your handling of its response.** Test the real dependency in a separate, bounded check when compatibility is the question; a passing mock does not show the provider behaves that way.
- **Keep enough failure output to find the failed assertion.** Never print secrets or private data in it.

## Make it fail for the right reason

For a bug fix:

1. Run the new test against the old behavior. It must fail on the defect.
2. Apply the smallest fix. The test must now pass.
3. If it passed both times, or failed only because setup broke, it does not guard the bug. Rewrite it.

***

[Last modified: 2026-12-04]{.note-modified}
