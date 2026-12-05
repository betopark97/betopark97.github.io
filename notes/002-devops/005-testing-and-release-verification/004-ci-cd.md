# CI/CD

CI/CD as a release practice, not the name of a hosting platform: decide what each stage must show and who approves it before choosing the tool. The checks around promotion are in [Release Verification](005-release-verification.md).

## Tell the three practices apart

::: {.table-responsive}

| Practice                    | Answers                                    | Shown by                                                                           |
| --------------------------- | ------------------------------------------ | ---------------------------------------------------------------------------------- |
| continuous integration (CI) | can this change join the shared codebase   | small, frequent merges; fast, repeatable checks                                    |
| continuous delivery         | is a reviewed change deployable            | a versioned artifact plus the evidence to promote it; prod may still need approval |
| continuous deployment       | does every qualifying change deploy itself | passing gates trigger prod rollout, with no per-change approval                    |

:::

Write the full phrase whenever `CD` is ambiguous. Automated tests are CI evidence; they do not show that delivery or deployment exists.

## Put each check where it catches its failure

* **Run logic and integration checks first.** They are fastest and fail earliest.
* **Smoke-test the built candidate before promotion, and the real route after.** Each catches what the other cannot reach.
* **Use one credential to run checks and another to deploy.** A compromised check job then cannot deploy.
* **Use synthetic fixtures in shared runners.** Never send production exports there.

## Make every gate explicit

Record each stage:

::: {.term}

```{#cb2 .text .number-lines}
Stage: <name>
Trigger: <event>
Inputs: <revision, artifact>
Required evidence: <checks>
On failure: <what stops>
```

:::

* **A failed or missing required check stops promotion.** A gate that can be skipped is not a gate.
* **Record a manual approval as its own gate.** A merge, a passing check and a live deployment are separate events.

---

[Last modified: 2026-12-04]{.note-modified}
