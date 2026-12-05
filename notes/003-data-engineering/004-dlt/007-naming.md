# Naming

Every naming rule for a dlt project lives on this page. Where the files sit is in\
[Conventions](002-conventions.md#directory-structure); the table and column names dbt gives\
downstream are in [dbt Naming](../005-dbt/003-naming.md).

Two words carry the whole scheme:

* **domain** --- the business area the data belongs to (`sales`, `marketing`, `finance`). It becomes\
  the warehouse schema.
* **feed** --- a source file, tab, endpoint, or related group that loads one or more tables\
  (`partner_report`, `acme_ad_spend`, `mapping`).

## Files

::: {.table-responsive}

| Thing                  | Pattern                                   | Example                                                |
| ---------------------- | ----------------------------------------- | ------------------------------------------------------ |
| Connector              | `sources/{system}.py`                     | `sources/google_drive.py`                              |
| Custom destination     | `destinations/{system}.py`                | `destinations/google_sheets.py`                        |
| Feed folder            | `domains/{domain}/{feed}/`                | `domains/sales/retail__partner_report/`                |
| Shared by every domain | `domains/_common.py`                      | reload window, retry, validation                       |
| Shared by one domain   | `domains/{domain}/_common.py`             | the domain's file and sheet ids                        |
| Pipeline module        | `pipelines/{domain}__{feed}__pipeline.py` | `pipelines/sales__retail__partner_report__pipeline.py` |

:::

Name the feed folder `{entity}` or `{channel}__{entity}`. Use a business channel or\
platform when it distinguishes feeds for the same entity. Keep the domain in the parent folder.\
Use the system's name for connectors and destinations, such as `google_sheets` or `snowflake`.

The module and `pipeline_name` share the `{domain}__{feed}` stem. A feed at\
`domains/sales/retail__partner_report/` runs from\
`sales__retail__partner_report__pipeline.py` with `pipeline_name="sales__retail__partner_report"`.\
Without a channel, use `sales__partner_report`. Each warehouse resource takes its name\
from its own spec, including when one feed loads several tables.

Feed and table names are **singular** (`partner_report`, `product_cost`): one row is one report\
line, one cost. A feed is named after its source and entity, not after the vendor alone ---\
`acme_ad_spend`, not `acme`, because a vendor usually ships more than one feed.

## Inside dlt

::: {.table-responsive}

| Argument                       | Rule                                                     | Example                                       |
| ------------------------------ | -------------------------------------------------------- | --------------------------------------------- |
| `pipeline_name`                | `{domain}__{feed}`, where the feed can include a channel | `sales__retail__partner_report`               |
| `dataset_name`                 | the domain                                               | `sales` → `RAW.SALES`                         |
| `schema=dlt.Schema(...)`       | the domain, same as the dataset                          | `dlt.Schema("sales")`                         |
| resource / transformer `name`  | the table, from `spec["table"]` in `settings.py`         | `partner_report`                              |
| `@dlt.source(name=, section=)` | the connector's system, both the same                    | `name="google_drive", section="google_drive"` |

:::

Why each one:

* **`pipeline_name` is the state and reset unit.** Local state, the destination's\
  `_dlt_pipeline_state` row and `PIPELINES__{pipeline_name}__REFRESH` all key on it. Prefix\
  the domain so two domains can never collide on a feed name, and so a list of pipelines\
  sorts by domain. Renaming it starts the pipeline with empty state; harmless for the\
  stateless windows in [Reload Windows](008-reload-windows.md), costly for a\
  `dlt.sources.incremental` cursor. If the renamed pipeline needs to resume that cursor,\
  migrate its state and verify the restored cursor before the first scheduled run.
* **Pass the schema by the domain.** Without `schema=`, dlt names the schema after the\
  source, so a domain fed over two connectors (Drive and Sheets) gets two dlt schemas in one\
  dataset. Naming it after the dataset keeps one schema per warehouse schema.
* **The connector name is the secrets path.** `section=` decides where credentials resolve:\
  `section="google_drive"` reads `[sources.google_drive.filesystem.credentials]`. The path has\
  no pipeline segment, so one service account serves every pipeline using that connector.

The environment does not appear in any of these names. It lives in the database the profile\
points at; see [Name the environment in the database](002-conventions.md#name-the-environment-in-the-database-not-the-dataset).

## Constants

Use these names for feed settings. See [Feed Anatomy](010-feed-anatomy.md) for the spec fields.

::: {.table-responsive}

| Constant                              | Holds                                                         |
| ------------------------------------- | ------------------------------------------------------------- |
| `SPEC`, `SPECS`                       | one table spec or a mapping of table specs keyed by handle    |
| `SHEET_IDS`                           | spreadsheet IDs keyed by profile                              |
| `*_QUERY`                             | a shared SQL statement                                        |
| `RENAME`                              | source header names mapped to output field names              |
| `*_SCHEMA`                            | the expected shape of the rows, in the feed's validation code |
| `BUCKET_URL`, `FILE_GLOB`             | where a Drive feed lists files, and which ones                |
| `DEFAULT_DAYS_BACK`, `BACKFILL_START` | a day-grain feed's default window and its `all` start         |
| `PAUSE_SECONDS`                       | the wait between two requests to one host                     |
| `RETRY_WAITS`                         | the waits between attempts, one per retry                     |

:::

## Run-time variables

Knobs that change per run, not per feed, live in one `[ingestion]` section:

::: {.table-responsive}

| Layer                   | Spelling                                 | Example                                          |
| ----------------------- | ---------------------------------------- | ------------------------------------------------ |
| `config.toml` (default) | `[ingestion]` + lowercase key            | `months_back = 3`                                |
| environment (per run)   | `INGESTION__{KEY}`                       | `INGESTION__MONTHS_BACK=6`                       |
| code                    | `dlt.config.get("ingestion.{key}", str)` | `dlt.config.get("ingestion.months_back", str)`   |
| Makefile                | `{KEY}`, no prefix                       | `make sales-retail-partner-report MONTHS_BACK=6` |

:::

Read the value as `str`, so one key can hold a number or the word `all`. Keep a\
`DEFAULT_{KEY}` constant in code as the fallback when nothing is configured. A key goes in\
`config.toml` only when every feed shares its default (`months_back`); a feed-specific default\
(`days_back`) stays in that feed's `settings.py`.

## Make targets

::: {.table-responsive}

| Thing     | Pattern                         | Example                            |
| --------- | ------------------------------- | ---------------------------------- |
| Target    | The pipeline stem in kebab-case | `sales-retail-partner-report`      |
| Prod twin | `{target}-prod`                 | `sales-retail-partner-report-prod` |

:::

One target per pipeline, never one target for unrelated sources: a failure in one would hide\
behind the others. Pass the module stem directly to `run_dlt` for a single-pipeline target.

---

[Last modified: 2026-12-04]{.note-modified}
