# Release Verification

How to show the artifact you checked is the one running and reachable. A release has four layers --- reviewed source, built artifact, running service, user route --- and a check at one does not show the next works. Where each check runs is in [Testing Boundaries](../006-application-environments/003-testing-boundaries.md).

## Gate each layer

::: {.table-responsive}

| Gate        | Collect                                                                                                                 | Stop if                                                                                       |
| ----------- | ----------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| build       | source revision; immutable digest or image ID                                                                           | the revision is unknown, or only a mutable tag is known                                       |
| package     | boots with intended permissions, mounts and config, on synthetic data                                                   | it ran only from a source checkout, or needed privileges the release lacks                    |
| pre-release | target environment, data scope, access boundary, known-good recovery point                                              | it could touch the wrong data, or recovery is unproven                                        |
| live        | running artifact matches the promoted one; a known read and an approved harmless action work through the intended route | wrong artifact, a different known result, or an unauthorized client reaches a private service |

:::

## Prove the negative cases too

* **Check that a refused write leaves state unchanged.** For a read-only queue candidate: seed a synthetic item, see it appear, attempt a write, confirm the refusal, then confirm nothing changed.
* **Test a private release from an allowed and a disallowed client.** "The owner can open it" does not show anyone else is denied.

## Record the decision

::: {.term}

```{#cb1 .text .number-lines}
Revision: <commit sha>
Artifact: <image digest>
Target: <environment>
Passed: <checks>
Not checked: <checks>
```

:::

If a critical check fails, stop promotion and diagnose the exact layer. Whether to revert the application or reconcile data is in [Backup, Restore & Rollback](006-backup-restore-and-rollback.md).

---

[Last modified: 2026-12-04]{.note-modified}
