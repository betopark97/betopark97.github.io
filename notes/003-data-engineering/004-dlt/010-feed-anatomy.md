# Feed Anatomy

[Conventions](002-conventions.md#directory-structure) shows which files a feed has. This note covers what goes inside them.

## One Spec per Destination Table

Declare each destination table as a dictionary literal in `settings.py`. Keep its name under `table` so readers and tools can find it by inspecting the file. Keep the settings for that table in the same dictionary.

::: {.table-responsive}

| Key                  | Holds                                                                             | When                            |
| -------------------- | --------------------------------------------------------------------------------- | ------------------------------- |
| `table`              | The destination table name, passed as the resource's `name`                       | Always                          |
| `merge_key`          | The column or columns passed as the resource's `merge_key`                        | When the merge uses a merge key |
| `types`              | A mapping of column names to types for columns the reader would infer incorrectly | Untyped sources                 |
| `query`              | The SQL that reads rows for the table                                             | Database sources                |
| Source location keys | Where to read the rows                                                            | Depends on the source           |

:::

Use `SPEC` for one table. For several tables, use a `SPECS` dictionary keyed by a handle and pass the handle to the builder.

::: {.term}

```{#cb1 .python .number-lines}
SPECS = {
    "store": {"table": "store_mapping", "tab": "Stores"},
    "region": {"table": "region_mapping", "tab": "Regions"},
}

def mapping(handle: str, sheet_id: str) -> DltSource: ...
```

:::

**Allowed**

* A `TypedDict` annotation on a dictionary literal, such as `SPEC: TableSpec = {...}`.
* One literal spec per possible destination when a run argument selects the table.

**Not Allowed**

* Table settings in separate constants such as `TARGET_TABLE`, `MERGE_KEY`, or `<PREFIX>_RANGE`.
* Constructing a spec with a function or dataclass call.
* Computing a table name with an f-string or deriving it from the handle.

## Spec Keys by Source Kind

Use the source settings that the reader needs to locate rows and interpret their columns.

Put the tab, optional cell range, and zero-based header row in the spec. For a positional mapping, list the expected headers and output fields in matching order. Check both lists and the source header before renaming, and fail if an expected header is missing.

Resolve the sheet ID from `SHEET_IDS` in the pipeline and pass it to the builder. For a feed with multiple tabs, select the spec by handle.

::: {.term}

```{#cb2 .python .number-lines}
SPECS = {
    "partners": {
        "table": "partner",
        "tab": "Partners",
        "cell_range": "A:C",
        "header_row": 1,
        "header": ["Partner", "Country", "Joined"],
        "fields": ["partner_name", "country", "joined_on"],
    },
}
```

:::

Keep the file glob as a feed default and put the workbook sheet and zero-based header row in the table spec. Use one `RENAME` mapping per feed. Accept known header aliases, require every expected field, and reject ambiguous matches before renaming. Give Drive report builders the signature `(file_glob=FILE_GLOB, since=None)`.

::: {.term}

```{#cb3 .python .number-lines}
FILE_GLOB = "*_partner_report_*.xlsx"
SPEC = {
    "table": "partner_report",
    "merge_key": "report_month",
    "sheet": "Summary",
    "header_row": 2,
}
RENAME = {
    "Gross Sales": "gross_sales",
    "Sales": "gross_sales",
    "Month": "report_month",
}
```

:::

For a feed that reads selected columns from one table, declare the source database, schema, table, and columns together under `source`. Resolve the database for the active profile in the pipeline and pass it to the builder. Keep the warehouse input under `source` and the dlt destination under the top-level `table` key.

::: {.term}

```{#cb4 .python .number-lines}
SPEC = {
    "table": "customer",
    "source": {
        "database": "{database}",
        "schema": "SALES",
        "table": "CUSTOMERS",
        "columns": ["CUSTOMER_ID", "COUNTRY"],
    },
}
```

:::

Build the final SELECT from these settings using the connector's identifier quoting. Use a database selected from configuration and bind run-time filter values through the connector. For joins, calculations, or other custom SQL, keep an explicit `query` in the spec. Use uppercase SQL keywords and name shared queries with a `_QUERY` suffix.

Keep the file glob as a feed default. Read names and types from the file schema and add `types` when a type needs an explicit override. Use the same `(file_glob=FILE_GLOB, since=None)` signature when exposing a file selection and reload window.

::: {.term}

```{#cb5 .python .number-lines}
FILE_GLOB = "events_*.parquet"
SPEC = {"table": "event", "merge_key": "event_date"}
```

:::

Use the [endpoint catalog](002-conventions.md#scaling-catalog--builder-loop) for endpoint-specific settings. Declare the destination table in each warehouse-bound entry. Expose a `DltSource` from the feed builder so the pipeline can call `pipeline.run(feed())`.

## Spec Keys by Destination

### Warehouse Table

Pass the spec's top-level `table` as the dlt resource name. Use the domain name as the pipeline's dataset.

### Google Sheets

Resolve the spreadsheet ID from `SHEET_IDS` in the pipeline and pass the spec's `tab` to the Sheets destination. Write the output columns in the order declared by the spec, and provide one displayed name in `header` for each column.

Choose exactly one input form for a warehouse-backed export:

* **Simple table read.** Declare `source` with database, schema, table, and columns. The builder generates the SELECT. The order of `source["columns"]` gives the output order.
* **Custom SQL.** Declare `query` and list its output field names in `fields` in the order they should be written. Use this form for joins, calculations, or feed-specific SQL.

A sheet-only destination spec names its output with `tab`. The table inside `source` is the warehouse input.

::: {.term}

```{#cb6 .python .number-lines}
SHEET_SPEC = {
    "source": {
        "database": "{database}",
        "schema": "SALES",
        "table": "PARTNERS",
        "columns": ["PARTNER_NAME", "COUNTRY"],
    },
    "tab": "Partners",
    "header": ["Partner", "Country"],
}
```

:::

## The Pipeline Resolves, the Feed Receives

Resolve run-dependent inputs in `run()`. Read the active profile and config there, compute the reload window once, and pass the resulting values, such as `sheet_id`, `database`, or `since`, to the builder. Connector credentials still resolve through the connector configuration.

::: {.term}

```{#cb7 .python .number-lines}
def run() -> None:
    profile = dlt.current.run_context().profile
    sheet_id = SHEET_IDS[profile]
    database = DATABASES[profile]
    pipeline.run(partner_export(sheet_id=sheet_id, database=database))
```

:::

Validate a run option before calling the builder. Put a check used by several pipelines in their shared `_common.py`. See [profile-specific IDs](002-conventions.md#ids-that-differ-by-profile) for where to keep the mappings.

## Validation and Shared Helpers

Validate warehouse-bound rows before yielding them to dlt. Call `validate(schema, df, table)` from `domains/_common.py` so schema failures identify the destination table in one line. Keep each feed's schema and any source-specific reconciliation checks with that feed.

Give vendor reports a schema that covers the full expected output, including required columns and types. Validate after mapping source headers to output fields so a report format change fails before rows load.

::: {.table-responsive}

| If a helper serves          | Keep it in                    |
| --------------------------- | ----------------------------- |
| One feed                    | The feed's `helpers.py`       |
| Several feeds in one domain | `domains/{domain}/_common.py` |
| More than one domain        | `domains/_common.py`          |

:::

Put client construction, credential resolution, and shared service operations in the connector. For download retries, use the shared helper described in [Errors and Retries](009-errors-and-retries.md#the-hand-rolled-shape).

### Check Feed Conventions

Run one static checker from a Make target and CI. Inspect the literal declarations in `settings.py` without importing feeds. Check that warehouse specs declare `table`, that Sheets feeds can resolve their sheet IDs from an allowed mapping location, and that pipeline file stems follow [Naming](007-naming.md). For Sheets exports, check the destination `tab` and the matching output-field and header counts.

---

[Last modified: 2026-12-05]{.note-modified}
