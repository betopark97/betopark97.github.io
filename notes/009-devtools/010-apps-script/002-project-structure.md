# Project Structure

## Directory Structure

::: {.term}

```{#cb1 .default .numberLines}
my-app/
├── apps-script/                 # SERVER — plain .js, copied into dist/ as is
│   ├── appsscript.json          # manifest: runtime, scopes, web app access
│   ├── Code.js                  # doGet: serves the page with its first data inside
│   ├── env.js                   # the only file holding spreadsheet ids, dev and prod
│   ├── env.test.ts              # guards env.js (see Environments and Deploys)
│   ├── config.js                # spreadsheet_(), the list of tabs
│   ├── sheets.js                # records_, rowOf_, writeFields_, appendRecord_
│   ├── ids.js                   # newId_
│   └── <table>.js               # one file per table's server functions
├── src/                         # PAGE — React + TypeScript
│   ├── main.tsx
│   ├── App.tsx
│   ├── boot.ts                  # reads the data doGet put in the page
│   ├── boot.stub.json           # a few real dev rows, for npm run dev
│   ├── server.ts                # the Api type and call(): the one bridge to apps-script/
│   ├── server.stubs.ts          # local answers for every Api entry
│   ├── server.test.ts           # every Api entry exists in apps-script/
│   ├── lib/                     # pure logic + its tests
│   └── screens/
├── index.html
├── vite.config.ts
├── .clasp.json                  # rootDir: dist
├── .github/workflows/           # check.yml on PRs, deploy.yml on merge to main
└── package.json
```

:::

The server is plain JavaScript, not bundled: Apps Script loads every `.js` file into one global scope, so a function in `sheets.js` is callable from `items.js` with no import.

## One HTML File

Apps Script serves one HTML file and nothing else, so Vite inlines every script and style into it.

::: {.term}

```{#cb2 .ts .number-lines}
// vite.config.ts
import { defineConfig } from 'vitest/config'
import react from '@vitejs/plugin-react'
import { viteSingleFile } from 'vite-plugin-singlefile'

export default defineConfig({
  plugins: [react(), viteSingleFile()],
  test: { environment: 'node' },
})
```

:::

::: {.term}

```{#cb3 .json .number-lines}
// package.json
"scripts": {
  "dev": "vite",
  "build": "tsc && vite build && cp apps-script/*.js apps-script/appsscript.json dist/",
  "push": "npm run build && clasp push --force",
  "test": "vitest run",
  "lint": "prettier --check . && tsc",
  "deploy": "npm run push && clasp update-deployment <the /exec deployment id>"
}
```

:::

## First Data Inside the Page

`doGet` reads every tab and writes it into the page, so the first screen draws without a server call. A round trip through `google.script.run` costs a second or more; the boot payload costs nothing extra.

::: {.term}

```{#cb4 .js .number-lines}
function doGet() {
  const boot = { env: env_() }
  TABS.forEach((tab) => (boot[tab] = records_(spreadsheet_().getSheetByName(tab))))
  // `<` is escaped so the JSON cannot close the script tag.
  const json = JSON.stringify(boot).replace(/</g, '\\u003c')
  return HtmlService.createHtmlOutputFromFile('index')
    .append('<script>window.__BOOT__ = ' + json + '</script>')
    .setTitle('My App')
    .setFaviconUrl(ICON_URL)
    .addMetaTag('viewport', 'width=device-width, initial-scale=1')
}
```

:::

The page is served inside Google's iframe, which ignores some tags in `index.html`:

::: {.table-responsive}

| Want            | In `index.html`           | Do instead                                                                                                                                                             |
| --------------- | ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mobile viewport | ignored                   | `.addMetaTag('viewport', ...)` in `doGet`                                                                                                                              |
| Tab title       | ignored                   | `.setTitle(...)`                                                                                                                                                       |
| Favicon         | ignored                   | `.setFaviconUrl(url)`. It takes the image type from the URL's ending, which a Drive link lacks, so append `#.png`. Browsers cache it a day: bump a `?v=` to replace it |
| Routing by URL  | the iframe's URL is fixed | navigation is plain React state                                                                                                                                        |

:::

## The Bridge: `call()`

Every server call goes through one typed function. The `Api` type is the contract; the stubs and `apps-script/` both follow it.

::: {.term}

```{#cb5 .ts .number-lines}
// src/server.ts
export type Api = {
  updateThing: (id: string, change: Change) => Thing
}

export function call<K extends keyof Api>(name: K, ...args: Parameters<Api[K]>): Promise<ReturnType<Api[K]>> {
  // google.script.run exists only on the page Apps Script serves.
  if (import.meta.env.DEV) return Promise.resolve(stubs[name](...args))
  return new Promise((resolve, reject) => {
    const run = google.script.run.withSuccessHandler(resolve).withFailureHandler(reject)
    run[name](...args)
  })
}
```

:::

* `npm run dev` answers from `server.stubs.ts`, in memory, over `boot.stub.json`. A change there lasts until reload.
* A server function missing from `apps-script/` fails only on the deployed page, so a test checks every `Api` name exists:

::: {.term}

```{#cb6 .ts .number-lines}
test('every server call is defined in apps-script/', () => {
  const code = readdirSync('apps-script').filter((f) => f.endsWith('.js'))
    .map((f) => readFileSync(`apps-script/${f}`, 'utf8')).join('\n')
  for (const name of Object.keys(stubs)) expect(code).toMatch(new RegExp(`^function ${name}\\(`, 'm'))
})
```

:::

## Allowed / Not Allowed

::: {.table-responsive}

| Allowed                                                                                           | Not Allowed                                                                                                                                                                     |
| ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A trailing `_` on every server helper (`records_`, `env_`): `google.script.run` cannot call those | A helper without `_`, which any page can call                                                                                                                                   |
| Validating every argument in the server function: it is the trust boundary                        | Trusting the page's types on the server                                                                                                                                         |
| Returning plain values: strings, numbers, booleans, arrays, objects                               | Passing or returning a `Date` (or anything holding one): `google.script.run` does not carry it, and the call fails or the page gets `null`. Keep dates as ISO text in the sheet |
| Throwing an `Error` with a readable message; it reaches `withFailureHandler`                      | Returning `null` to signal failure                                                                                                                                              |

:::

---

[Last modified: 2026-12-04]{.note-modified}
