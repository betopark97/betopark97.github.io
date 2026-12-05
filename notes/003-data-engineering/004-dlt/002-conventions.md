# Conventions

There is not much to dlt as it's more like a lightweight tool instead of a framework. That's why the structure and conventions to setting up dlt is quite free to do as you want. However, there is a `.dlt` folder, which is a dlt-native way to manage dlt configurations.

## Directory Structure

The directory structure will look like the following:

::: {.callout-note}

## NoteNote

I manage my dependencies with uv hence the pyprojects.yml, uv.lock, and .python-version files.

:::

::: {.term}

```{#cb1 .default .numberLines}
dlt_project/
├── .dlt/
│   ├── .workspace                  # empty marker — turns on profiles (see Environments)
│   ├── config.toml                 # non-secret config (log level, runtime, [ingestion] knobs)
│   ├── secrets.toml                # gitignored — credentials shared by every profile
│   ├── dev.secrets.toml            # gitignored — dev-only credentials
│   └── prod.secrets.toml           # gitignored — prod-only credentials
│
├── sources/                        # CONNECTORS — how to read a system, shared by every feed
│   ├── google_drive.py             # @dlt.source(name=..., section=...) over a built-in source
│   ├── google_sheets.py
│   └── snowflake.py
│
├── destinations/                   # custom destinations (reverse ETL), shared
│   └── google_sheets.py            # @dlt.destination definitions
│
├── domains/                        # FEEDS — one folder per table loaded
│   ├── _common.py                  # shared by every domain: reload window, retry, validation
│   └── {domain}/
│       ├── _common.py              # helpers and IDs shared by feeds in this domain
│       └── {feed}/
│           ├── __init__.py         # @dlt.transformer / @dlt.resource + the builder
│           ├── helpers.py          # transform + validation schema
│           ├── settings.py         # table specs, endpoint settings, and defaults
│           └── README.md           # optional — quirks, manual steps
│
├── pipelines/                      # RUN layer — one module per pipeline
│   └── {domain}__{feed}__pipeline.py
│
├── schemas/                        # optional — schema contracts
│   ├── export/                     # dlt writes inferred schemas here
│   └── import/                     # pin/edit schemas here to enforce them
│
├── pyproject.toml                  # deps: dlt[{destination},parquet] + source libs
├── uv.lock
├── .python-version
├── .gitignore                      # .dlt/*secrets.toml, .dlt/state/, .dlt/data/, .venv
└── README.md
```

:::

Below will be an explanation of each of the subdirectories and files in logical order. Meaning that this is the order I would fill in the code to run my pipelines.

::: {.callout-tip}

## TipTip

A good way to build a robust pipeline is to think in enhancing the project in the following order: secrets, idempotency, error/retry handling, incremental optimizations, observability, scheduling, tests, schema drifts. This does not apply only for dlt, but for all data pipelines, too.

:::

Every name in the tree follows [Naming](007-naming.md).

### Connectors and feeds are separate

A **connector** knows how to read a system (Drive, Sheets, a database); a **feed** knows one\
file, tab or endpoint inside it and the table it loads. Start with one folder per source; split\
the connector out into `sources/{system}.py` the moment a second feed reads the same system,\
so credentials, auth and transport live once. The feed then pipes the connector into its own\
transformer:

::: {.term}

```{#cb2 .python .number-lines}
def partner_report(since: str | None = None) -> DltSource:
    return google_drive(
        bucket_url=BUCKET_URL,
        transformer=read_partner_report(since=since),
        file_glob=FILE_GLOB,
    )
```

:::

### Why a folder per feed

The folder-per-source layout is convention-by-example, *not* a hard rule --- dlt has no docs page mandating it. It is reverse-engineered from dlt's own built-in sources (`dlt/sources/*`) and the [verified-sources](https://github.com/dlt-hub/verified-sources) repo. Verified against dlt 1.28.2.

::: {.table-responsive}

