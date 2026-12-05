# Environments and Deploys

## Two URLs, One Build

A web app has two URLs, and I use them as the two environments:

::: {.table-responsive}

| URL     | Serves                                      | Moved by               | Opens                     |
| ------- | ------------------------------------------- | ---------------------- | ------------------------- |
| `/dev`  | the latest `clasp push`, at once            | me, `npm run push`     | the **dev** spreadsheets  |
| `/exec` | a fixed version of the versioned deployment | CI, on merge to `main` | the **prod** spreadsheets |

:::

Every spreadsheet has a dev and a prod copy (`my-app` and `my-app-dev`). The same code runs on both URLs and picks its spreadsheets from the URL it is served at:

::: {.term}

```{#cb1 .js .number-lines}
// apps-script/env.js — the only file holding spreadsheet ids
const SPREADSHEETS = {
  dev: { main: '<id of my-app-dev>' },
  prod: { main: '<id of my-app>' },
}

// /exec is prod; anything else (/dev) is dev, so a wrong guess never reaches prod.
function env_() {
  return /\/exec$/.test(ScriptApp.getService().getUrl() || '') ? 'prod' : 'dev'
}
```

:::

::: {.term}

```{#cb2 .js .number-lines}
// apps-script/config.js — every spreadsheet is opened through here
let opened_
function spreadsheet_() {
  const env = env_()
  const id = SPREADSHEETS[env].main
  if (!id) throw new Error('No ' + env + ' spreadsheet')
  return opened_ || (opened_ = SpreadsheetApp.openById(id)) // once per call
}
```

:::

`doGet` puts `env` in the boot data, and the page shows a `DEV` tag when it is `dev`, so the two are never confused on the phone.

## Guard It With a Test

`env.test.ts` runs `env.js` in a sandbox, as Apps Script would, and fails when:

* anything but `/exec` resolves to `prod` (empty or `null` URL included);
* dev and prod name different spreadsheets, or share an id;
* a spreadsheet-id-shaped string (40+ characters in quotes) appears in any other `apps-script/*.js` file.

::: {.term}

```{#cb3 .ts .number-lines}
const load = (url: string | null) => {
  const sandbox: any = { ScriptApp: { getService: () => ({ getUrl: () => url }) } }
  runInNewContext(readFileSync('apps-script/env.js', 'utf8') +
    '\nthis.SPREADSHEETS = SPREADSHEETS; this.env = env_()', sandbox)
  return sandbox
}
```

:::

## Deploying

::: {.table-responsive}

| Command          | What it does                                                                                                                             | Who runs it            |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| `npm run push`   | build, `clasp push --force`; `/dev` serves it at once                                                                                    | me, after every commit |
| `npm run deploy` | push, then `clasp update-deployment <id>` with a description: a new version on the **same** deployment, so the `/exec` URL never changes | CI only                |

:::

* `/dev` is shared by every branch: it shows whatever was pushed last. Push the branch you want to look at before looking.
* Never `clasp deploy` (create-deployment) for a release: it makes a new deployment with a new URL, and every bookmark breaks.
* Never run `npm run deploy` by hand. Prod moves only through a merge.

## CI

`check.yml` runs lint and tests on every pull request, and is reused by `deploy.yml` before each deploy, so the checks are written once.

::: {.term}

```{#cb4 .yaml .number-lines}
# .github/workflows/deploy.yml
on:
  push:
    branches: [main]
concurrency:
  group: deploy
  cancel-in-progress: false
jobs:
  check:
    uses: ./.github/workflows/check.yml
  deploy:
    needs: check
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with: { node-version: 22, cache: npm }
      - run: npm ci
      - name: Write clasp credentials
        env:
          CLASPRC_JSON: ${{ secrets.CLASPRC_JSON }}
        run: |
          test -n "$CLASPRC_JSON" || { echo "CLASPRC_JSON secret is not set"; exit 1; }
          printf '%s' "$CLASPRC_JSON" > ~/.clasprc.json
      - run: npm run deploy -- --description "main ${GITHUB_SHA::7}"
```

:::

The secret is clasp's login. Upload it again after every `clasp login`:

::: {.term}

```{#cb5 .shell .number-lines}
gh secret set CLASPRC_JSON < ~/.clasprc.json
```

:::

## A New Tab Reaches Prod Before the Code

`doGet` reads every tab in `TABS`. A merge that adds a tab breaks `/exec` until the prod spreadsheet has it, so add the tab (headers only) to prod **before** merging.

---

[Last modified: 2026-12-04]{.note-modified}
