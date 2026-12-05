# Prefect

This Prefect guide follows the self-hosted open-source server, so it does not cover Prefect\
Cloud or its paid features (automations, workspaces, SSO).

Current version: Prefect 3.9.0

These pages cover how I schedule, alert on and watch the dlt pipelines in\
[dlt](../004-dlt/index.md): one flow per feed, a notification per run, and a check for the run\
that never happened. Transformation runs are out of scope.

## Reading Path

::: {.table-responsive}

| Page                                          | What it answers                                                                                           |
| --------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| [Principles](001-principles.md)               | what does monitoring a pipeline have to cover                                                             |
| [Setup](002-setup.md)                         | how do I run the server, database and worker, and what happens to runs missed while it is down            |
| [Project Structure](003-project-structure.md) | what goes where, and what a flow looks like                                                               |
| [Naming](004-naming.md)                       | what do I call this flow, deployment, schedule, or limit                                                  |
| [Deployments](005-deployments.md)             | how do I schedule a feed, chain two, or share a login                                                     |
| [Flow Defaults](006-flow-defaults.md)         | what timeout and retries does a run get, how do its steps show in the UI, and when is a success a failure |
| [Notifications](007-notifications.md)         | when do I post a run, and what does the message say                                                       |
| [Stale Feeds](008-stale-feeds.md)             | how do I notice a run that never started                                                                  |
| [Tests](009-tests.md)                         | how do I test flows and deployments without the stack                                                     |
| [Workflow](010-workflow.md)                   | which command do I run, and what to settle before adding a feed                                           |

:::

If you are scheduling a feed right now, the short path is the checklist in\
[Workflow](010-workflow.md#adding-a-feed), with [Naming](004-naming.md) and\
[Deployments](005-deployments.md) open alongside.
