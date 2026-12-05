# Sheets as a Database

## The Shape

* One spreadsheet per app, one tab per table, when the tables point at each other by id. Split into several spreadsheets only when they are unrelated.
* Row 1 is the header. Headers are snake\_case and are the field names the page uses.
* Every row has an `id` column, `<prefix>_<8 random characters>`, one prefix per table.
* The sheet is edited only through the app. A hand edit skips the server's validation and is invisible to anything reading the sheet's history.

## Read and Write by Header

Code never addresses a column by letter or position, so a column can move or be added in the sheet without a code change.

::: {.term}

```{#cb1 .js .number-lines}
// apps-script/sheets.js

// Tabs read as records keyed by header name.
function records_(sheet) {
  const values = sheet.getDataRange().getValues()
  const head = values[0]
  return values.slice(1).map((row) => {
    const record = {}
    head.forEach((name, c) => (record[name] = row[c]))
    return record
  })
}

// The row a record sits on, 1-based, or 0 when no row has `value` under `column`.
function rowOf_(sheet, column, value) {
  const values = sheet.getDataRange().getValues()
  const c = values[0].indexOf(column)
  for (let r = 1; r < values.length; r++) if (values[r][c] === value) return r + 1
  return 0
}

// Writes `fields` into one row, by header name.
function writeFields_(sheet, row, fields) {
  const head = sheet.getRange(1, 1, 1, sheet.getLastColumn()).getValues()[0]
  Object.keys(fields).forEach((name) => {
    const c = head.indexOf(name)
    if (c < 0) throw new Error('No column ' + name + ' in ' + sheet.getName())
    sheet.getRange(row, c + 1).setValue(fields[name])
  })
}

// Appends one record as a row, by header name.
function appendRecord_(sheet, record) {
  const head = sheet.getRange(1, 1, 1, sheet.getLastColumn()).getValues()[0]
  sheet.appendRow(head.map((name) => (name in record ? record[name] : '')))
}
```

:::

::: {.term}

```{#cb2 .js .number-lines}
// apps-script/ids.js — never derived from content, so correcting a row never changes its id
function newId_(prefix) {
  const alphabet = '0123456789abcdefghijklmnopqrstuvwxyz'
  let id = prefix + '_'
  for (let i = 0; i < 8; i++) id += alphabet[Math.floor(Math.random() * alphabet.length)]
  return id
}
```

:::

## A Server Function

Validate, find the row, write by name, return the row as the page should show it.

::: {.term}

```{#cb3 .js .number-lines}
// Switches one item on or off. Returns the row.
function setItemActive(id, active) {
  if (typeof active !== 'boolean') throw new Error('active must be true or false')
  const sheet = spreadsheet_().getSheetByName('items')
  const row = rowOf_(sheet, 'id', id)
  if (!row) throw new Error('No item ' + id)
  writeFields_(sheet, row, { active: active })
  return records_(sheet).filter((r) => r.id === id)[0]
}
```

:::

When a rule lives on both sides --- the page applies it for the optimistic update, the server for the write (see [Writes from the Page](005-writes-from-the-page.md)) --- a comment on each names the other: "the same rule as `applyChange` in `src/lib/…`; a change to one is a change to both".

## Cell Types

::: {.table-responsive}

| Column      | Write                                                               | Reads back as                                                                                                   |
| ----------- | ------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| on/off      | `true` / `false`                                                    | boolean, or `''` when blank --- type it `boolean \| ''` on the page                                             |
| date        | an ISO string (`'2026-11-08'`), and format the column as plain text | the same string. A cell Sheets parsed as a date reads back as a `Date`, which `google.script.run` cannot return |
| list of ids | comma-separated text                                                | split on the page                                                                                               |

:::

## Slow Reads

Every `SpreadsheetApp` read costs a few hundred milliseconds, whatever its size.

* Open the spreadsheet once per call (`spreadsheet_()` memoises it) and read a tab with one `getDataRange().getValues()`.
* For a reference tab that rarely changes and is read on every call, keep it in `CacheService.getScriptCache()` (values ≤ 100 KB, so chunk large tabs) with a version number in `PropertiesService` that an edit bumps.
* When two calls can write the same row, wrap the write in `LockService.getScriptLock()`.

---

[Last modified: 2026-12-04]{.note-modified}
