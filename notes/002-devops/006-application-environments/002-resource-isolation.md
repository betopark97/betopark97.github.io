# Resource Isolation

Which resources each environment owns. Keep one deployment definition, with dev and prod configured independently: source and wiring are shared, writable state never is. What each environment is for is in [Environment Roles](001-environment-roles.md).

## Give each environment its own running resources

::: {.table-responsive}

| Resource                     | dev                                    | CI test                                   | prod                                      |
| ---------------------------- | -------------------------------------- | ----------------------------------------- | ----------------------------------------- |
| frontend and API             | own instance and endpoint              | temporary, only when a check needs it     | own instance and endpoint                 |
| database and media           | own, resettable                        | fresh synthetic fixtures, temporary paths | dedicated durable mounts, recovery copies |
| credentials and integrations | scoped dev credentials, test endpoints | mocks or scoped test credentials          | prod-only                                 |
| image and config             | candidate chosen for dev, dev config   | the exact candidate under test            | the approved release, prod config         |

:::

::: {.term}

```{#cb1 .text .number-lines}
<state-root>/
├── dev/
│   ├── db/
│   ├── media/
│   └── .env        # dev credentials only
└── prod/
    ├── db/
    ├── media/
    └── .env        # prod credentials only
```

:::

No path appears under two environments. Backups live outside both, as in [Backup, Restore & Rollback](../005-testing-and-release-verification/006-backup-restore-and-rollback.md#make-the-recovery-set-complete).

## Check isolation on the running services

* **Inspect what runs, not what the definition says.** Check the rendered config, bound ports, running image IDs and effective mounts. A profile or a different port does not separate a shared database mount.
* **Point each frontend at its own environment's API.** A dev frontend calling the prod API writes test actions into real data.
* **Give operators only the release actions they need.** A broader grant lets a routine deploy reach state it should not.

### Allowed

* Shared source, templates and one verified immutable artifact.
* Frontend and API in one container per environment.
* A separately approved, isolated copy of real data, only when synthetic data cannot show the problem.

### Not Allowed

* Writable database files, media directories, credentials or backup locations shared between environments or projects. One side's write becomes the other's state.
* CI pointed at live private data.
* Copying dev edits into prod.
* Resetting prod state on container startup. A restart then wipes real data.

Where each check runs inside these limits is in [Testing Boundaries](003-testing-boundaries.md).

---

[Last modified: 2026-12-04]{.note-modified}
