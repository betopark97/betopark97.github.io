# Workflow

Which command to run, grouped by what it risks. Every `prefect` command runs inside the\
worker container, where `PREFECT_API_URL` points at the server.

::: {.term}

```{#cb1 .shell .number-lines}
# check: offline, safe any time
uv run pytest

# stack: starts and stops services; runs nothing
docker compose up -d --build            # start; rebuild the worker if a uv.lock changed
docker compose up -d                    # apply a docker-compose.yml or .env change
docker compose down                     # stop; history stays in the prefect-db volume
docker compose logs -f worker

# register: changes what the server schedules
docker compose exec worker prefect --no-prompt deploy --all
docker compose exec worker prefect deployment delete <flow>/<deployment>
docker compose exec worker prefect deployment schedule pause --all
docker compose exec worker prefect deployment schedule resume --all
docker compose exec worker prefect gcl create <limit> --limit 1

# run on dev
docker compose exec worker prefect deployment run <flow>/<deployment> \
  --job-variable 'env={"WORKSPACE__PROFILE":"dev"}' --watch

# run on prod: exactly what the schedule does
docker compose exec worker prefect deployment run <flow>/<deployment> --watch

# inspect: changes nothing
docker compose exec worker prefect deployment ls
docker compose exec worker prefect flow-run ls
docker compose exec worker prefect gcl ls
```

:::

The UI's **Run** button starts a prod run; set the job variables under **Custom run** for dev.

## Which command when

::: {.table-responsive}

| Situation                            | Run, in order                                                                |
| ------------------------------------ | ---------------------------------------------------------------------------- |
| first start on a new machine         | fill `.env`; `up -d --build`; `gcl create` per limit; `deploy --all`         |
| a `prefect.yaml` change is merged    | pull; `deploy --all`; `deployment delete` for anything removed or renamed    |
| flow or pipeline code is merged      | pull; nothing else --- the next run reads the mount                          |
| a `uv.lock` change is merged         | pull; `up -d --build`                                                        |
| bumping Prefect                      | `uv.lock` and the server image tag together; `up -d --build`; `deploy --all` |
| trying a feed before prod            | `uv run pytest`; `deploy --all`; a dev run                                   |
| a feed failed and the source is back | a prod run of that deployment                                                |
| a feed was reported stale            | check the host was awake and `docker compose ps`; a prod run of that feed    |
| pausing everything                   | `schedule pause --all`; later `schedule resume --all`                        |

:::

## Adding a feed

Answer these before scheduling; a question with no answer means the feed is not ready.

::: {.table-responsive}

| Question                                                     | Lands in                                       |
| ------------------------------------------------------------ | ---------------------------------------------- |
| which pipeline does it run?                                  | `run_pipeline("{domain}__{feed}")`             |
| what starts it: a schedule, the feed before it, or a person? | `schedules` in `prefect.yaml`, or `start_next` |
| when, in the business's time zone?                           | a schedule alias under `definitions`           |
| does another feed need its data next?                        | `start_next("{domain}.{feed}")`                |
| can a correct run load zero rows?                            | `allow_empty=True`                             |
| does it share a login or quota?                              | `shared_limit=` and a `gcl create`             |
| how old may its last success get?                            | `max_age=`                                     |
| can a run take over an hour?                                 | `timeout_seconds=`                             |

:::

Then: the flow in `flows/{domain}.py`, the deployment in `prefect.yaml`, `uv run pytest`,\
merge, `deploy --all`, one dev run, then prod.

---

[Last modified: 2026-12-04]{.note-modified}
