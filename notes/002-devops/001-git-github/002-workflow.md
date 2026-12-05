---
title: Workflow
description: "GitHub Flow from a new branch through a reviewed and merged pull request."
---

## Choose a Flow

There are a lot of different workflows. 
Git related workflows differ per person and community be it an open-source project or company.

The two that are well recognized like paradigms are **Git Flow** and **GitHub Flow**.

I think the Git Flow is too complex for me so I will go with GitHub Flow. That is not because one is better than the other but you have to consider the size of your project and don't over complicate stuff. 

Git Flow looks something like this:

```mermaid
gitGraph
    commit id: "init"
    branch develop
    checkout develop
    commit id: "dev start"
    branch feature
    checkout feature
    commit id: "work"
    commit id: "more work"
    checkout develop
    merge feature id: "feature done"
    branch release
    checkout release
    commit id: "rc fixes"
    checkout main
    merge release id: "release" tag: "v1.0"
    checkout develop
    merge release id: "back to dev"
    checkout main
    branch hotfix
    checkout hotfix
    commit id: "urgent fix"
    checkout main
    merge hotfix id: "hotfix" tag: "v1.0.1"
    checkout develop
    merge hotfix id: "sync hotfix"
```

I will not go over the details as I've not used this flow so I'm no expert. Might cover it in the future if I get to work on more complex and big projects.

GitHub Flow looks something like this:

```mermaid
gitGraph
    commit id: "init"
    commit id: "release"
    branch feature
    checkout feature
    commit id: "work"
    commit id: "more work"
    commit id: "review fixes"
    checkout main
    merge feature id: "PR merged" tag: "deploy"
    commit id: "next"
```

The five steps, in words:

1. **Branch**: make a `feature` branch off `main`.
2. **Commit**: do the work, one commit at a time.
3. **Pull Request**: open a PR. Review is a loop, you assign a reviewer for feedback and fix if needed. Repeat until approved.
4. **Merge**: merge the PR back into `main`.
5. **Deploy**: `main` ships.

These five steps are all there is. This is quite simple and works for a solo or small dev team.

## Choose a merge strategy

GitHub offers merge commit, squash and rebase — and deliberately not
fast-forward, which only exists locally. Which one you pick decides whether your
commits survive as themselves, get copied, or get collapsed.

I use **rebase**, enforced in repository settings. The reasoning, the trade-offs
and how to recover the local branch afterwards are in
[Merge Strategies](003-merge-strategies.md).

## Workflow Details

The loop, in the order it actually happens.

### Before touching anything

```shell
git status
```

Uncommitted work from last time is the usual surprise. Either finish it and
commit, or throw it away — do not start a new change on top of a dirty tree.

Needing to switch branches with work in progress is what `stash` is for:

```shell
git stash                 # park it
git checkout other-branch
git checkout -            # come back
git stash pop             # take it back
```

### Branch

Off a fresh `main`, never off yesterday's branch.

```shell
git checkout main && git pull
git checkout -b feature/short-description
```

What `pull` does, and why it should only ever fast-forward here, is in
[Merge Strategies](003-merge-strategies.md#pulling-the-same-choice-from-the-other-side).

Naming rules live in [Conventions](005-conventions.md).

### Commit

Small and often. One commit should be one reason, so that a reviewer can read
them in order and so that a bad one can be reverted alone.

### Pull Request

```shell
git push -u origin feature/short-description
gh pr create
```

The description is the part people skip and the part that matters. A reviewer
arrives knowing nothing, so it needs **what changed, why, and how it was
verified**. On a squash-merge repository this text becomes the permanent commit
message, so it outlives the PR page.

Assign a reviewer. Review is a loop: comments, fixes, push again, repeat until
approved. Pushing to the same branch updates the PR automatically — no new PR.

### Merge

Merge in the browser. Then bring the local side back and delete the branch:

```shell
git checkout main && git pull
git branch -d feature/short-description
```

> [!WARNING]
> After a rebase or squash merge the old branch has diverged from `main` even
> though the content is identical. Delete it, or `reset --hard` it. Never merge
> `main` back into it — see [Merge Strategies](003-merge-strategies.md).

### Then start again

New branch off `main` for the next change. The branch is disposable; `main` is
the only long-lived thing.

***

[Last modified: 2026-12-04]{.note-modified}
