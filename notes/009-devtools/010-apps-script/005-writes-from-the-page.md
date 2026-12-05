# Writes from the Page

A `google.script.run` call takes one to several seconds. A button that waits for it before changing feels broken; a button that changes at once but then trusts every answer flickers. This page is the pattern for any control that changes a value in the sheet: a toggle, a +/− stepper, a status button, Undo.

## The Three Failures

::: {.table-responsive}

| Symptom                                                       | Cause                                                                                                          |
| ------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| The tap does nothing for a second, then the value changes     | the page waits for the server before showing the change                                                        |
| After quick taps the value flips back and forth, then settles | every answer replaces the value when it arrives; the first answer is for a tap the user has already moved past |
| The sheet ends on a different value than the page             | Apps Script runs calls **in parallel**, so the second tap's write can land before the first's                  |

:::

The third one is silent data corruption, not a cosmetic flicker: tap on, off quickly, and the sheet can end on while the page says off. An Undo sent while its change is still saving hits the same race.

## The Pattern

1.  **Show the change at once** (optimistic update).
2.  **Queue the saves**: one at a time, in the order tapped.
3.  **Show only the last answer** per row: count the saves still waiting, and apply an answer only when it is the last one.
4.  **On failure, put the row back** and say so in a toast.

::: {.term}

```{#cb1 .ts .number-lines}
// Module level, outside the component, so it survives re-renders.
let saving: Promise<unknown> = Promise.resolve()
// Saves still waiting on the server, per row.
const pending: Record<string, number> = {}

const save = (before: Item, next: Item) => {
  put(next) // 1. at once
  pending[before.id] = (pending[before.id] ?? 0) + 1
  // 2. One save at a time, in order: Apps Script runs calls in parallel.
  // 3. Only the last answer is shown: an earlier one would put back a value
  //    the page has since moved past.
  saving = saving.then(() =>
    call('setItemActive', before.id, next.active).then(
      (row) => {
        if (--pending[before.id] === 0) put(row)
      },
      (e: Error) => {
        pending[before.id]--
        put(before) // 4.
        say(`Not saved: ${e.message}`)
      },
    ),
  )
}
```

:::

`put` replaces one row in React state by id:

::: {.term}

```{#cb2 .ts .number-lines}
const put = (next: Item) => setItems((all) => all.map((x) => (x.id === next.id ? next : x)))
```

:::

* Always use the functional `setItems((all) => …)` form: the answer arrives after other taps have changed the list.
* The chain must never reject, or every later save is skipped. Both handlers above return normally, so it never does.
* One `saving` chain for the whole app is fine; the saves are small. A chain per table also works.

## Allowed / Not Allowed

::: {.table-responsive}

| Allowed                                                                             | Not Allowed                                                             |
| ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Changing the value in state before the call                                         | `await call(...)` and then changing the value                           |
| Applying an answer only when `pending[id]` drops to 0                               | `.then(put)` straight on every answer                                   |
| Queuing saves on one promise chain                                                  | Firing `call()` per tap and letting them race                           |
| Sending the change (`{ active: true }`) and letting the server stamp derived fields | Sending the whole row, which overwrites columns another save just wrote |
| An Undo that goes through the same `save`                                           | An Undo with its own call path, outside the queue                       |
| A toast for the change, and "Not saved: ..." on failure                             | Silently putting the value back                                         |

:::

## Computing the Optimistic Value

When the change is more than a flip --- a status that stamps `last_touched`, a step that moves a progress date --- the page and the server both apply the same rule. Keep it in one pure function on the page, tested, and mirror it in the server function with a comment naming the other, so a change to one is a change to both:

::: {.term}

```{#cb3 .ts .number-lines}
replace(applyChange(before, change, new Date().toISOString()))
```

:::

The server's answer is still the source of truth: rule 3 replaces the optimistic row with what was actually written.

## Checking It

The stubs that `npm run dev` uses answer at once, so this bug never shows locally. Check on `/dev`:

1.  Tap the control three times quickly.
2.  The value must move with each tap and then stay put --- no flip back.
3.  Read the cell in the dev spreadsheet: it must match the page.
4.  Put the value back.

---

[Last modified: 2026-12-04]{.note-modified}
