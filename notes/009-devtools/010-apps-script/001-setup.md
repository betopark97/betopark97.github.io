# Setup

## Install

clasp is a dev dependency of the repo, never a global install, so CI and every machine run the same version.

::: {.term}

```{#cb1 .shell .number-lines}
npm install --save-dev @google/clasp
npx clasp login        # signs in as the project's owner, writes ~/.clasprc.json
```

:::

The Apps Script API must be on for that account, once: [https://script.google.com/home/usersettings](https://script.google.com/home/usersettings){.uri}.

## Create the project

One **standalone** project per app, created in Drive's folder for the app, not bound to a spreadsheet. The script opens its spreadsheets by id, so one project can serve a dev and a prod copy (see [Environments and Deploys](003-environments-and-deploys.md)).

::: {.term}

```{#cb2 .shell .number-lines}
npx clasp create-script --type webapp --title my-app --rootDir dist --parentId <drive folder id>
```

:::

`npx clasp open-script` opens it in the editor; `npx clasp deployments` lists its deployment ids.

## `.clasp.json`

clasp pushes `dist/`, the build output, never the source folders.

::: {.term}

```{#cb3 .json .number-lines}
{
  "scriptId": "<the project's id>",
  "rootDir": "dist",
  "scriptExtensions": [".js", ".gs"],
  "htmlExtensions": [".html"],
  "jsonExtensions": [".json"],
  "filePushOrder": [],
  "skipSubdirectories": false
}
```

:::

`.clasp.json` is committed: the script id is not a secret. `~/.clasprc.json` is the login and never enters the repo.

## `appsscript.json`

::: {.term}

```{#cb4 .json .number-lines}
{
  "timeZone": "Asia/Seoul",
  "runtimeVersion": "V8",
  "exceptionLogging": "STACKDRIVER",
  "oauthScopes": [
    "https://www.googleapis.com/auth/spreadsheets",
    "https://www.googleapis.com/auth/drive"
  ],
  "webapp": {
    "executeAs": "USER_DEPLOYING",
    "access": "MYSELF"
  }
}
```

:::

* `executeAs: USER_DEPLOYING` with `access: MYSELF` --- the page runs as me and only I can open it. That is the whole auth model; there is no login screen to build.
* List `oauthScopes` explicitly. Left to inference, a new API call quietly widens the permissions on the next push.

## Adding a scope

A new scope makes Google ask for permission again, and a web app cannot ask: the page just fails. Grant it as the owner after the push --- open the project in the Apps Script editor, select `doGet`, press **Run**, accept.

---

[Last modified: 2026-12-04]{.note-modified}