| File          | Contains                                                                  | Nature                                       |
| ------------- | ------------------------------------------------------------------------- | -------------------------------------------- |
| `__init__.py` | the `@dlt.source` function; imports from the others                       | **wiring** --- reads top-to-bottom as intent |
| `settings.py` | static data: table specs, endpoint catalog, defaults                      | **data** --- no logic                        |
| `helpers.py`  | pure functions: resource builders, custom paginators/auth, row transforms | **logic** --- testable in isolation          |

:::

See [Feed Anatomy](010-feed-anatomy.md) for what goes inside a table spec.

How dlt's own shipped sources are laid out:

::: {.table-responsive}

| Source         | Files                                                              | Notes                                                                                                                      |
| -------------- | ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- |
| `filesystem`   | `__init__.py`, `settings.py`, `helpers.py`, `readers.py`           | The full trio + extra. `settings.py` is literally `DEFAULT_CHUNK_SIZE = 100`. `readers.py` holds format-specific read fns. |
| `sql_database` | `__init__.py`, `helpers.py`, `schema_types.py`, `arrow_helpers.py` | **No `settings.py`** --- nothing static to hoist. Extra `schema_types.py` for type mapping.                                |
| `rest_api`     | `__init__.py`, `typing.py`, `config_setup.py`, `utils.py`          | It's a *framework*, not a source: `typing.py` = config schema, `config_setup.py` = config→objects.                         |

:::

So the convention is loose --- sources add, skip, and rename files as their needs demand. `settings.py` holds static feed settings when the feed needs them. Add a file **when a concern earns one**, not to fill a template; an empty `helpers.py` is fine as a reserved slot.

::: {.callout-note}

## NoteNote

`dlt init` scaffolds a single-file `*_pipeline.py` quickstart, not this folder layout. The folder pattern comes from the verified-sources repo.

:::

### Scaling: catalog + builder loop

Past a handful of endpoints, stop hand-writing each resource and go data-driven:

::: {.table-responsive}

| File          | Small source                   | Scaled source                                                                     |
| ------------- | ------------------------------ | --------------------------------------------------------------------------------- |
| `settings.py` | flat `ENDPOINTS` (name→path)   | enriched catalog (name→`{table, path, params, write_disposition, primary_key}`)   |
| `helpers.py`  | (empty)                        | `build_resource(spec)` + any custom paginator/transform                           |
| `__init__.py` | hand-writes each resource      | thin `@dlt.source`; loops the catalog through the builder                         |

:::

Adding an endpoint then costs one entry in `settings.py` and zero code change. If `__init__.py` imports a builder across the module boundary, make it public (`build_resource`, not `_build_resource`).

## Configs & Secrets

There are various ways to set up configs and secrets. The one I prefer is to use the `.dlt` native features. Then use the dlt supported decorators to call them with `@dlt.source`, `@dlt.resource` and `@dlt.destination`.

::: {.callout-note}

## NoteNote

Environment variables override `secrets.toml` and `config.toml`. That's why if you prefer setting up configs and secrets with environment variables you can do so.

:::

### Configs

The configurations are managed by the `config.toml`. This file is to handle non secret variables.

::: {.term}

```{#cb3 .toml .number-lines}
[runtime]
log_level="INFO"

# Do not compress files sent to the filesystem bucket
[normalize.data_writer]
disable_compression=true

# Recommended sections for the destination (destination.module)
[destination.filesystem]
bucket_url = "s3://[your_bucket_name]"

# Arrow/polars loads skip data-lineage columns by default.
# Turn them on so every row carries 
# _dlt_load_id (joins to _dlt_loads for auditing) and _dlt_id (unique row id).
[normalize.parquet_normalizer]
add_dlt_load_id = true
add_dlt_id = true
```

:::

### Secrets

The secrets are managed by the `secrets.toml`. This file will have the variables for sources and target. The thing is that there is no hard rules to manage these and the following conventions are "one" of the default ways, but also trying to keep it modular.

::: {.term}

