---
title: CI/CD
description: "Slim CI as an approach to checking dbt changes in pull requests."
---
Slim CI (Pull Requests)

> [!note] Not written yet
> Slim CI runs only what a pull request changed, by comparing against a stored manifest with `state:modified`. The selectors and the manifest handling are in [Node Selection](013-node-selection.md); what remains is the workflow file and where the production manifest gets stored.

***

[Last modified: 2026-12-04]{.note-modified}
