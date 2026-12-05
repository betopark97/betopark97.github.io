# Testing Boundaries

Which environment each check runs in, chosen by what the check must show. Pipeline terms are in [CI/CD](../005-testing-and-release-verification/004-ci-cd.md); test types are in [Test Types](../005-testing-and-release-verification/001-test-types.md).

## Match the check to the environment

::: {.table-responsive}

| Where                 | Verify                                                                                                                               | Does not show                                                            |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------ |
| CI test               | logic, schema, API persistence, rejection and rollback, on synthetic inputs; a build from locked inputs; a smoke test of the package | the image runs on the real host; a real device reaches the private route |
| dev                   | representative workflows on isolated state; reviewer acceptance against agreed criteria                                              | dev data or the unmerged branch is fit for prod                          |
| prod, after promotion | the live artifact, mounts and route; one known read; one approved harmless action                                                    | a backup works --- that takes an independent restore                     |

:::

## Test the packaged release with made-up data

* **Run the built release, not the source checkout.** Only the package exercises the runtime prod gets.
* **Give it prod's class of permissions and config, with isolated data.** The check then fails where prod would.
* **Test refused operations too.** A rejected operation must leave state unchanged.
* **Check access from outside the service.** A request from inside shows neither that users can reach it nor that unauthorized users cannot.

### Not Allowed

* Prod secrets, mounts or data in CI to make a check feel realistic.
* Reporting a check as passed when it needs operator privileges or a real client and has not run. Mark it pending.

---

[Last modified: 2026-12-04]{.note-modified}
