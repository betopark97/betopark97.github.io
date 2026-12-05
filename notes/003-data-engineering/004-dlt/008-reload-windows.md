# Reload Windows

How a feed decides what to write and how far back each run re-reads. The variables\'\
spelling is in [Naming](007-naming.md#run-time-variables); running with them is in\
[Workflow](005-workflow.md#running-a-pipeline).

## Pick the write disposition from the source

::: {.table-responsive}

| Source shape                                    | Disposition | Key                             | Example                            |
| ----------------------------------------------- | ----------- | ------------------------------- | ---------------------------------- |
| a hand-kept lookup, complete in every read      | `replace`   | \—                              | a mapping tab                      |
| files that arrive per period                    | `merge`     | `merge_key` = the period column | monthly partner reports            |
| a day-grain scrape, recent days still corrected | `merge`     | `merge_key` = the date          | daily ad spend                     |
| a snapshot whose dropped rows must stay         | `merge`     | `primary_key` = the entity id   | the store list, closed stores kept |

:::

`merge_key` and `primary_key` behave differently, and the difference matters for re-sent\
files:

* **`merge_key`** deletes every destination row whose key value appears in the load, then\
  inserts. A re-sent month with fewer lines leaves no stale lines behind.
* **`primary_key`** upserts row by row. A line removed from the source stays in the table.

Use `merge_key` on a period whenever the source delivers the period whole.

### Allowed

* Stamp the period from the file name onto every row, then check that one file holds exactly\
  one period. The merge key is only as good as that stamp.
* `replace` for a lookup, so rows deleted from the sheet disappear from the table.

### Not Allowed

* `append` for anything re-runnable. Every retry or re-run duplicates rows.
* `replace` on a source that can come back empty or headerless (a broken `IMPORTRANGE` reads\
  as `#REF!`). Refuse that read before yielding, or the table empties; see\
  [Errors and Retries](009-errors-and-retries.md#stop-dont-retry).

## Reload a rolling window, not everything

A `merge` feed re-reads only a recent window: the last `months_back` report months (default\
`3`), or the last `days_back` days for a day-grain feed. Files older than the window are\
skipped **by name, before download**, so a run costs the window, not the history.

::: {.term}

```{#cb1 .toml .number-lines}
# .dlt/config.toml
[ingestion]
months_back = 3
```

:::

::: {.term}

```{#cb2 .python .number-lines}
# domains/_common.py
DEFAULT_MONTHS_BACK = 3

def reload_floor() -> str | None:
    """First of the month `months_back` months ago; None for `all`."""
    raw = dlt.config.get("ingestion.months_back", str) or str(DEFAULT_MONTHS_BACK)
    return None if raw.strip().lower() == "all" else recent_floor(int(raw))
```

:::

::: {.term}

```{#cb3 .python .number-lines}
# domains/{domain}/{feed}/settings.py
SPEC = {
    "table": "partner_report",
    "merge_key": "report_month",
}
```

:::

::: {.term}

```{#cb4 .python .number-lines}
# domains/{domain}/{feed}/__init__.py
from .settings import SPEC

@dlt.transformer(
    name=SPEC["table"],
    write_disposition="merge",
    merge_key=SPEC["merge_key"],
)
def read_report(items, since: str | None = None):
    for file_obj in items:
        if since is not None and report_month_from_name(file_obj["file_name"]) < since:
            continue  # outside the window: not downloaded, not touched
        ...
```

:::

::: {.term}

```{#cb5 .python .number-lines}
# pipelines/{domain}__{feed}__pipeline.py
def run() -> None:
    since = reload_floor()  # resolved at run time, never at import
    pipeline.run([report(since=since)], schema=dlt.Schema("{domain}"))
```

:::

Rules that keep the window honest:

* **Resolve the window in `run()`, pass it in as an argument.** The feed takes `since` as a\
  parameter, so a test or a one-off passes a date directly and no feed reads config on import.
* **`all` means no floor.** The value is read as a string so the same key carries `6` or `all`.
* **A file covering several months maps to its last month.** A quarter workbook (`Q1_2026`)\
  resolves to `2026-03-01`, not `2026-01-01`; keyed to the quarter start, a still-current\
  quarter would fall behind a three-month floor two months early.
* **A day window ends yesterday, in the source's time zone.** `end = yesterday(SOURCE_TZ)`, and\
  `all` starts at the feed's `BACKFILL_START`.

### Why not `dlt.sources.incremental`

The window is recomputed from the calendar on every run, so nothing about it lives in pipeline\
state. A dev run, a prod run and a `drop_sources` refresh can never disagree about where a\
feed stopped, and a vendor re-sending an old month is handled by widening the window for one\
run instead of resetting a cursor.

Reach for `dlt.sources.incremental` when the source itself filters by an ever-increasing\
cursor (`updated_at`, an id) and re-reading the window is too expensive to do every run.

## Which window when

::: {.table-responsive}

| Situation                     | Run                                                           |
| ----------------------------- | ------------------------------------------------------------- |
| first load of a feed          | `MONTHS_BACK=all` (or `DAYS_BACK=all`)                        |
| the regular run               | nothing: the default window                                   |
| a vendor re-sent an old month | `MONTHS_BACK=<months since that month>`                       |
| the table's shape changed     | `PIPELINES__{pipeline_name}__REFRESH=drop_sources` plus `all` |

:::

A window that finds no data creates no table. The first prod run of a sparse feed needs `all`,\
or the table does not exist for downstream models to read.

---

[Last modified: 2026-12-04]{.note-modified}
