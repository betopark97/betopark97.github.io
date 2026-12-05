# Principles

What monitoring a data pipeline has to cover, before any Prefect detail. Every other page in\
this folder is one of these principles made concrete.

## The four parts of monitoring

::: {.table-responsive}

| Part                   | Means                                                | Here                                                                              |
| ---------------------- | ---------------------------------------------------- | --------------------------------------------------------------------------------- |
| Instrumentation        | logs that capture errors, metrics that measure a run | `log_prints`, rows per table as the run's message                                 |
| Collection & storage   | one place that holds every run's logs and metrics    | the Prefect server's database                                                     |
| Observability          | a dashboard to read trends, logs and root causes     | the Prefect UI                                                                    |
| Alerting & remediation | thresholds that tell a person, or fix themselves     | [Notifications](007-notifications.md), [Stale Feeds](008-stale-feeds.md), retries |

:::

## Rules

* **Avoid a monolith.** One flow per feed, so a failure is isolated to that feed and alerts\
  under its own name. See [Project Structure](003-project-structure.md).
* **Make dependencies explicit.** A feed that needs another's data is started by it, in\
  code, not by timing two schedules. See [Deployments](005-deployments.md#chain-feeds-in-code).
* **Measure three things per feed:**
  * **consistency** --- did it succeed, and how long since the last success ([Stale Feeds](008-stale-feeds.md))
  * **timeliness** --- how long a run took, and whether it hung ([Flow Defaults](006-flow-defaults.md))
  * **validity** --- whether a "success" loaded anything, and whether a failure is the source\
    being down or the data being wrong ([Flow Defaults](006-flow-defaults.md#an-empty-load-is-a-failure))
* **Centralize logging and alerting.** Every run goes through the same server and the same\
  hook; no feed wires its own alert.
* **Do not build monitoring that is itself a single point of failure.** Use the orchestrator's\
  run history and hooks rather than a custom tracker, and watch for the case the\
  orchestrator cannot report: the run that never started.

---

[Last modified: 2026-12-04]{.note-modified}
