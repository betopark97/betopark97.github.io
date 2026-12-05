# Testing and Release Verification

What to verify as a change moves from code to a running release. Examples follow one fictional work queue. Independent of language, test runner, CI platform and deployment system; tool setup and project runbooks are out of scope. Which environment each check runs in is in [Application Environments](../006-application-environments/index.md).

## Reading Path

::: {.table-responsive}

| Page                                                                      | What it answers                                                                 |
| ------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [Test Types](001-test-types.md)                                           | what do unit, integration, end-to-end, smoke and regression tests each tell me  |
| [Test Design](002-test-design.md)                                         | how do I turn a risk into a repeatable check with a clear pass condition        |
| [Quality Assurance & Acceptance](003-quality-assurance-and-acceptance.md) | what can automation show, and what must a user or product owner accept          |
| [CI/CD](004-ci-cd.md)                                                     | what runs automatically, and how do integration, delivery and deployment differ |
| [Release Verification](005-release-verification.md)                       | how do I show the artifact I checked is the one running                         |
| [Backup, Restore & Rollback](006-backup-restore-and-rollback.md)          | how do I show recovery works, and protect writes made after a switch            |

:::

If you are adding a check, start with [Test Design](002-test-design.md). With a release candidate in hand, open [Release Verification](005-release-verification.md). If the change touches persistent data, read [Backup, Restore & Rollback](006-backup-restore-and-rollback.md) first.
