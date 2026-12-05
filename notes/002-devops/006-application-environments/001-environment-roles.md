# Environment Roles

What each environment is for, who uses it, and how long it lives. Which resources each one owns is in [Resource Isolation](002-resource-isolation.md).

## Give each environment one job

::: {.table-responsive}

| Environment | Used by               | Job                                      | Lifetime                           | State                   |
| ----------- | --------------------- | ---------------------------------------- | ---------------------------------- | ----------------------- |
| dev         | developers, reviewers | iterate on behavior and accept changes   | standing, or brought up for review | replaceable             |
| CI test     | automated jobs        | prove one candidate revision, repeatably | one job or run                     | discarded               |
| prod        | users, operators      | serve real traffic                       | persistent and monitored           | durable and recoverable |

:::

CI test needs no standing app instance: each job brings up what it checks, then discards it.

## Record the owners before creating services

Write this down for every environment, then apply it in [Resource Isolation](002-resource-isolation.md):

::: {.term}

```{#cb1 .text .number-lines}
Environment: <dev | prod | …>
Users: <roles allowed in>
Data owner: <role>
Can deploy: <role>
```

:::

## Keep activities apart from environments

::: {.table-responsive}

| Activity                | Runs in                            |
| ----------------------- | ---------------------------------- |
| automated tests         | CI test, or locally                |
| human acceptance        | dev                                |
| production verification | prod, against the deployed release |

:::

### Allowed

* A long-lived staging app for shared integration or rehearsal, declared as its own environment with its own state and permissions.

### Not Allowed

* Prod as an unofficial staging. Rehearsals then write to real data.
* Production verification of unmerged code or disposable test writes. Prod checks only the release that was promoted.

---

[Last modified: 2026-12-04]{.note-modified}
