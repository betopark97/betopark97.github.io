# Errors and Retries

Which failures a feed retries, which ones stop the run, and where each retry lives. Pacing\
requests to a rate-limited API is in [REST APIs](006-rest-apis.md#fan-out-a-param-that-comes-from-another-endpoint).

## Two layers, two jobs

::: {.table-responsive}

| Layer   | Retries                       | Lives in                                                                                    | Cost of one retry |
| ------- | ----------------------------- | ------------------------------------------------------------------------------------------- | ----------------- |
| request | one download or one HTTP call | the feed, around that call                                                                  | one request       |
| run     | the whole pipeline            | the orchestrator ([Prefect](../008-prefect/006-flow-defaults.md#retry-the-whole-run-twice)) | the whole run     |

:::

Retry at the request layer first. An exception that escapes a transformer takes down the\
whole extract package, losing every file already processed in that run; a request-level\
retry costs one re-download instead.

The run layer only works because every run is idempotent: `merge` on a period or `replace`\
writes the same table no matter how many times it runs. See\
[Reload Windows](008-reload-windows.md).

## Retry transient, fail permanent

::: {.table-responsive}

| Failure                                            | Retry?                             | Why                                                          |
| -------------------------------------------------- | ---------------------------------- | ------------------------------------------------------------ |
| timeout, dropped connection, SSL error (`OSError`) | yes                                | the next attempt usually lands                               |
| HTTP `429`, `5xx`                                  | yes                                | the server asked for a pause, or hiccupped                   |
| HTTP `200` carrying an error page or no data       | yes, by raising inside the attempt | a maintenance page is transient                              |
| HTTP `401`, `403`, `404`                           | **no**                             | a retry cannot fix access or a wrong path                    |
| a validation failure                               | **no**                             | the data is wrong; see [Stop, don't retry](#stop-dont-retry) |

:::

## Use dlt's retrying client when you can

`dlt.sources.helpers.requests` and `RESTClient` already retry connection errors, `429` and\
`5xx` with exponential backoff, and honour `Retry-After`. Tune them in config rather than code\
(defaults shown, dlt 1.32.0):

::: {.term}

```{#cb1 .toml .number-lines}
[runtime]
request_timeout = 60
request_max_attempts = 5
request_backoff_factor = 1
request_max_retry_delay = 300
```

:::

Hand-roll a retry only when the call does not go through that client:

* a Drive read through dlt's `filesystem` source (fsspec, not `requests`)
* a scraper on `curl_cffi`, which impersonates a browser to get past bot protection
* a response dlt would count as a success that is not one

## The hand-rolled shape

Put the retry loop for a shared operation, such as a Drive download, in `domains/_common.py`. Call the helper from each feed and keep parsing, validation, and between-request pacing outside the retry loop.

::: {.term}

```{#cb2 .python .number-lines}
from domains._common import download_with_retry

rows = parse_report(download_with_retry(file_obj))
```

:::

Fixed attempts, a growing wait, a warning per retry, and the original exception re-raised\
after the last attempt.

::: {.term}

```{#cb3 .python .number-lines}
# settings.py
RETRY_WAITS = (30, 60, 120)  # seconds before retry 1, 2, 3
PAUSE_SECONDS = 3            # between two requests, success or not

# helpers.py
for attempt, wait in enumerate((*RETRY_WAITS, None), start=1):
    try:
        exports.append(export(start, end))  # raises on a bad status or an empty page
        break
    except Exception as err:
        if wait is None:
            raise
        logger.warning(f"{start}..{end} failed ({err!r}), attempt {attempt}; retrying in {wait}s")
        time.sleep(wait)
time.sleep(PAUSE_SECONDS)
```

:::

For a narrower set of retryable errors, classify first and re-raise the rest at once:

::: {.term}

```{#cb4 .python .number-lines}
def _transient(e: Exception) -> bool:
    if isinstance(e, HttpError):
        return e.status_code == 429 or e.status_code >= 500
    return isinstance(e, OSError)
```

:::

### Allowed

* Retry constants in `settings.py`, or `domains/_common.py` when every domain shares them.
* A `__main__` self-check with the waits set to `0`: a flaky stub succeeds after two failures,\
  a persistent one still raises, a `403` raises on the first attempt.

### Not Allowed

* A bare `except` that logs and continues. A swallowed failure loads a partial window that\
  looks complete.
* Retrying inside a retry. If the client already retries, do not wrap it in a loop too; the\
  attempts multiply.

## Stop, don't retry

A data problem fails the run before anything loads, so it never reaches the tables people\
query.

* **Validate every frame before yielding it** (Pandera). A failed check raises, and the load\
  never starts.
* **Raise in one line.** Log the table, the check that failed and up to ten offending rows,\
  so the failure reads without the traceback.
* **Refuse an empty or headerless read on a `replace` feed.** Check the expected header and\
  at least one row before yielding; a broken sheet otherwise replaces the table with nothing.

These are deterministic: a retry fails the same way, so the orchestrator's retries only delay\
the alert. Fix the source, then re-run.

## Gotchas

* **A run after a failed load does not load new data.** A failed load leaves its package\
  pending in the pipeline's working directory. The next `pipeline.run(data)` loads that\
  package and exits without extracting `data` (dlt logs a warning). Its trace then has no\
  extract step, `last_trace.last_extract_info is None`, and `last_normalize_info` is `None`\
  when the package was already normalized. So never read `.row_counts` off it unguarded, and\
  call `run()` once more for the new data. The orchestrator does that second call: see\
  [Prefect Flow Defaults](../008-prefect/006-flow-defaults.md#one-task-per-step-retried-alone).
* **Do not pass `cache_type="all"` to a gdrive file open** to force a whole-file read. The\
  cache fetches inside its constructor, before the file object has its id, and dies with\
  `AttributeError`. Retry the plain `open().read()` instead.
* **A Drive folder listing fails transiently too.** The `gdrive` backend lists the folder on\
  open, and that call can answer `500`, `503` or `429`; the same retry covers it.

---

[Last modified: 2026-12-04]{.note-modified}
