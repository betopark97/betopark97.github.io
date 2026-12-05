# Stale Feeds

A failure hook cannot report a run that never started: the host asleep, the stack down, a\
schedule paused and forgotten. A stale-feed check is the dead man's switch for those. It asks\
the opposite question --- when did this feed last succeed --- on its own schedule.

## Every scheduled feed declares a `max_age`

How old its last successful prod run may get before someone is told:

::: {.term}

```{#cb1 .python .number-lines}
DAILY = timedelta(hours=26)
WEEKLY = timedelta(days=7, hours=2)
MONTHLY = timedelta(days=31, hours=2)

@feed_flow(name="sales.store", max_age=WEEKLY)
```

:::

::: {.table-responsive}

| Cadence | `max_age` | Why the slack                                                              |
| ------- | --------- | -------------------------------------------------------------------------- |
| daily   | 26 h      | the check may run at the same hour as the feed, so it sees yesterday's run |
| weekly  | 7 d 2 h   | the same, a week out                                                       |
| monthly | 31 d 2 h  | the longest month, plus the same margin                                    |

:::

A feed run on demand or started by a person leaves `max_age` out: nobody expects it on a\
clock. A feed started by another (`start_next`) does set one, since a broken chain is also\
a missed run. A test fails any scheduled deployment without a `max_age`; see\
[Tests](009-tests.md).

## The check

::: {.term}

```{#cb2 .python .number-lines}
@feed_flow(name="ops.stale_feeds")
def stale_feeds():
    now = datetime.now(timezone.utc)
    watched = watched_flows()  # every deployment in prefect.yaml whose flow sets max_age
    stale = []
    with get_client(sync_client=True) as client:
        for f in watched:
            last = last_success(client, f.name)  # latest COMPLETED run, dev runs skipped
            if last is None:
                stale.append(f"{f.name}: no successful prod run")
            elif now - last > f.max_age:
                stale.append(f"{f.name}: last success {last.astimezone(LOCAL_TZ):%Y-%m-%d %H:%M %Z}")
    if stale:
        raise StaleFeeds("; ".join(stale))
    return Completed(message=f"{len(watched)} watched feeds fresh")
```

:::

* **It reads `prefect.yaml`, not a list of its own.** Adding a feed with a `max_age` is all\
  it takes to be watched.
* **Only prod successes count.** A dev run proves nothing about the scheduled one.
* **It fails to alert.** Raising makes the normal failure hook post, listing every stale\
  feed in one message; nothing new to wire.
* **It posts when everything is fresh too**, so silence never has to mean "fine".
* **It runs daily, and never retries.** Its failure is the report; it calls no step, and\
  flows do not retry.

## What it cannot do

It runs on the same stack it watches. When the host is down it cannot post; it notices\
afterwards, on the first run once the host is back. A check that alerts while the host is\
down needs something outside it (an external heartbeat service pinged by the check).

---

[Last modified: 2026-12-04]{.note-modified}
