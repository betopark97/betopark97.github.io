---
title: Release Promotion
description: Gate production changes on dev acceptance and merged source, then verify the release without replacing production state.
---

The order an ordinary release follows. Dev acceptance, the merge and a running prod change are three separate events. What to check at each step is in [Release Verification](../005-testing-and-release-verification/005-release-verification.md).

```mermaid
flowchart TD
    change["Change in dev"] --> checks["CI checks on candidate revision"]
    checks --> accept["Accept behavior in isolated dev"]
    accept --> merge["Merge to main"]
    merge --> artifact["Identify a verified artifact tied to merged source"]
    artifact --> promote["Promote only the production service"]
    promote --> verify["Verify the running identity and intended route"]
```

## Promote code, not state

- **Record the reviewed revision and the immutable image digest.** A mutable tag cannot show what was promoted.
- **Reuse the dev candidate only when its build inputs match the merged source.** Otherwise build and smoke-test from the merged revision.
- **Check the prod mount points at the existing durable store.** A new or wrong mount starts prod empty.

### Not Allowed

- Copying dev's database, re-importing data or replacing the prod store with a backup as part of an image change.

## Know what the merge sets off

- **Check which automation the merge triggers and which environment each job can reach.** A green check deploys nothing unless a job does.
- **Define how a persistent service starts, stops and recovers after a host restart.** A passing test run says nothing about staying up.

## Keep a way back

- **Keep the previous compatible release and a verified recovery point.** Rollback needs both.
- **After deploying, check the running image and the real route, not only the loopback backend.** Loopback skips the proxy and access rules users go through.

### Not Allowed

- Two instances writing independently to the same application state.

## Which step when

| Situation | Do |
| --- | --- |
| candidate built from inputs that differ from the merge | rebuild and smoke-test from the merged revision |
| a check fails after deploying | stop promotion; follow [Release Verification](../005-testing-and-release-verification/005-release-verification.md) |
| the release must be undone | follow [Backup, Restore & Rollback](../005-testing-and-release-verification/006-backup-restore-and-rollback.md) |

***

[Last modified: 2026-12-04]{.note-modified}
