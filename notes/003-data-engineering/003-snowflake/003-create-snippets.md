# Create Snippets

## Create User

::: {.term}

```{#cb1 .sql .number-lines}
USE ROLE useradmin;
CREATE USER {{ user }}
PASSWORD = '{{ password }}'
MUST_CHANGE_PASSWORD = TRUE -- user replaces the temp password on first login
DEFAULT_ROLE = '{{ DEFAULT_ROLE }}'
DEFAULT_WAREHOUSE = '{{ DEFAULT_WH }}'
EMAIL = '{{ email }}'; -- Optional

SELECT SYSTEM$START_USER_EMAIL_VERIFICATION('{{ user }}'); -- useradmin owns the user, so it can call this; skip if no EMAIL

USE ROLE securityadmin;
GRANT ROLE {{ DEFAULT_ROLE }} TO USER {{ user }};
```

:::

## Create Email Recipient (Service User)

A login-less user whose only job is to receive automated emails (`SYSTEM$SEND_EMAIL` only sends to verified addresses of users in the account).

::: {.term}

```{#cb2 .sql .number-lines}
USE ROLE useradmin;
CREATE USER {{ recipient_user }}
TYPE = SERVICE -- no password, cannot log in interactively
EMAIL = '{{ email }}'
COMMENT = '{{ what this mailbox receives }}';

SELECT SYSTEM$START_USER_EMAIL_VERIFICATION('{{ recipient_user }}'); -- useradmin owns the user, so it can call this
```

:::

## Check Email Verification

::: {.term}

```{#cb3 .sql .number-lines}
SELECT login_name, email, is_email_verified, disabled
FROM snowflake.account_usage.users -- lags up to ~2h behind CREATE USER
WHERE login_name = '{{ USER }}' -- login_name is stored uppercase
  AND deleted_on IS NULL;
```

:::

## Create Role

::: {.term}

```{#cb4 .sql .number-lines}
USE ROLE useradmin;
CREATE ROLE {{ DEFAULT_ROLE }};
GRANT USAGE ON WAREHOUSE {{ DEFAULT_WH }} TO ROLE {{ DEFAULT_ROLE }};
```

:::

## Create Agent

1.  Always have two roles for Agents (Snowflake Intelligence)
    * superior manager of all agents (owner of all agent)
    * inferior manager of a specific agent (reader of an agent)

* create the agent with sysadmin in the UI

2.  [Create Role](#create-role) for the specific agent.

3.  For both superior and inferior roles there are 2 types of grants needed:

* give grants on snowflake intelligence - agent, schema, database

::: {.term}

```{#cb5 .sql .number-lines}
USE ROLE securityadmin;
GRANT USAGE ON AGENT SNOWFLAKE_INTELLIGENCE.AGENTS.{{ domain_agent }} TO ROLE {{ domain_agent_user_role }};
GRANT USAGE ON SCHEMA SNOWFLAKE_INTELLIGENCE.AGENTS TO ROLE {{ domain_agent_user_role }};
GRANTE USAGE ON DATABASE SNOWFLAKE_INTELLIGENCE TO ROLE {{ domain_agent_user_role }};
```

:::

* give grants on underlying tables that the semantic view/model is using
* \[TODO: add link to having a dbt\_project.yml and how to manage the SELECT and REFERENCES in dbt for all tables that are needed for the agent\]
* remember that views need all underlying tables

---

[Last modified: 2026-12-05]{.note-modified}
