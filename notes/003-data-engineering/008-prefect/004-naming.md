# Naming

Every naming rule for the orchestration lives on this page. The pipeline names these derive\
from are in [dlt Naming](../004-dlt/007-naming.md).

## One name per feed, everywhere

::: {.table-responsive}

| Thing              | Pattern                    | Example                                           |
| ------------------ | -------------------------- | ------------------------------------------------- |
| Flow `name=`       | `{domain}.{feed}`          | `marketing.acme_ad_spend`                         |
| Deployment `name`  | the flow name              | `marketing.acme_ad_spend`                         |
| Deployment address | `{flow}/{deployment}`      | `marketing.acme_ad_spend/marketing.acme_ad_spend` |
| Flow function      | `{feed}`                   | `def acme_ad_spend():`                            |
| Module             | `flows/{domain}.py`        | `flows/marketing.py`                              |
| Entrypoint         | `flows/{domain}.py:{feed}` | `flows/marketing.py:acme_ad_spend`                |
| Pipeline it runs   | `{domain}__{feed}`         | `run_pipeline("marketing__acme_ad_spend")`        |

:::

The flow name is the pipeline name with `.` for the first `__`. The UI, the notification, the\
CLI and `prefect.yaml` then all show the same string, and a test can assert it.

Checks on the orchestrator itself use the domain `ops`: `ops.stale_feeds`.

## Inside `prefect.yaml`

::: {.table-responsive}

| Thing             | Pattern                                                                                                             | Example                                      |
| ----------------- | ------------------------------------------------------------------------------------------------------------------- | -------------------------------------------- |
| Schedule alias    | `{cadence}_{hour}`                                                                                                  | `daily_10`, `monday_10`, `monthly_2nd_10`    |
| Deployment `tags` | `[{domain}, {cadence}]`; cadence is `daily`, `weekly` or `monthly`, or for `schedules: []` `on_demand` or `chained` | `[marketing, daily]`, `[marketing, chained]` |
| Work pool alias   | the profile it loads; `&pool` in a repo that loads no profile, until one does                                       | `&prod`                                      |
| Concurrency alias | what it enforces                                                                                                    | `&one_at_a_time`                             |
| Work pool name    | the project                                                                                                         | `orchestration`                              |

:::

## In the flows

::: {.table-responsive}

| Thing                              | Pattern                                                                    | Example                         |
| ---------------------------------- | -------------------------------------------------------------------------- | ------------------------------- |
| `max_age` constant                 | the cadence, upper case                                                    | `DAILY`, `WEEKLY`, `MONTHLY`    |
| Global concurrency limit           | what it protects: the shared account, quota, dlt pipeline or append target | `acme`                          |
| Exception a flow raises on purpose | what went wrong, as a noun phrase                                          | `NoRowsLoaded`, `StaleFeeds`    |
| Hook                               | `notify_{event}`                                                           | `notify_run`                    |
| Secret env var                     | `{PURPOSE}_WEBHOOK_URL`                                                    | `FLOW_NOTIFICATION_WEBHOOK_URL` |

:::

---

[Last modified: 2026-12-04]{.note-modified}
