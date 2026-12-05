# Apps Script

Apps Script runs JavaScript on Google's servers and can serve a web page from `doGet`. That makes it a free host for small personal apps whose data lives in Google Sheets: no server, no database, no auth to build, since the page runs as its owner.

These pages cover the way I build those apps: a React page built by Vite into one HTML file, a standalone Apps Script project as the backend, a dev and a prod copy of every spreadsheet, and `clasp` pushing from the terminal and from CI. Out of scope: container-bound scripts (the editor attached to one spreadsheet), add-ons, and the Apps Script API's `clasp run`.

Current version: clasp 3.4.1, the V8 runtime.

## Reading Path

::: {.table-responsive}

| Page                                                        | What it answers                                                                |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------ |
| [Setup](001-setup.md)                                       | how do I install clasp, sign in, and point it at a project                     |
| [Project Structure](002-project-structure.md)               | what goes where, and how the page talks to the server                          |
| [Environments and Deploys](003-environments-and-deploys.md) | how `/dev` and `/exec` stay apart, and who deploys prod                        |
| [Sheets as a Database](004-sheets-as-a-database.md)         | how do I read and write rows without breaking when columns move                |
| [Writes from the Page](005-writes-from-the-page.md)         | why does a button that saves to the sheet lag or flicker, and how do I stop it |

:::

If you are starting an app from scratch, read them in order. If you are adding a button that changes a value in the sheet, go straight to [Writes from the Page](005-writes-from-the-page.md).
