# Backup, Restore & Rollback

How to show recovery works before a release relies on it. The three terms do different jobs:

::: {.table-responsive}

| Term         | Does                                 | Does not                  |
| ------------ | ------------------------------------ | ------------------------- |
| **backup**   | captures a recoverable point in time | prove a restore works     |
| **restore**  | recreates state from that point      | keep writes made after it |
| **rollback** | reverts a release decision           | restore data              |

:::

## Make the recovery set complete

* **List what a restore needs.** Authoritative state, linked files, and the compatible app version and config.
* **Back up the database with its supported backup mechanism.** A raw copy of live files can be inconsistent.
* **Snapshot external files to match, or stop writers while copying.** Otherwise files and database disagree.
* **Verify integrity, and keep the backup private and off the live system.** A backup beside the live data fails with it.
* **Agree up front how much history and downtime are acceptable.** That sets backup frequency and the rehearsal's time budget.

## Rehearse on a fresh destination

1.  Seed a known synthetic work item, a saved status change and an attachment. Back up the set.
2.  Restore into a fresh private directory, reusing no live state. Remove access to the original inputs so the app cannot quietly fall back to them.
3.  Start the compatible artifact with writes disabled. Read the known status, load the attachment, check integrity and time the recovery.
4.  Repeat from the off-host copy if that is the copy disaster recovery relies on.

A successful backup command or a matching file size does not show the app can recover.

## Write the rollback plan before switching

::: {.term}

```{#cb1 .text .number-lines}
Stop writes: <how>
Decides rollback: <role>
Target artifact: <version>
Target data state: <recovery point>
```

:::

## Which rollback when

::: {.table-responsive}

| Situation                      | Do                                                                                                                                                   |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| no new writes since the switch | disarm and stop the new writer; the old one resumes on its unchanged baseline                                                                        |
| new writes exist               | preserve a consistent copy of the new state, then restore the compatible new service or reconcile the writes into the old system before reopening it |
| reconciliation is impossible   | get an explicit data-loss decision                                                                                                                   |

:::

### Not Allowed

* Both systems accepting writes during a cutover or rollback. Their states diverge, and one side's writes are lost.

---

[Last modified: 2026-12-04]{.note-modified}
