# Flow Defaults

What every feed flow gets without asking: a timeout, an alert hook, a task per pipeline step\
that retries on its own, and a check that it loaded something. One decorator and one task\
apply them, so no flow can miss one.

::: {.term}

```{#cb1 .python .number-lines}
FEED_DEFAULTS = dict(
    log_prints=True,
    timeout_seconds=3600,
    on_completion=[notify_run],
    on_failure=[notify_run],
    on_crashed=[notify_run],
)

def feed_flow(*, max_age: timedelta | None = None, **options):
    def decorate(fn):
        f = flow(**(FEED_DEFAULTS | options))(fn)
        f.max_age = max_age  # read by ops.stale_feeds
        return f
    return decorate
```

:::

A flow overrides one default in its decorator only when it differs, with a comment saying why:

::: {.term}

```{#cb2 .python .number-lines}
# A first run fetches every campaign, 2 s apart: well over an hour.
@feed_flow(name="marketing.acme_campaign", max_age=DAILY, timeout_seconds=4 * 3600)
```

:::

## Every run has a timeout

A hung run (a scraper waiting on a dead page) holds its deployment's one-at-a-time slot, so\
every later run of it is cancelled. The timeout turns the hang into a failure, which alerts.\
One hour by default; raise it per flow for a known long run. The steps get no timeout of\
their own: a step called directly runs on the flow's thread, so the flow's timeout stops it.

## One task per step, retried alone

Each pipeline step is a task run, named after its pipeline. The run graph then shows one box\
per step, with its own duration and state, so a slow or failing step is visible without\
reading logs. A failed step retries twice, five minutes apart; the steps before it stay done.

::: {.term}

```{#cb3 .python .number-lines}
@task(task_run_name="{name}", retries=2, retry_delay_seconds=300, cache_policy=NO_CACHE)
def run_pipeline(name: str, allow_empty: bool = False, shared_limit: str | None = None) -> str:
    ...
```

:::

This is the step layer; the request layer lives in the pipeline --- see\
[dlt Errors and Retries](../004-dlt/009-errors-and-retries.md).

Allowed:

* Calling the task directly, `run_pipeline("...")`. It runs on the flow's thread and in its\
  process, so `os.chdir`, dlt's current pipeline and a held concurrency slot behave as in\
  plain Python.
* Passing a step's result to the next one, `wait_for=[...]`, when the order matters. Prefect\
  links the result back to its task run and draws the edge in the graph. Independent steps\
  stay unlinked.

::: {.term}

```{#cb4 .python .number-lines}
spend = run_pipeline("marketing__acme_ad_spend")
campaigns = run_pipeline("marketing__acme_campaign", wait_for=[spend])
return Completed(message="; ".join([spend, campaigns]))
```

:::

Not allowed:

* **Retries on the flow.** Without persisted task results, a flow retry re-runs every step,\
  reloading the ones that had already loaded. The flow gets `retries` from nowhere, so its\
  default of none holds.
* **A cached step.** `NO_CACHE`: a step is a load, never to be served from an earlier result.
* **`.submit()`.** It moves the step to a worker thread, off the flow's thread and working\
  state, where a timeout cannot interrupt a blocking call.

Why a step retry is safe:

* Every load is idempotent (`merge` on a period, or `replace`). Do not add step retries to a\
  feed that appends.
* dlt finishes a half-loaded package on the next run, so a retry also completes a load that\
  died midway. That `run()` loads only the old package and skips the new data, so the step\
  calls `run()` once more when the trace has no extract step. Once, not in a loop, and\
  inside the same concurrency slot; the second run's rows are the ones counted. See\
  [dlt Errors and Retries](../004-dlt/009-errors-and-retries.md#gotchas).

::: {.term}

```{#cb5 .python .number-lines}
runner.run()
if dlt.current.pipeline().last_trace.last_extract_info is None:  # only finished a pending package
    runner.run()
```

:::

* While a step is `AwaitingRetry` the flow stays `Running`, so the failure hook fires once,\
  after the step's last attempt.

## An empty load is a failure

A run that loads zero rows raises `NoRowsLoaded`. Otherwise a source that returned nothing\
(an expired login, a moved file) passes as a success, and nothing alerts until someone reads\
a stale dashboard.

::: {.term}

```{#cb6 .python .number-lines}
rows = _loaded_rows()  # dlt's last_normalize_info.row_counts, _dlt tables left out
if not allow_empty and not any(rows.values()):
    raise NoRowsLoaded(f"{name} loaded no rows")
```

:::

Pass `allow_empty=True` only when a correct run can load nothing, and say when in a comment:\
a day with no new orders, a sheet with no new month, a list that can be empty.

## Return the row counts as the state message

::: {.term}

```{#cb7 .python .number-lines}
return Completed(message=run_pipeline("marketing__acme_ad_spend"))
# "acme_ad_spend: 1,284 rows"
```

:::

The message shows in the UI's run list and goes into the notification, so a reader sees what a\
success did without opening the logs.

## Dev and prod on one stack

Deployments set `WORKSPACE__PROFILE=prod`. A run started with the job variable\
`env={"WORKSPACE__PROFILE":"dev"}` loads the dev profile instead, and `start_next` carries\
that override on. Dev runs send notifications marked `dev`, and [Stale Feeds](008-stale-feeds.md)\
never counts them.

---

[Last modified: 2026-12-04]{.note-modified}
