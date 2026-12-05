---
title: Setup
description: "A self-hosted Prefect server, database, and worker running in Docker Compose."
---
A self-hosted Prefect stack in docker compose: a database, the server, and one worker. No
Prefect Cloud.

## The stack

```yaml
# docker-compose.yml
services:
  postgres:      # the server's database: deployments, schedules, run history, limits
    image: postgres:17-alpine
    volumes: [prefect-db:/var/lib/postgresql/data]

  server:        # API, UI and the scheduler: this stack owns the schedules
    image: prefecthq/prefect:3.9.0-python3.12   # same version as prefect in uv.lock
    command: prefect server start --host 0.0.0.0
    environment:
      PREFECT_SERVER_DATABASE_CONNECTION_URL: postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}
      PREFECT_SERVER_UI_API_URL: http://localhost:4200/api
    ports: ["127.0.0.1:4200:4200"]   # localhost only: the API has no authentication

  worker:        # process worker: each flow run is a subprocess of this container
    build: {context: .., dockerfile: orchestration/Dockerfile}
    command: prefect worker start --pool orchestration --type process
    environment:
      PREFECT_API_URL: http://server:4200/api
      TZ: America/New_York           # feeds compute "today" from the local date
      FLOW_NOTIFICATION_WEBHOOK_URL: ${FLOW_NOTIFICATION_WEBHOOK_URL:-}
    volumes: [..:/opt/repo]          # the repo is mounted, not copied

volumes:
  prefect-db:
```

Postgres over the default SQLite, because the scheduler and the worker write at once. No
Redis: one server does not need it.

## Rules

### Allowed

- **A process worker that imports the pipeline in-process.** The flow sees the pipeline's
  exceptions and its row counts directly, instead of an exit code.
- **One interpreter for the orchestrator and the pipelines.** The worker image installs both
  projects' locked dependencies (`uv export --frozen` from each, one `uv pip install`).
- **Mount the repo, copy only the lock files.** A code change runs on the next run without a
  rebuild, and the secrets stay in the gitignored files the pipelines already read.
- **Pin the server image tag and `prefect` in `uv.lock` together.** Bump both in one commit.
- **Set the worker's `TZ`** to the zone the sources report in, and install `tzdata` in the
  image so the zone exists.

### Not Allowed

- Publishing the UI/API port beyond `127.0.0.1`. Anyone who reaches it can run any deployment.
- Baking secrets into the image. They come from `.env` (compose) and the mounted secrets files.

## Runs missed while the host is down

A stack on a laptop fires schedules only while the machine is awake. Either keep it awake on
power with the screen locked (`sudo pmset -c sleep 0`; a closed lid still sleeps unless a
display is attached), or let it sleep and rely on the catch-up below.

What happens to the runs it missed, measured on 3.9.0:

- **Only runs created ahead can be missed.** The scheduler keeps at least 3 runs and at least
  an hour of each schedule queued, at most 100 runs or 100 days. A daily feed therefore has 3
  runs waiting, and no more than 3 go `Late` however long the host is down.
- **A missed run goes `Late`** 15 seconds after its time and waits. There is no age cutoff:
  a run three days late is still picked up.
- **The worker submits every waiting run at once** when it comes back, the current one
  included. With [`*one_at_a_time`](005-deployments.md#declare-shared-settings-once), the
  first to reach the server takes the slot and the rest end `Cancelled`. Which one wins is a
  race, not the oldest or the newest.
- **A catch-up still running at the next scheduled time cancels that run too**, like any
  overlap.

So a feed catches up exactly once. Two things make that once enough:

### Allowed

- **Runs that are idempotent**, since the catch-up may overlap what the last run loaded.
- **A feed that loads everything since its last success**, so the one run that wins fills
  the whole gap whichever tick it was.

### Not Allowed

- A feed computing "yesterday" from the clock when it must not miss a day. The catch-up
  loads only the day it runs, and the days slept through stay empty.
- Keying the period on the run's scheduled time to fill a gap. The race picks one tick, so
  one period loads, and not even the oldest.
- Counting on a run per missed tick. Only one runs; [Stale Feeds](008-stale-feeds.md) still
  notices a feed whose catch-up failed or never came.

***

[Last modified: 2026-12-04]{.note-modified}
