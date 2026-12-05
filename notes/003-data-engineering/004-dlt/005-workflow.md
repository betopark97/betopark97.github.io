# Workflow

## Command Line Interface

`dlt pipeline`

when dev testing and you want to only drop a pipeline

`dlt pipeline {source} drop {table}`

when performing a refresh to changes:

`drop_sources`: Drops all tables in the source + source/resource state. Do it when fixes changed the DDL.

`drop_resources`: Drops tables for only the resources in that run. Also, do it when fixes changed the DDL.

`drop_data`: Truncates rows only (doesn't delete and recreate the table), and schema stays untouched. Honestly, don't think it will be used as the default is it delete + insert and merge strategies already deal with this.

## Running a pipeline

Run each pipeline as a module from the directory that holds `.dlt/`. dlt finds its config,\
secrets and workspace from the working directory, and errors out anywhere else.

::: {.term}

```{#cb1 .shell .number-lines}
cd ingestion
uv run -m pipelines.sales__partner_report__pipeline
WORKSPACE__PROFILE=prod uv run -m pipelines.sales__partner_report__pipeline
INGESTION__MONTHS_BACK=all uv run -m pipelines.sales__partner_report__pipeline
```

:::

::: {.table-responsive}

| Environment variable                  | Default                        | Effect                                                                                                  |
| ------------------------------------- | ------------------------------ | ------------------------------------------------------------------------------------------------------- |
| `WORKSPACE__PROFILE`                  | `dev`                          | which profile's secrets and database load; see [Environments](002-conventions.md#environments)          |
| `INGESTION__{KEY}`                    | `[ingestion]` in `config.toml` | a run-time knob, e.g. `INGESTION__MONTHS_BACK={int\|all}`; see [Reload Windows](008-reload-windows.md)  |
| `PIPELINES__{pipeline_name}__REFRESH` | unset                          | `drop_sources`, `drop_resources` or `drop_data` for this run; see [above](#command-line-interface)      |
| `PROGRESS`                            | unset                          | `log` prints extract/normalize/load progress as log lines                                               |

:::

### Wrap them in make for humans

People run a make target; the target sets the environment and runs the module. A target\
variable drops the `INGESTION__` prefix (`MONTHS_BACK=6`), and `PROFILE=prod` becomes\
`WORKSPACE__PROFILE=prod`. Every target has a `-prod` twin, so a prod load is always typed out.

::: {.term}

```{#cb2 .make .number-lines}
define run_dlt
	@for p in $(1); do \
	    (cd ingestion && \
	        WORKSPACE__PROFILE=$(PROFILE) \
	        $(if $(MONTHS_BACK),INGESTION__MONTHS_BACK=$(MONTHS_BACK),) \
	        uv run -m pipelines.$$p) || failed="$$failed $$p"; \
	done; \
	[ -z "$$failed" ] || { echo "failed:$$failed"; exit 1; }
endef
```

:::

For a single pipeline, pass the module stem directly:

::: {.term}

```{#cb3 .make .number-lines}
sales-partner-report:
	$(call run_dlt,sales__partner_report__pipeline)

sales-partner-report-prod:
	@$(MAKE) --no-print-directory sales-partner-report PROFILE=prod
```

:::

The loop keeps going past a failed pipeline and exits non-zero at the end with the failures\
listed. Bots (an orchestrator) skip make and call each pipeline's `run()` with the same\
environment variables.

---

[Last modified: 2026-12-04]{.note-modified}
