# Quality Assurance & Acceptance

Who decides a change is ready, and what each kind of check adds. Approval to deploy is separate; see [Release Verification](005-release-verification.md).

## Tell QA from UAT

::: {.table-responsive}

| Term                              | Covers                                                                                     | Done by                                     |
| --------------------------------- | ------------------------------------------------------------------------------------------ | ------------------------------------------- |
| **quality assurance (QA)**        | preventing and detecting quality problems: reviews, test design, automation, manual checks | anyone on the team                          |
| **user acceptance testing (UAT)** | whether the change meets an agreed need where it will be used                              | an intended user or business representative |

:::

The same flow can serve both and still answer different questions:

::: {.table-responsive}

| Check                  | Asks                                                                                                    |
| ---------------------- | ------------------------------------------------------------------------------------------------------- |
| automated browser test | does the queue keep a saved filter on reload                                                            |
| acceptance             | can a reviewer find the right items, see which filter is active, and recover from picking the wrong one |

:::

Running a check by hand does not make it UAT.

## Give the reviewer a small, concrete task

1.  Name the candidate, environment and account or role. Supply synthetic data and a safe action to try.
2.  Describe the goal and what must be true. Prescribe clicks only when the interaction itself is under review.
3.  Record the result: accepted, accepted with a named limitation, or rejected. Note who decided and what was not tested.

::: {.term}

```{#cb1 .text .number-lines}
Task: review only queued items and keep the filter after reopening the app.
Evidence: the reviewer completed the flow on their usual device.
Result: accepted for browsing; editing and production access were not part of this check.
```

:::

### Not Allowed

* Treating acceptance of a preview as permission to deploy. Operational approval and [Release Verification](005-release-verification.md) are their own gates.

---

[Last modified: 2026-12-04]{.note-modified}
