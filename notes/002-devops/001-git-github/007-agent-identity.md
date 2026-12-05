# Agent Identity

An AI agent or bot that pushes branches and opens pull requests gets its own identity through a private **GitHub App**, not through a person's account. It needs no extra email account, no personal GitHub login and no collaborator invite, and everything it does is attributed to `<app-slug>[bot]`.

## Why an app and not an account

::: {.table-responsive}

|             | Personal account or PAT         | GitHub App                                              |
| ----------- | ------------------------------- | ------------------------------------------------------- |
| Attribution | looks like the person           | `<app-slug>[bot]`, unmistakably the agent               |
| Scope       | every repo the person can reach | only the repositories it is installed on                |
| Credential  | a long-lived token              | a private key that mints tokens expiring after one hour |
| Revoking    | rotate the person's token       | uninstall the app                                       |

:::

## Start with one repository

1.  Register a private app under the account or organization that owns a pilot repository. Install it with **Only select repositories** and pick just that one.

2.  Grant only what the agent's job needs:

    ::: {.table-responsive}

    | Permission    | Access         | For                                   |
    | ------------- | -------------- | ------------------------------------- |
    | Contents      | Read and write | pushing feature branches              |
    | Pull requests | Read and write | opening draft pull requests           |
    | Metadata      | Read           | required by GitHub, set automatically |

    :::

3.  Protect `main`: require a human review, and give the app no bypass. The agent opens draft pull requests; a person reviews and merges. See [Merge Strategies](003-merge-strategies.md) for the merge itself.

4.  Before installing it anywhere else, check both directions: the agent can open a draft pull request on the pilot repository, and it cannot read a private repository it was not given.

### Allowed

* Widening the installation one repository at a time, after the check in step 4 passes.
* Draft pull requests as the agent's default. Draft is a workflow signal, not a security boundary; branch protection is the boundary.

### Not Allowed

* **Administration** or **Workflows** permission for an agent. Either lets it change the rules that review its own work.
* Installing on **All repositories**. A new private repository would be reachable the day it is created.
* A bypass entry for the app in branch protection or rulesets.

## Authentication

The app's private key signs a short JWT; the JWT buys an installation token; the token does the work and expires after one hour. No webhook or public endpoint is needed when the agent acts only when asked.

::: {.term}

```{#cb1 .shell .number-lines}
# JWT (signed with the app's private key, valid ≤ 10 minutes) → installation token
curl -s -X POST \
  -H "Authorization: Bearer $JWT" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/app/installations/$INSTALLATION_ID/access_tokens
```

:::

::: {.term}

```{#cb2 .shell .number-lines}
# push over HTTPS with the token
git push "https://x-access-token:$TOKEN@github.com/<owner>/<repo>.git" HEAD
```

:::

Keep the private key where the agent's other secrets live: never in the repository, and never pasted into a chat channel the agent reads from.

## Commits carry the bot's name too

The two identities from [Multiple Accounts](006-multiple-accounts.md#the-one-mental-model) apply here: the token decides who pushes, `user.name` and `user.email` decide who the commits say wrote them. Set them to the bot so the history matches the pull request.

::: {.term}

```{#cb3 .shell .number-lines}
gh api "/users/<app-slug>[bot]" --jq .id   # the bot's user id
git config user.name  "<app-slug>[bot]"
git config user.email "<id>+<app-slug>[bot]@users.noreply.github.com"
```

:::

## Who may ask is a separate question

The installation decides **where** the app can act. It says nothing about **who** can make the agent act. If people trigger the agent from a chat channel, restrict who can trigger it there, separately.

## Docs

* [Registering a GitHub App](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/registering-a-github-app)
* [Choosing permissions](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/choosing-permissions-for-a-github-app)
* [Authenticating as an installation](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/authenticating-as-a-github-app-installation)

---

[Last modified: 2026-12-04]{.note-modified}