```{#cb4 .toml .number-lines}
[sources.{source_a}]
api_key = "..."

[sources.{source_b}.credentials]
username = "..."
password = "..."

[destination.{destination_a}]
credentials = "db://user:password@service-account/database?warehouse=warehouse_name&role=role"

[destination.{destination_b}.credentials]
host = "..."
username = "..."
password = "..."
database = "..."
```

:::

If the credentials have a predefined format like `SQL database` or `Object store & filesystem`. You can separate by provider name / pipeline name.

::: {.term}

```{#cb5 .TOML .number-lines}
[{provider}.sources.filesystem.credentials]
client_email = "..."
private_key = "..."
project_id = "..."

[{provider}.sources.sql_database.credentials]
drivername = "..."
database = "..."
username = "..."
host = "..."
port = "..."
```

:::

## Pipelines

Normally pipeline files are the starting point. It calls a source and destination through the decorators `@dlt.source` and `@dlt.destination`. However, we wouldn't make all the mess of using dlt for a project that wouldn't scale. That's why I plan to start with a scaffold that I've provided above in the directory structure part with the tree.

The pipeline script should look something like the following:

::: {.term}

```{#cb6 .python .number-lines}
import dlt

from domains._common import reload_floor
from domains.{domain}.{feed} import {feed}


def run() -> None:
    since = reload_floor()  # see Reload Windows
    pipeline = dlt.pipeline(
        pipeline_name="{domain}__{feed}",
        destination="snowflake",
        dataset_name="{domain}",
    )
    load_info = pipeline.run([{feed}(since=since)], schema=dlt.Schema("{domain}"))
    print(load_info)
    print(pipeline.last_trace.last_normalize_info)  # None when run() only finished a pending package


if __name__ == "__main__":
    run()
```

:::

