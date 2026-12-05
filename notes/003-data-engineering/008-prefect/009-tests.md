# Tests

The orchestration is tested offline: no stack, no webhook calls, no warehouse.

## A temporary Prefect API

::: {.term}

```{#cb1 .python .number-lines}
# tests/conftest.py
@pytest.fixture(autouse=True, scope="session")
def prefect_api():
    """A temporary SQLite-backed Prefect API for the whole session; no stack needed."""
    with prefect_test_harness():
        yield

@pytest.fixture
def notifications(monkeypatch):
    """Messages the notification hook would have sent, in order. Nothing leaves the machine."""
    sent: list[str] = []
    def send_notification(url, message):
        sent.append(message)
    monkeypatch.setenv("FLOW_NOTIFICATION_WEBHOOK_URL", "https://hooks.example.test/workflow")
    monkeypatch.setattr("flows._notifications.send_notification", send_notification)
    return sent
```

:::

Flows then run through the real Prefect engine, so retries, timeouts and hooks behave as on\
the server.

## What to test

::: {.table-responsive}

| Test                                               | Asserts                                                                                                                                                                                    |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| the defaults                                       | a flaky step retries alone, the step before it runs once, the graph links the two, and the run posts only its success; a broken flow runs once and posts one failure; a hung one times out |
| the stale check                                    | a fresh feed passes; a too-old and a never-run feed are both listed in one alert; dev runs do not count                                                                                    |
| every deployment, parametrized over `prefect.yaml` | see below                                                                                                                                                                                  |

:::

The deployment contract, one case per deployment:

::: {.term}

```{#cb2 .python .number-lines}
@pytest.mark.parametrize("deployment", DEPLOYMENTS, ids=lambda d: d["name"])
def test_deployment(deployment):
    flow = load_flow_from_entrypoint(deployment["entrypoint"])
    source = inspect.getsource(flow.fn)

    assert flow.name == deployment["name"]          # one name across the UI, notifications and prefect.yaml
    assert flow.timeout_seconds                     # a hang must end in a failure
    assert all(notify_run in hooks for hooks in
               (flow.on_completion_hooks, flow.on_failure_hooks, flow.on_crashed_hooks))
    assert deployment["work_pool"]["job_variables"]["env"]["WORKSPACE__PROFILE"] == "prod"

    for name in re.findall(r'run_pipeline\("([^"]+)"', source):
        assert (INGESTION / "pipelines" / f"{name}__pipeline.py").is_file(), name
    for name in re.findall(r'start_next\("([^"]+)"\)', source):
        assert name in NAMES, name                  # start_next needs a deployment of that name

    if deployment["schedules"] and flow.name != "ops.stale_feeds":
        assert flow.max_age, "a scheduled feed needs a max_age, or a missed run goes unnoticed"
```

:::

Every rule in [Flow Defaults](006-flow-defaults.md), [Naming](004-naming.md) and\
[Stale Feeds](008-stale-feeds.md) that a typo could break is one line here. Run `uv run pytest`\
before every commit that touches `flows/` or `prefect.yaml`.

---

[Last modified: 2026-12-04]{.note-modified}
