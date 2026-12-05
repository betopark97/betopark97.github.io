# Test Types

Which test to write, named by the boundary it crosses. How to design it is in [Test Design](002-test-design.md).

## Pick the narrowest boundary that catches the failure

::: {.table-responsive}

| Type        | Exercises                                            | Work-queue example                                              |
| ----------- | ---------------------------------------------------- | --------------------------------------------------------------- |
| unit        | one rule in isolation                                | a status rule rejects `done` going back to `queued`             |
| integration | components together, with a real disposable database | a save goes through the API and persists the new status         |
| end-to-end  | a user journey through the running stack             | complete an item in the browser, reload, and it stays completed |

:::

* **Start at the narrowest type that can catch the failure.** A unit test is enough for a pure rule.
* **Use the real dependency at the boundary you need to show.** A unit test cannot catch a database permission error.

## Name the purpose separately from the type

::: {.table-responsive}

| Purpose    | Checks                                                | Type                                                                          |
| ---------- | ----------------------------------------------------- | ----------------------------------------------------------------------------- |
| smoke      | the build or service is usable enough to test further | any                                                                           |
| regression | a specific bug stays fixed                            | any                                                                           |
| acceptance | the behavior meets a real user or business need       | see [Quality Assurance & Acceptance](003-quality-assurance-and-acceptance.md) |

:::

A packaged queue that boots, serves a page and rejects a save while read-only is a smoke test by purpose and an integration test by type. A regression test must fail on the bug before the fix; the steps are in [Test Design](002-test-design.md#make-it-fail-for-the-right-reason).

## Report the boundary, not "tests passed"

::: {.term}

```{#cb1 .text .number-lines}
The packaged queue read a synthetic record and refused a write.
```

:::

That line says what passed. It does not cover real-user access, production data parity or recovery.

---

[Last modified: 2026-12-04]{.note-modified}
