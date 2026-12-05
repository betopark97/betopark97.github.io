---
title: Project Structure
description: "A separate Prefect orchestration project alongside the pipelines it runs."
---
The orchestration folder sits beside the pipelines it runs, as its own uv project.

```
orchestration/
├── docker-compose.yml        # postgres, server, worker (see Setup)
├── Dockerfile                # worker image: locked deps of orchestration/ + ingestion/
├── prefect.yaml              # one deployment per feed: entrypoint, pool, schedule
├── .env                      # gitignored — database password, notification webhook
├── .env.example              # committed template
├── flows/
│   ├── _ingestion.py         # feed_flow, run_pipeline, start_next — every feed uses them
│   ├── _notifications.py     # notify_run, the hook every flow attaches
│   ├── ops.py                # flows that check the orchestration itself (stale_feeds)
│   └── {domain}.py           # one flow per feed of that domain
├── tests/                    # pytest against a temporary Prefect API
├── pyproject.toml            # prefect only; the pipelines' deps come from their own lock
└── uv.lock
```

## Rules

- **One flow per feed, one deployment per flow.** Each feed keeps its own schedule, history,
  retries and alert. A flow that ran several feeds would hide one failure behind the others.
- **One module per domain** under `flows/`, mirroring the pipelines' domains.
- **Shared behaviour in an underscore module.** `_ingestion.py` and `_notifications.py` are imported,
  never deployed; anything every feed must have goes there, not into each flow.
- **Checks on the orchestrator live in `ops.py`**, deployed like any other flow.
- **A flow body is three lines:** run the pipeline step, start the next feed if any, return
  the message. Each `run_pipeline` call is a task run of its own; see
  [Flow Defaults](006-flow-defaults.md#one-task-per-step-retried-alone).

```python
@feed_flow(name="marketing.acme_ad_spend", max_age=DAILY)
def acme_ad_spend():
    """Ad spend per campaign, the last days up to yesterday; then the campaigns it names."""
    message = run_pipeline("marketing__acme_ad_spend")
    start_next("marketing.acme_campaign")
    return Completed(message=message)
```

- **A comment above a flow says why it differs** from the defaults (`allow_empty`, a longer
  timeout), in one line.

***

[Last modified: 2026-12-04]{.note-modified}
