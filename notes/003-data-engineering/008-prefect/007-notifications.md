# Notifications

Where run results go and what each message says. One hook, attached to every flow by\
[Flow Defaults](006-flow-defaults.md), sends notifications through the webhook for the chosen platform.

## When to post

::: {.table-responsive}

| Event                                          | Post?                       | Why                                                                                |
| ---------------------------------------------- | --------------------------- | ---------------------------------------------------------------------------------- |
| a run completed                                | yes, with rows per table    | proves a new feed works, and shows what it loaded                                  |
| a run failed after its step's last retry       | yes, with the error summary | someone must act                                                                   |
| a run crashed (worker died, infra)             | yes                         | the flow's own code never got to fail                                              |
| a step failed and will retry                   | **no**                      | the step is `AwaitingRetry`, the run still `Running`; the next attempt may succeed |
| a run was cancelled by the one-at-a-time limit | no                          | the previous run is still going and will post itself                               |

:::

Post every completed run while feeds are new, so each one is seen to work. Once a feed is\
trusted, a daily digest of successes can replace the per-run posts; failures always post\
per run.

## What every message carries

::: {.term}

```{#cb1 .default .numberLines}
✅ marketing.acme_ad_spend — Completed
📄 flows/marketing.py:acme_ad_spend
🏷️ run smart-otter · prod
🕐 2026-11-02T10:04:12-05:00 · took 0:04:12
📝 acme_ad_spend: 1,284 rows
```

:::

::: {.table-responsive}

| Line                   | From                                                             | Answers                                                           |
| ---------------------- | ---------------------------------------------------------------- | ----------------------------------------------------------------- |
| icon, flow name, state | `flow.name`, `state.name`                                        | which feed, and did it work                                       |
| entrypoint             | the flow function's source file                                  | where to look in the code                                         |
| run name, profile      | `flow_run.name`, the `WORKSPACE__PROFILE` job variable           | which run in the UI; dev or prod                                  |
| end time and duration  | `state.timestamp`, `flow_run.start_time`, in the business's zone | when, and was it slower than usual                                |
| message                | `state.message`                                                  | rows per table on success, Prefect's exception summary on failure |

:::

Because the message is the state's own message, no flow wires anything per feed: the row\
counts come from the flow's return value, the error from the exception.

## The hook

::: {.term}

```{#cb2 .python .number-lines}
def notify_run(flow, flow_run, state) -> None:
    webhook_url = os.environ.get("FLOW_NOTIFICATION_WEBHOOK_URL")
    if not webhook_url:
        _logger.warning("FLOW_NOTIFICATION_WEBHOOK_URL unset. Skipping notification for %s", flow_run.name)
        return
    ...
    try:
        send_notification(webhook_url, "\n".join(lines))
    except Exception:
        _logger.exception("Run notification failed")
```

:::

### Allowed

* **One webhook for the chosen platform.** Implement `send_notification` using that\
  platform's payload and formatting rules. Set a request timeout and raise on HTTP errors\
  so the hook can log delivery failures.
* **The webhook URL in `.env`**, passed to the worker by compose, never in `prefect.yaml`.

### Not Allowed

* A hook that raises. A broken webhook must never fail a load that succeeded; log it.
* Failing a run because the webhook is unset. Warn and skip, so local and test runs work\
  without the secret.
* Alerting from inside a flow body. The hook sees every terminal state, including a crash the\
  body never reached.

---

[Last modified: 2026-12-04]{.note-modified}
