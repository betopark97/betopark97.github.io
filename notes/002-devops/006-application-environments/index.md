# Application Environments

Which environments an application gets, what each one owns, where each check runs, and how a change reaches production. Version-independent. Tool setup, migration procedures and project runbooks are out of scope; test design and release evidence are in [Testing and Release Verification](../005-testing-and-release-verification/index.md).

## Reading Path

::: {.table-responsive}

| Page                                            | What it answers                                                       |
| ----------------------------------------------- | --------------------------------------------------------------------- |
| [Environment Roles](001-environment-roles.md)   | who uses dev, CI test and prod, and does each need a standing service |
| [Resource Isolation](002-resource-isolation.md) | which services, state and credentials must stay separate              |
| [Testing Boundaries](003-testing-boundaries.md) | which check runs in CI, which in dev, and which after promotion       |
| [Release Promotion](004-release-promotion.md)   | how does an accepted change reach prod without carrying dev state     |

:::

If you are configuring services right now, the short path is [Resource Isolation](002-resource-isolation.md). If you are preparing a deploy, open [Release Promotion](004-release-promotion.md) with [Release Verification](../005-testing-and-release-verification/005-release-verification.md) alongside.
