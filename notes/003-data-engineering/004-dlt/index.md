# dlt

This dlt guide / note will be updated to follow the most stable version of the dlt package.\
This means that this section does not cover paid services like dltHub or paid features.

Current version: dlt 1.32.0 (pages that say otherwise name the version they were verified against).

These pages cover the conventions I use with dlt for extraction and loading only; transformation\
is dbt's job.

## Reading Path

::: {.table-responsive}

| Page                                            | What it answers                                                         |
| ----------------------------------------------- | ----------------------------------------------------------------------- |
| [Setup](001-setup.md)                           | how do I install dlt and the dashboard extras                           |
| [Conventions](002-conventions.md)               | what goes where on disk, how configs, secrets and profiles resolve      |
| [Normalization](003-normalization.md)           | how does JSON become tables, and why `max_table_nesting=0`              |
| [Sources](004-sources.md)                       | how do I get credentials for a provider                                 |
| [Workflow](005-workflow.md)                     | which command do I run, with which environment variables                |
| [REST APIs](006-rest-apis.md)                   | how do I pull an API, and fan out from a list endpoint                  |
| [Naming](007-naming.md)                         | what do I call this file, pipeline, dataset, table, or variable         |
| [Reload Windows](008-reload-windows.md)         | replace or merge, and how far back does a run re-read                   |
| [Errors and Retries](009-errors-and-retries.md) | what do I retry, and what stops the run                                 |
| [Feed Anatomy](010-feed-anatomy.md)             | what goes in a feed spec and what does the builder receive and validate |

:::

If you are adding a feed right now, the short path is [Conventions](002-conventions.md#directory-structure)\
for the layout, [Feed Anatomy](010-feed-anatomy.md) for the spec and builder, then\
[Reload Windows](008-reload-windows.md) to pick the disposition, with\
[Naming](007-naming.md) and [Errors and Retries](009-errors-and-retries.md) open alongside.
