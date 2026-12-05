# Deployments

Everything the server schedules is declared in `prefect.yaml` and registered with\
`deploy --all`. Names follow [Naming](004-naming.md).

## Declare shared settings once

::: {.term}

```{#cb1 .yaml .number-lines}
name: orchestration
prefect-version: 3.9.0

pull:
  - prefect.deployments.steps.set_working_directory:
      directory: /opt/repo/orchestration     # the worker's mount

definitions:
  work_pool: &prod
    name: orchestration
    job_variables:
      env:
        WORKSPACE__PROFILE: prod             # a scheduled run always loads prod
  concurrency: &one_at_a_time
    limit: 1
    collision_strategy: CANCEL_NEW
  schedules:
    daily_10: &daily_10
      - cron: "0 10 * * *"
        timezone: America/New_York

deployments:
  - name: marketing.acme_ad_spend
    entrypoint: flows/marketing.py:acme_ad_spend
    tags: [marketing, daily]
    work_pool: *prod
    concurrency_limit: *one_at_a_time
    schedules: *daily_10

  - name: marketing.acme_campaign  # started by marketing.acme_ad_spend
    entrypoint: flows/marketing.py:acme_campaign
    tags: [marketing, chained]
    work_pool: *prod
    concurrency_limit: *one_at_a_time
    schedules: []
```

:::

### Allowed

* **Every deployment takes `*prod` (`*pool` without profiles, per [Naming](004-naming.md)) and `*one_at_a_time`.** A new run of a deployment whose\
  last run is still going is cancelled, never queued behind it.
* **Every deployment carries its domain and cadence as `tags`**, named per\
  [Naming](004-naming.md), so the UI filters deployments by either.
* **Every schedule names its time zone.** Write cron in the zone the business reads.
* **`schedules: []` with a comment** for a feed run on demand or started by another feed,\
  saying which.
* **Group deployments by domain** with a `#----- {domain}: {source}` comment.

### Not Allowed

* A cron inline in a deployment. Add an alias under `definitions`, so two feeds on the same\
  time share one line.
* Two schedules timed to run in sequence ("10:00, then 10:30 once the first is done"). A slow\
  run breaks the order silently; [chain in code](#chain-feeds-in-code).

## Chain feeds in code

A feed that needs another's data is started by it, after its load:

::: {.term}

```{#cb2 .python .number-lines}
def start_next(feed: str) -> None:
    run_deployment(f"{feed}/{feed}", job_variables=flow_run.job_variables,
                   timeout=0, as_subflow=False)
```

:::

* **Its own run, not a subflow** (`as_subflow=False`), so the next feed keeps its own\
  history, retries and alert.
* **Do not wait** (`timeout=0`). The first feed's run ends when its own load does.
* **Pass the job variables on**, so a dev run starts the next feed on dev too. A deployment\
  trigger cannot do this: it would fire a prod run after a dev one.

## Take turns on a global concurrency limit

Steps of different deployments take turns on a one-slot global concurrency limit when running\
them at once would break something they share:

* **One account**: feeds that log in with the same login.
* **One dlt pipeline**: steps that run the same pipeline name share one state and working\
  directory, so two at once clash on it.
* **One read-then-append target**: a step that reads a sheet or table, then appends what it\
  lacks, appends the same rows twice when two runs read before either writes.

Hold the slot per step, only around the load:

::: {.term}

```{#cb3 .python .number-lines}
ACME = "acme"  # one acme account, and the acme_ad_spend pipeline every region runs

with concurrency(ACME, occupy=1, strict=True):
    pipeline.run()
```

:::

`strict=True` fails the run when the limit does not exist, rather than running unguarded. The\
limit lives in the server's database, not in `prefect.yaml`: create it once per database with\
`prefect gcl create acme --limit 1`.

### Allowed {#allowed-1}

* **Name the limit after what it protects**: the account, or the pipeline and target the steps\
  share. Never after a flow or a time.
* **One module constant per limit**, with a comment saying what it protects, used at every\
  call site. A typo in a literal is a different limit, which `strict=True` only catches if\
  nobody creates it.
* **Only the steps that share the thing take the slot.** The rest of the flow runs in\
  parallel with other deployments.

### Not Allowed {#not-allowed-1}

* One flow running the feeds in order to avoid the clash: each feed loses its own run, retries\
  and alert.
* Relying on the limit for order. The slot is per step, not per flow, so another deployment's\
  step can run between two steps of one flow; and waiters are not queued in order, so the\
  first to start is not the first to get the slot.

## Registering is one-way

`deploy --all` creates and updates deployments; it never deletes one. A deployment removed or\
renamed in `prefect.yaml` stays scheduled until `prefect deployment delete` removes it.

---

[Last modified: 2026-12-04]{.note-modified}