`run()` is the entry point both `uv run -m pipelines.<module>` and an orchestrator call. The\
row counts are what a reviewer checks after a dev run. Why each argument is named the way it\
is: [Naming](007-naming.md#inside-dlt). Where `since` comes from:\
[Reload Windows](008-reload-windows.md).

### Replace Loads and Pending Packages

For a Snowflake pipeline that uses `replace`, stage the incoming rows before replacing the destination:

::: {.term}

```{#cb7 .python .number-lines}
pipeline = dlt.pipeline(
    pipeline_name="sales__partner_snapshot",
    destination=dlt.destinations.snowflake(replace_strategy="insert-from-staging"),
    dataset_name="sales",
)
```

:::

If a warehouse snapshot or Sheets export must always rebuild from current inputs, call `pipeline.drop_pending_packages()` before `pipeline.run(...)` on that pipeline. This discards unfinished packages. Keep pending packages when the run should resume the earlier load.

## Source

let's set the `@dlt.source`\'s parameter to `max_table_nesting=0` so that it doesn't do any normalization and we strictly do all transformations in `dbt` the right tool for transformation. we thus use dlt only for what it's best: extraction and loading (normally dlt works in three steps under the hood: extraction, normalization, and loading).

::: {.term}

```{#cb8 .default .numberLines}
@dlt.source(name="{source_name}", max_table_nesting=0)

```

:::

## Variables

Pipeline, dataset, schema, section and run-time variable names: [Naming](007-naming.md).

## Environments

To separate environments under `.dlt` make the following configurations:

* `.workspace`: leave it an empty file, it's to let dlt create its artifacts in this workspace rather than `~/.dlt`.
* `dev.secrets.toml`: exclude variables under `secrets.toml` that belong to dev and add them here.
* `prod.secrets.toml`: exclude variables under `secrets.toml` that belong to prod and add them here.
* `profile-name` (Optional): just add a single text no quotations like: `dev` or `prod` to pin the runs to a specific profile. However, I'd recommend just using `WORKSPACE__PROFILE=prod` when running pipelines to prod instead. All runs default to dev.

### IDs That Differ by Profile

Keep a profile-to-ID mapping such as `SHEET_IDS` in the feed's `settings.py`. Move shared mappings and IDs to the domain's `_common.py` when another feed in that domain uses them. Put IDs or database mappings shared across domains in `domains/_common.py`. Resolve the active value in [the pipeline](010-feed-anatomy.md#the-pipeline-resolves-the-feed-receives).

### Put the non-secret half in `{profile}.config.toml`

A profile overlay works for `config.toml` too, and that is usually the better\
file. dlt resolves a credential **field by field** across every provider, so a\
credential can be split: the part that identifies an environment goes in\
committed config, and only the actual secret stays in the gitignored file.

::: {.term}

```{#cb9 .toml .number-lines}
# .dlt/dev.config.toml  -- committed
[destination.postgres.credentials]
database = "dev_shop"
```

:::

::: {.term}

```{#cb10 .toml .number-lines}
# .dlt/secrets.toml  -- gitignored, shared by every profile
[destination.postgres.credentials]
host = "localhost"
port = 5432
username = "..."
password = "..."
```

:::

The point is reviewability: the environment-to-database map is in git and shows\
up in a diff, while nothing secret is. Only fields typed as secrets (`password`,\
API keys) are forced into `secrets.toml`; everything else resolves from config.

### The built-in profiles

`dev` (the default), `prod`, `tests`, and `access`. `dev` and `tests` are\
`LOCAL_PROFILES` --- never synced to dltHub. `tests` is worth wiring even before\
there are tests: it exists so a test run cannot touch the data you work\
against, and pointing it at a real database rather than a local duckdb file is\
what lets it catch destination-specific failures.

### State is per profile --- this is the real payoff

The workspace moves pipeline state out of `~/.dlt/pipelines/` and into\
`{run_dir}/.dlt/state/{profile}/pipelines/`. Without a workspace, a dev run and\
a prod run of the same `pipeline_name` **share one state directory** and its\
incremental cursors. That, not the config layering, is the reason to reach for\
workspaces rather than swapping `dataset_name` by hand.

Consequence when retrofitting an existing project: the moment `.workspace`\
appears, dlt stops finding the old state. Destination-side state\
(`_dlt_pipeline_state`, `_dlt_loads`, `_dlt_version`) lives in the dataset and\
is re-synced automatically, so this is usually harmless --- but copy\
`~/.dlt/pipelines/{name}` into the new location if the pipeline has incremental\
cursors you cannot afford to re-derive.

### Gotchas

* The marker file is the **only** trigger: dlt builds a `WorkspaceRunContext`\
  if and only if `.dlt/.workspace` exists. Its contents are never read.
* Do **not** run `dlthub init` in a directory that already has a `.dlt/`. It\
  scaffolds a workspace and overwrites what is there. `touch .dlt/.workspace`\
  is the whole retrofit.
* `dlt --help` hides the `profile` and `workspace` subcommands until a\
  workspace is initialized, which makes the feature look absent when it is not.
* Commit `.workspace` and every `{profile}.config.toml`; gitignore\
  `.dlt/state/`, `.dlt/data/`, `.dlt/profile-name`, and `.dlt/*.secrets.toml`.

Checking what a profile resolves to, without running a load:

::: {.term}

```{#cb11 .bash .number-lines}
WORKSPACE__PROFILE=tests python -c "
from dlt.common.configuration.resolve import resolve_configuration
from dlt.destinations.impl.postgres.configuration import PostgresCredentials
print(resolve_configuration(PostgresCredentials(), sections=('destination','postgres')).database)
"
```

:::

### Name the environment in the database, not the dataset

If the destination is Postgres, put the environment in the **database**\
(`dev_shop`, `prod_shop`) and keep `dataset_name` identical across\
profiles. Prefixing the dataset instead means every downstream source\
definition and query carries the environment as a string.

One naming trap: dlt derives its staging dataset from\
`staging_dataset_name_layout`, default `%s_staging`. A dataset named `shop`\
produces a schema `shop_staging`, which collides in meaning with a dbt\
`staging` layer in the same database. Prefix raw datasets --- `raw_shop` gives\
`raw_shop_staging`, which reads unambiguously.

## Scripts

Running a pipeline and the environment variables it takes: [Workflow](005-workflow.md#running-a-pipeline).

---

[Last modified: 2026-12-04]{.note-modified}
